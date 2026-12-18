import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/providers/conversation/selected_conversation_id_provider.dart';
import 'package:zego_zim_example/providers/app_config.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';

// 维护消息列表，且该 VM 仅维护列表更新顺序，而每个会话的属性变更则交给各自的 Message VM 去响应
// ✅ Provider 定义
final messageListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<MessageListViewModel, List<ZIMMessage>, ConversationKey>(
      MessageListViewModel.new,
    );

// ✅ ViewModel 实现
class MessageListViewModel
    extends AutoDisposeFamilyAsyncNotifier<List<ZIMMessage>, ConversationKey> {
  late final IMessageService _messageService;
  late final ConversationKey _conversationKey;
  MessageModel? _nextMessage;
  final Map<String, MessageKey> _messageKeysByID = {};
  // 最近一条使得 UI 发生变化的消息是否为新消息（自己发送、接收新消息）
  bool _latestMsgIsNew = false;
  // 「回到原文」时最多允许向前翻多少页历史消息，避免目标消息不存在时无限翻页
  static const int _locateMaxHistoryPage = 20;

  @override
  Future<List<ZIMMessage>> build(ConversationKey conversationKey) async {
    _messageService = ref.read(ZIMSDKServiceProvider).getMessageService();
    _conversationKey = conversationKey;
    ref.onDispose(() {
      print(
        '[VM dispose] MessageListViewModel dispose. conv id: ${_conversationKey.item1}',
      );
      // 取消监听该 VM 需要维护的数据回调
      _messageService.removeMessageReceivedListener(_onMessageReceived);
      _messageService.removeMessageParamsChangedListener(
        _onMessageParamsChanged,
      );
      _messageService.removeMessageDeletedListener(_onMessageDeleted);
      _messageService.removeMessageReceiptChangedListener(
        _onMessageReceiptChanged,
      );
      _messageService.removeConversationMessageReceiptChangedListener(
        _onConversationMessageReceiptChanged,
      );
      _messageService.removeMessageRepliedCountChangedListener(
        _onMessageRepliedCountChanged,
      );
      final zimMessage = state.value;
      if (zimMessage != null) {
        for (final msg in zimMessage) {
          ref.invalidate(
            messageVMProvider(
              MessageKey(msg.localMessageID, msg.senderUserID, msg.orderKey),
            ),
          );
        }
      }
    });
    // 监听该 VM 需要维护的数据回调
    _messageService.addMessageReceivedListener(_onMessageReceived);
    _messageService.addMessageParamsChangedListener(_onMessageParamsChanged);
    _messageService.addMessageDeletedListener(_onMessageDeleted);
    _messageService.addMessageReceiptChangedListener(_onMessageReceiptChanged);
    _messageService.addConversationMessageReceiptChangedListener(
      _onConversationMessageReceiptChanged,
    );
    // 源消息被回复的条数变化（气泡下方的「N 条回复」依赖它刷新）。
    // 源消息自身被撤回 / 删除导致的 repliedInfo 变化，SDK service 已经统一
    // 归并到 onMessageParamsChanged 里，这里不必再单独监听。
    _messageService.addMessageRepliedCountChangedListener(
      _onMessageRepliedCountChanged,
    );
    print('进入会话 ${conversationKey.item1} 并调用查询历史消息');
    return await _queryHistoryMessageList(20, _nextMessage, true);
  }

  void _onMessageAttached(MessageModel message) {
    _updateVMMessage(message);
    addMessageIfAbsent(message);
  }

  void _onMessageUploading(MessageModel message) {
    // 更新上传进度，已经写入了 MessageModel 中
    _updateVMMessage(message);
  }

  String makeRealConversationID(String? communityID) {
    return communityID != null
        ? '$communityID@${_conversationKey.item1}'
        : _conversationKey.item1;
  }

  // 统一的发送出口：带了源消息就以「回复」的方式发出去，否则走普通发送。
  // 除此之外两条路径的参数和回调完全一致，所以收敛到这里，
  // 免得每种消息类型都各写一遍分支。
  Future<MessageModel> _sendMessageOrReply({
    required ZIMMessage message,
    ZIMMessage? replyToMessage,
    String? peerUserID,
    bool hasReceipt = false,
    OnMediaMessageUploadingProgress? onMediaUploading,
  }) {
    if (replyToMessage != null) {
      return _messageService.replyMessage(
        message: message,
        toOriginalMessage: replyToMessage,
        conversationID: _conversationKey.item1,
        conversationType: _conversationKey.item2,
        peerUserID: peerUserID,
        hasReceipt: hasReceipt,
        onAttached: _onMessageAttached,
        onMediaUploading: onMediaUploading,
      );
    }
    return _messageService.sendMessage(
      message: message,
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
      peerUserID: peerUserID,
      hasReceipt: hasReceipt,
      onAttached: _onMessageAttached,
      onMediaUploading: onMediaUploading,
    );
  }

  // 发送文本消息
  Future<void> sendTextMessage(
    String text, {
    String? communityID,
    String? peerUserID,
    List<String>? atUserIDs,
    bool? isAtAll,
    String? extendedData,
    bool hasReceipt = false,
    ZIMMessage? replyToMessage,
  }) async {
    final retMsg = await _sendMessageOrReply(
      message:
          ZIMTextMessage(message: text)
            ..mentionedUserIDs = atUserIDs ?? []
            ..isMentionAll = isAtAll ?? false
            ..extendedData = extendedData ?? '',
      replyToMessage: replyToMessage,
      peerUserID: peerUserID,
      hasReceipt: hasReceipt,
    );

    // 更新发送状态
    _updateVMMessage(retMsg);
  }

  // 发送图文混排消息
  //
  // 输入框里图片和文字混在一起时用这个：每段文字、每张图片各占
  // ZIMMultipleMessage 的一个 item，顺序就是输入框里的先后顺序。
  Future<void> sendMultipleMessage(
    List<ZIMMessageLiteInfo> messageInfoList, {
    String? communityID,
    String? peerUserID,
    List<String>? atUserIDs,
    bool? isAtAll,
    String? extendedData,
    bool hasReceipt = false,
    ZIMMessage? replyToMessage,
  }) async {
    final retMsg = await _sendMessageOrReply(
      message:
          ZIMMultipleMessage(messageInfoList: messageInfoList)
            ..mentionedUserIDs = atUserIDs ?? []
            ..isMentionAll = isAtAll ?? false
            ..extendedData = extendedData ?? '',
      replyToMessage: replyToMessage,
      peerUserID: peerUserID,
      hasReceipt: hasReceipt,
      onMediaUploading: _onMessageUploading,
    );

    // 更新发送状态
    _updateVMMessage(retMsg);
  }

  // 发送信令消息
  Future<void> sendCommandMessage(
    Uint8List data, {
    String? communityID,
    String? peerUserID,
  }) async {
    await _messageService.sendMessage(
      message: ZIMCommandMessage(message: data),
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
      peerUserID: peerUserID,
      disableUnreadMessageCount: true,
    );

    print('发送“正在输入...”信令中');
  }

  // 发送媒体消息
  Future<void> sendMediaMessage(
    String fileLocalPath,
    ZIMMessageType msgType, {
    String? communityID,
    String? peerUserID,
    int? imageWidth,
    int? imageHeight,
    int? videoWidth,
    int? videoHeight,
    String? fileName,
    bool hasReceipt = false,
    ZIMMessage? replyToMessage,
  }) async {
    var mediaMsg;
    if (msgType == ZIMMessageType.image) {
      mediaMsg =
          ZIMImageMessage(fileLocalPath)
            ..originalImageWidth = imageWidth ?? 0
            ..originalImageHeight = imageHeight ?? 0
            ..fileName = fileName ?? '';
    } else if (msgType == ZIMMessageType.file) {
      mediaMsg = ZIMFileMessage(fileLocalPath)..fileName = fileName ?? '';
    } else if (msgType == ZIMMessageType.audio) {
      mediaMsg = ZIMAudioMessage(fileLocalPath)..fileName = fileName ?? '';
    } else if (msgType == ZIMMessageType.video) {
      mediaMsg =
          ZIMVideoMessage(fileLocalPath)
            ..videoFirstFrameWidth = videoWidth ?? 0
            ..videoFirstFrameHeight = videoHeight ?? 0
            ..fileName = fileName ?? '';
    }

    final retMsg = await _sendMessageOrReply(
      message: mediaMsg,
      replyToMessage: replyToMessage,
      peerUserID: peerUserID,
      hasReceipt: hasReceipt,
      onMediaUploading: _onMessageUploading,
    );

    // 更新发送状态
    _updateVMMessage(retMsg);
  }

  Future<void> sendCombineMessage(
    List<ZIMMessage> messageList,
    String title,
    String summary, {
    String? communityID,
    String? peerUserID,
    bool hasReceipt = false,
  }) async {
    final retMsg = await _messageService.sendMessage(
      message: ZIMCombineMessage(
        title: title,
        summary: summary,
        messageList: messageList,
      ),
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
      peerUserID: peerUserID,
      hasReceipt: hasReceipt,
      onAttached: _onMessageAttached,
      onMediaUploading: _onMessageUploading,
    );

    // 更新发送状态
    _updateVMMessage(retMsg);
  }

  Future<void> sendCustomMessage({
    required String message,
    required int subType,
    required String searchedContent,
    String? communityID,
    String? peerUserID,
    bool hasReceipt = false,
    ZIMMessage? replyToMessage,
  }) async {
    final retMsg = await _sendMessageOrReply(
      message: ZIMCustomMessage(
        message: message,
        subType: subType,
        searchedContent: searchedContent,
      ),
      replyToMessage: replyToMessage,
      peerUserID: peerUserID,
      hasReceipt: hasReceipt,
    );
    _updateVMMessage(retMsg);
  }

  Future<void> resendMessage(
    MessageModel msg, {
    String? communityID,
    String? peerUserID,
  }) async {
    final retMsg = await _messageService.sendMessage(
      message: msg.zimMessage,
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
      peerUserID: peerUserID,
      isResend: true,
      hasReceipt: msg.zimMessage.receiptStatus != ZIMMessageReceiptStatus.none,
    );
    _updateVMMessage(retMsg);
  }

  // 下载媒体消息或组合消息
  Future<void> downloadMediaFile(
    MessageModel msg,
    ZIMMediaFileType fileType, {
    // 图文混排消息要指明下的是 messageInfoList 里的第几个 item
    int messageInfoIndex = 0,
  }) async {
    await _messageService.downloadMediaFile(
      message: msg,
      fileType: fileType,
      messageInfoIndex: messageInfoIndex,
      onMediaDownloading: (MessageModel downloadingMsg) {
        print(
          '[DEMO] message downloading progress: ${msg.currentDownloadOriginalFileSize}',
        );
        _updateVMMessage(downloadingMsg);
      },
    );
  }

  // 取消发送媒体消息
  Future<void> cancelSendingMessage(MessageModel msg) async {
    await _messageService.cancelSendingMessage(message: msg);
  }

  // 撤回消息
  Future<void> revokeMessage(MessageModel msg) async {
    await _messageService.revokeMessage(message: msg);
  }

  // 删除消息，三种删除范围由 config 决定：
  // 仅本地：isAlsoDeleteServerMessage = false
  // 为自己（含服务端，多端同步）：isAlsoDeleteServerMessage = true
  // 为所有人：isAlsoDeleteServerMessage = true 且 isAlsoDeleteForEveryone = true
  Future<void> deleteMessages(
    List<ZIMMessage> msgList,
    ZIMMessageDeleteConfig config,
  ) async {
    await _messageService.deleteMessages(
      messageList: msgList,
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
      config: config,
    );
  }

  // 是否打开编辑模式，用于驱动 UI 从气泡变成输入框
  Future<void> enableEditMode(MessageModel msg, bool enable) async {
    final vm = ref.read(messageEnableEditModeProvider.notifier);
    if (enable) {
      vm.state = MessageKey(
        msg.zimMessage.localMessageID,
        msg.zimMessage.senderUserID,
        msg.zimMessage.orderKey,
      );
    } else {
      vm.state = null;
    }
  }

  // 编辑消息
  Future<void> editTextMessage(
    MessageModel msg,
    String text, {
    List<String>? atUserIDs,
    bool? isAtAll,
    String? extendedData,
  }) async {
    if (msg.type == MessageType.text) {
      (msg.zimMessage as ZIMTextMessage).message = text;
    }
    if (atUserIDs != null) {
      msg.zimMessage.mentionedUserIDs = atUserIDs;
    }
    if (isAtAll != null) {
      msg.zimMessage.isMentionAll = isAtAll;
    }
    if (extendedData != null) {
      msg.zimMessage.extendedData = extendedData;
    }
    await _messageService.editMessage(message: msg);
  }

  Future<void> editCustomMessage(
    MessageModel msg, {
    String? message,
    int? subType,
    String? searchedContent,
    List<String>? atUserIDs,
    bool? isAtAll,
    String? extendedData,
  }) async {
    if (msg.type == MessageType.custom) {
      if (message != null) {
        (msg.zimMessage as ZIMCustomMessage).message = message;
      }
      if (subType != null) {
        (msg.zimMessage as ZIMCustomMessage).subType = subType;
      }
      if (searchedContent != null) {
        (msg.zimMessage as ZIMCustomMessage).searchedContent = searchedContent;
      }
    }
    if (atUserIDs != null) {
      msg.zimMessage.mentionedUserIDs = atUserIDs;
    }
    if (isAtAll != null) {
      msg.zimMessage.isMentionAll = isAtAll;
    }
    if (extendedData != null) {
      msg.zimMessage.extendedData = extendedData;
    }
    await _messageService.editMessage(message: msg);
  }

  // 增加消息表态
  Future<void> addMessageReaction(
    String reaction,
    MessageModel msg,
    int increaseCount,
  ) async {
    await _messageService.addMessageReaction(
      reaction: reaction,
      message: msg,
      increateCount: increaseCount,
    );
  }

  // 移除消息表态
  Future<void> removeMessageReaction(String reaction, MessageModel msg) async {
    await _messageService.removeMessageReaction(
      reaction: reaction,
      message: msg,
    );
  }

  // 移除自己的所有表态
  Future<void> removeMessageAllReactions(MessageModel msg) async {
    await _messageService.removeMessageAllReactions(message: msg);
  }

  // 获取最近一批获取到的消息是否为新消息
  bool getLatestMsgIsNew() {
    return _latestMsgIsNew;
  }

  // 查询消息表态成员详情
  /*Future<List<String>> queryMessageReactionUserList(
    String reaction,
    MessageModel msg,
  ) async {
    final ret = await _messageService.queryMessageReactionUserList(
      reaction: reaction,
      message: msg,
      count: 20,
    );
    return ret.item1;
  }*/

  // 加载更多的历史消息
  Future<void> loadMoreHistoryMessageList() async {
    final previousList = state.value ?? [];

    state = const AsyncLoading<List<ZIMMessage>>().copyWithPrevious(state);
    final result = await _queryHistoryMessageList(
      20,
      _nextMessage,
      true,
    ); // 注意：isReverse=true 表示向前翻页
    if (result.isEmpty) {
      state = AsyncData(previousList);
      return;
    }

    final updated = [...result.map((e) => e), ...previousList];
    state = AsyncData(updated);
  }

  Future<void> loadMoreLatestMessageList() async {
    final previousList = state.value ?? [];

    state = const AsyncLoading<List<ZIMMessage>>().copyWithPrevious(state);
    final result = await _queryHistoryMessageList(
      20,
      _nextMessage,
      false,
    ); // 注意：isReverse=false 表示向后翻页
    if (result.isEmpty) {
      state = AsyncData(previousList);
      return;
    }

    final updated = [...previousList, ...result.map((e) => e)];
    state = AsyncData(updated);
  }

  Future<List<ZIMMessage>> _queryHistoryMessageList(
    int count,
    MessageModel? nextFlag,
    bool isReverse,
  ) async {
    // 初始化时加载会话列表
    final result = await _messageService.queryHistoryMessageList(
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
      count: count,
      nextMessage: nextFlag?.zimMessage,
      isReverse: isReverse,
      mode: ZIMMessageQueryMode.general,
    );
    if (result.isNotEmpty) {
      _latestMsgIsNew = false;
      if (isReverse) {
        _nextMessage = result.first;
      } else {
        _nextMessage = result.last;
      }
    }
    final visibleResult =
        result.where((msg) => msg.type != MessageType.command).toList();
    for (final msg in visibleResult) {
      _updateVMMessage(msg);
    }
    return visibleResult.map((e) => e.zimMessage).toList();
  }

  void _onMessageReceived(
    List<MessageModel> messageList,
    String conversationID,
    ZIMConversationType conversationType,
    bool isOfflineMessage,
  ) {
    // 检查是否是当前会话
    if (conversationID != _conversationKey.item1 ||
        conversationType != _conversationKey.item2) {
      return;
    }

    final selectedConversation = ref.read(selectedConversationIDProvider);
    if (_conversationKey.item1 == selectedConversation.item1 &&
        _conversationKey.item2 == selectedConversation.item2) {
      // TODO: 收到新消息时回调出去调用清理未读数
    }

    final currentList = state.value ?? [];
    final newMessages = <ZIMMessage>[];
    for (final msg in messageList) {
      // typing command 只交给 CommandMessageListViewModel 消费，
      // 不进入普通消息列表，避免显示成“不支持的消息类型”。
      if (msg.type == MessageType.command) continue;
      final exists = currentList.any(
        (m) => MessageModel.compareMessage(m, msg.zimMessage),
      );
      if (!exists) {
        newMessages.add(msg.zimMessage);
      }
      _updateVMMessage(msg);
    }

    if (newMessages.isNotEmpty) {
      _latestMsgIsNew = isOfflineMessage ? false : true;
      final updatedList = [...currentList, ...newMessages];
      updatedList.sort((a, b) => a.orderKey.compareTo(b.orderKey));
      state = AsyncData(updatedList);
    }
  }

  Future<void> sendVisibleMessageReceiptsRead(
    List<ZIMMessage> messageList,
  ) async {
    final receiptMessages =
        messageList
            .where(
              (message) =>
                  message.direction == ZIMMessageDirection.receive &&
                  message.receiptStatus != ZIMMessageReceiptStatus.none,
            )
            .toList();
    if (receiptMessages.isEmpty) return;

    if (_conversationKey.item2 == ZIMConversationType.peer &&
        AppConfig().enableAutoConversationReceiptRead) {
      final conversationService =
          ref.read(ZIMSDKServiceProvider).getConversationService();
      await conversationService.sendConversationMessageReceiptRead(
        conversationID: _conversationKey.item1,
        conversationType: _conversationKey.item2,
      );
      return;
    }

    await _messageService.sendMessageReceiptsRead(
      messageList: receiptMessages,
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
    );
  }

  void _onMessageParamsChanged(List<MessageModel> messageList) {
    final currentList = state.value ?? [];
    final updatedList = [...currentList];
    bool needsSort = false;
    bool hasChanges = false;

    for (final msg in messageList) {
      final index = updatedList.indexWhere(
        (m) => MessageModel.compareMessage(m, msg.zimMessage),
      );

      if (index != -1) {
        hasChanges = true;
        final oldMsg = updatedList[index];
        if (oldMsg.orderKey != msg.zimMessage.orderKey) {
          print(
            '[DEMO] oldMsg orderKey: ${oldMsg.orderKey}, incoming msg orderKey:${msg.zimMessage.orderKey}',
          );
          needsSort = true;
        }
        updatedList[index] = msg.zimMessage;
        _updateVMMessage(msg);
      }
    }

    if (needsSort) {
      updatedList.sort((a, b) => a.orderKey.compareTo(b.orderKey));
    }
    // sentStatus 等字段变化时 orderKey 可能不变，也必须把 SDK 的最新消息对象
    // 写回列表；否则后续回执更新会从旧的 sending 对象覆盖单消息 Provider。
    if (hasChanges) {
      state = AsyncData(updatedList);
    }
  }

  void _onMessageDeleted(ZIMMessageDeletedInfo deletedInfo) {
    switch (deletedInfo.messageDeleteType) {
      case ZIMMessageDeleteType.messageListDeleted:
      case ZIMMessageDeleteType.messagesDestructed:
        if (!_isCurrentConversation(deletedInfo)) return;
        _removeMessagesByZIMMessages(deletedInfo.messageList);
        break;
      case ZIMMessageDeleteType.conversationAllMessagesDeleted:
        if (!_isCurrentConversation(deletedInfo)) return;
        _removeAllMessages();
        break;
      case ZIMMessageDeleteType.allConversationMessagesDeleted:
        _removeAllMessages();
        break;
    }
  }

  void _onMessageReceiptChanged(List<ZIMMessageReceiptInfo> infos) {
    for (final info in infos) {
      if (info.conversationID != _conversationKey.item1 ||
          info.conversationType != _conversationKey.item2) {
        continue;
      }

      final messageKey = _messageKeysByID[info.messageID.toString()];
      if (messageKey == null) continue;

      final provider = messageVMProvider(messageKey);
      final messageModel = ref.read(provider);
      messageModel.zimMessage.receiptStatus = info.status;
      ref.read(provider.notifier).updateMessage(messageModel);
    }
  }

  void _onConversationMessageReceiptChanged(List<ZIMMessageReceiptInfo> infos) {
    int? readBoundaryMessageSeq;
    for (final info in infos) {
      if (info.conversationID != _conversationKey.item1 ||
          info.conversationType != _conversationKey.item2) {
        continue;
      }

      final receiptMessage = _findMessageByID(info.messageID);
      if (receiptMessage == null) continue;
      if (readBoundaryMessageSeq == null ||
          receiptMessage.messageSeq > readBoundaryMessageSeq) {
        readBoundaryMessageSeq = receiptMessage.messageSeq;
      }
    }
    if (readBoundaryMessageSeq == null) return;

    final currentList = state.value ?? [];
    final updatedList = [...currentList];
    bool hasReceiptUpdates = false;
    for (var index = 0; index < updatedList.length; index++) {
      final listMessage = updatedList[index];
      final messageKey =
          _messageKeysByID[listMessage.messageID.toString()] ??
          MessageKey(
            listMessage.localMessageID,
            listMessage.senderUserID,
            listMessage.orderKey,
          );
      final provider = messageVMProvider(messageKey);
      final providerMessageModel = ref.read(provider);
      final messageModel =
          providerMessageModel.type == MessageType.unknown
              ? MessageModel(
                type: MessageModel.getMessageType(listMessage.type),
                zimMessage: listMessage,
              )
              : providerMessageModel;
      final latestMessage = messageModel.zimMessage;

      if (latestMessage.direction == ZIMMessageDirection.send &&
          latestMessage.receiptStatus == ZIMMessageReceiptStatus.processing &&
          latestMessage.messageSeq <= readBoundaryMessageSeq) {
        // 基于 Provider 中的最新消息更新，只修改 receiptStatus，避免把列表里
        // 旧对象的 sentStatus=sending 覆盖回去。
        latestMessage.receiptStatus = ZIMMessageReceiptStatus.done;
        updatedList[index] = latestMessage;
        ref.read(provider.notifier).updateMessage(messageModel);
        hasReceiptUpdates = true;
      }
    }
    if (hasReceiptUpdates) {
      state = AsyncData(updatedList);
    }
  }

  // 「回到原文」定位：把目标消息补进当前消息列表，并返回它。
  //
  // 采用双重定位：
  //   1. queryMessages 按 messageSeq 精确查询目标消息本身，确认它确实存在，
  //      并拿到它的 orderKey 作为翻页的停止条件；
  //   2. queryHistoryMessage 从当前列表最老的一条继续向前翻页，直到目标消息
  //      进入列表。之所以不直接把 queryMessages 的结果塞进列表，是因为那样会
  //      在目标消息和当前窗口之间留下一段空洞，跳过去之后上下滑动会看到
  //      不连续的聊天记录。
  //
  // 返回 null 表示这条消息在本地和服务端都已经找不到了（例如已被删除）。
  Future<ZIMMessage?> locateMessage({
    required dynamic messageID,
    required int messageSeq,
  }) async {
    final existed = _findMessageByID(messageID);
    if (existed != null) return existed;

    // 第一重定位
    final queried = await _messageService.queryMessagesBySeqs(
      messageSeqs: [messageSeq],
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
    );
    if (queried.isEmpty) {
      print('[DEMO] 回到原文失败：queryMessages 查不到 seq $messageSeq 的消息');
      return null;
    }
    final target = queried.first.zimMessage;

    // 第二重定位
    for (var page = 0; page < _locateMaxHistoryPage; page++) {
      final beforeLength = (state.value ?? const <ZIMMessage>[]).length;
      await loadMoreHistoryMessageList();
      final currentList = state.value ?? const <ZIMMessage>[];

      final found = _findMessageByID(messageID);
      if (found != null) return found;

      if (currentList.length == beforeLength) {
        // 已经翻到头了还没找到，说明本地历史里确实没有这条消息
        print('[DEMO] 回到原文失败：历史消息已翻到头仍未找到 messageID $messageID');
        return null;
      }
      // 已经翻过了目标消息的位置，再往前翻也没有意义
      final oldest = currentList.first;
      if (oldest.orderKey != 0 &&
          target.orderKey != 0 &&
          oldest.orderKey < target.orderKey) {
        print('[DEMO] 回到原文失败：已翻过目标消息位置，messageID $messageID 不在本地列表中');
        return null;
      }
    }

    print('[DEMO] 回到原文失败：翻页次数超过上限 $_locateMaxHistoryPage');
    return null;
  }

  // 源消息被回复的条数发生变化：只带回了 messageID 和最新条数，
  // 因此到列表里找到对应的源消息并就地更新 rootRepliedCount。
  void _onMessageRepliedCountChanged(
    List<ZIMMessageRootRepliedCountInfo> infos,
  ) {
    for (final info in infos) {
      if (info.conversationID != _conversationKey.item1 ||
          info.conversationType != _conversationKey.item2) {
        continue;
      }

      final messageKey = _messageKeysByID[info.messageID.toString()];
      if (messageKey == null) continue;

      final provider = messageVMProvider(messageKey);
      final messageModel = ref.read(provider);
      messageModel.zimMessage.rootRepliedCount = info.count;
      ref.read(provider.notifier).updateMessage(messageModel);
    }
  }

  ZIMMessage? _findMessageByID(dynamic messageID) {
    final messageKey = _messageKeysByID[messageID.toString()];
    if (messageKey != null) {
      final messageModel = ref.read(messageVMProvider(messageKey));
      if (messageModel.type != MessageType.unknown) {
        return messageModel.zimMessage;
      }
    }

    for (final message in state.value ?? const <ZIMMessage>[]) {
      if (message.messageID.toString() == messageID.toString()) {
        return message;
      }
    }
    return null;
  }

  bool _isCurrentConversation(ZIMMessageDeletedInfo deletedInfo) {
    return deletedInfo.conversationID == _conversationKey.item1 &&
        deletedInfo.conversationType == _conversationKey.item2;
  }

  // 内部方法：用于更新消息对象属性之后使得 View 响应更新
  void _updateVMMessage(MessageModel msg) {
    // TODO: 临时方法，等后续查询社群成员信息支持之后再处理
    // msg.senderUserAvatarUrl = msg.zimMessage.senderUserID;
    final messageKey = MessageKey(
      msg.zimMessage.localMessageID,
      msg.zimMessage.senderUserID,
      msg.zimMessage.orderKey,
    );
    if (msg.zimMessage.messageID != 0) {
      _messageKeysByID[msg.zimMessage.messageID.toString()] = messageKey;
    }
    ref.read(messageVMProvider(messageKey).notifier).updateMessage(msg);
  }

  // 内部方法：维护 List<ZIMMessage> 列表，有增加的情况下会通知 view 去响应
  void addMessageIfAbsent(MessageModel msg) {
    final currentList = state.value ?? [];

    // 在 state 当前列表中查找是否存在等价的消息
    final alreadyExists = currentList.any((m) {
      return MessageModel.compareMessage(m, msg.zimMessage);
    });

    if (!alreadyExists) {
      _latestMsgIsNew = true;
      _updateVMMessage(msg); // 保证单个 VM 被更新
      state = AsyncData([...currentList, msg.zimMessage]);
    }
  }

  // 内部方法：维护 List<ZIMMessage> 列表，有删除的情况下会通知 view 去响应
  void _removeMessagesByZIMMessages(List<ZIMMessage> removeList) {
    if (removeList.isEmpty) return;
    final currentList = state.value ?? [];

    final removedMessages =
        currentList.where((cachedMsg) {
          return removeList.any(
            (toRemove) => MessageModel.compareMessage(toRemove, cachedMsg),
          );
        }).toList();
    if (removedMessages.isEmpty) return;

    final newList =
        currentList.where((cachedMsg) {
          return !removedMessages.contains(cachedMsg);
        }).toList();

    _invalidateMessageViewModels(removedMessages);
    state = AsyncData(newList);
  }

  void _removeAllMessages() {
    final currentList = state.value ?? [];
    _invalidateMessageViewModels(currentList);
    _nextMessage = null;
    _latestMsgIsNew = false;
    _messageKeysByID.clear();
    state = const AsyncData([]);
  }

  void _invalidateMessageViewModels(List<ZIMMessage> messageList) {
    for (final message in messageList) {
      final messageKey = MessageKey(
        message.localMessageID,
        message.senderUserID,
        message.orderKey,
      );
      _messageKeysByID.removeWhere((_, key) => key == messageKey);
      ref.invalidate(messageVMProvider(messageKey));
    }
  }

  // 内部方法：用于 message 内部属性更新从而触发 View 的渲染更新
  void _updateMessageWhenFound(MessageModel msg) {
    final currentList = state.value ?? [];

    // 在 state 当前列表中查找是否存在等价的消息
    final alreadyExists = currentList.any((m) {
      return MessageModel.compareMessage(m, msg.zimMessage);
    });

    if (alreadyExists) {
      _updateVMMessage(msg); // 保证单个 VM 被更新
    }
  }
}
