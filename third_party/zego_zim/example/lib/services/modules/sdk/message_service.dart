import 'package:tuple/tuple.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/app_config.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/modules/sdk/conversation_service.dart';
import 'package:zego_zim_example/services/modules/sdk/user_service.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';
import 'package:zego_zim/zego_zim.dart';

class MessageService extends IMessageService {
  static final MessageService _instance = MessageService._internal();
  factory MessageService() => _instance;
  MessageService._internal() {
    //ZIMEventHandler.onPeerMessageReceived = _onPeerMessageReceived;
    //ZIMEventHandler.onGroupMessageReceived = _onGroupMessageReceived;
    ZIMEventHandler.onMessageReceived = _onMessageReceived;
    //ZIMEventHandler.onBroadcastMessageReceived = _onBroadcastMessageReceived;
    ZIMEventHandler.onMessageSentStatusChanged = _onMessageSentStatusChanged;
    ZIMEventHandler.onMessageReceiptChanged = _onMessageReceiptChanged;
    ZIMEventHandler.onConversationMessageReceiptChanged =
        _onConversationMessageReceiptChanged;
    ZIMEventHandler.onMessageRevokeReceived = _onMessageRevokeReceived;
    ZIMEventHandler.onMessageReactionsChanged = _onMessageReactionsChanged;
    ZIMEventHandler.onMessageDeleted = _onMessageDeleted;
    ZIMEventHandler.onMessageRepliedInfoChanged = _onMessageRepliedInfoChanged;
    ZIMEventHandler.onMessageRepliedCountChanged =
        _onMessageRepliedCountChanged;
    ZIMEventHandler.onMessagePinStatusChanged = _onMessagePinStatusChanged;
    ZIMEventHandler.onMessageEdited = _onMessageEdited;
  }

  @override
  Future<MessageModel> sendMessage({
    required ZIMMessage message,
    required String conversationID,
    required ZIMConversationType conversationType,
    String? peerUserID,
    bool? isResend,
    bool hasReceipt = false,
    bool disableUnreadMessageCount = false,
    OnMessageAttached? onAttached,
    OnMediaMessageUploadingProgress? onMediaUploading,
  }) async {
    final model = makeMessageModel(message);
    final notification = ZIMMessageSendNotification(
      onMessageAttached: (ZIMMessage message) {
        model.updateZIMMessage(message);
        onAttached?.call(model);
      },
      onMediaUploadingProgress: (
        ZIMMessage message,
        int currentFileSize,
        int totalFileSize,
      ) {
        model.updateZIMMessage(message);
        model.updateCurrentUploadSize(currentFileSize);
        onMediaUploading?.call(model);
      },
    );
    print('当前发送消息的真正会话 ID: $conversationID');
    final pushConfig = await _buildMessagePushConfig(
      message,
      conversationID,
      conversationType,
    );
    final ret = await ZIM.getInstance()!.sendMessage(
      message,
      conversationID,
      conversationType,
      ZIMMessageSendConfig(
        pushConfig: pushConfig,
        isRetrySend: isResend ?? false,
        hasReceipt: hasReceipt,
        disableUnreadMessageCount: disableUnreadMessageCount,
        toPeerUserID: peerUserID ?? '',
      ),
      notification,
    );
    model.updateZIMMessage(ret.message);
    return model;
  }

  /// 推送内容中消息文本的最大长度，超出部分直接截断。
  static const int _maxPushContentLength = 128;

  /// 组装 sendMessage 的离线推送配置。
  ///
  /// title 按会话类型取值：单聊优先自己的 userName（空则 userID）；
  /// 群聊 / 频道优先会话名称（即 groupName / channelName，空则对应 ID）。
  /// content 文本消息取原文并截断到 [_maxPushContentLength] 字符，
  /// 其他类型复用消息概要文案。
  Future<ZIMPushConfig?> _buildMessagePushConfig(
    ZIMMessage message,
    String conversationID,
    ZIMConversationType conversationType,
  ) async {
    final String title;
    if (conversationType == ZIMConversationType.peer) {
      title = await _selfDisplayName();
    } else {
      // 群聊 / 频道（及其他带会话名的类型）：优先会话名称，查不到或为空时退化为会话 ID
      String conversationName = '';
      try {
        final conversation = await ConversationService().queryConversation(
          convID: conversationID,
          convType: conversationType,
        );
        conversationName = conversation.conversationName;
      } catch (_) {
        // 本地还没有该会话（例如首条消息），直接用 ID 兜底
      }
      title = conversationName.isNotEmpty ? conversationName : conversationID;
    }

    final String content;
    if (message.type == ZIMMessageType.text) {
      final raw = (message as ZIMTextMessage).message;
      content =
          raw.length <= _maxPushContentLength
              ? raw
              : raw.substring(0, _maxPushContentLength);
    } else {
      content = MessageSummaryUtils.summaryOfMessage(message);
    }

    return AppConfig().buildMessagePushConfig(title: title, content: content);
  }

  /// 自己的展示名：优先 userName，空则 userID。
  Future<String> _selfDisplayName() async {
    UserInfoModel? self = UserService().getSelfUserInfo();
    if (self == null) {
      // 本地缓存没有（例如刚登录还没来得及查），现场查一次
      try {
        self = await UserService().querySelfUserInfo();
      } catch (_) {
        // 查询失败不影响发消息，走 userID 兜底
      }
    }
    if (self != null) {
      if (self.userName.isNotEmpty) return self.userName;
      if (self.userID.isNotEmpty) return self.userID;
    }
    return AppConfig().currentUserID ?? '';
  }

  @override
  Future<void> cancelSendingMessage({required MessageModel message}) async {
    return await ZIM.getInstance()!.cancelSendingMessage(
      message.zimMessage,
      ZIMSendingMessageCancelConfig(),
    );
  }

  @override
  Future<void> downloadMediaFile({
    required MessageModel message,
    required ZIMMediaFileType fileType,
    int messageInfoIndex = 0,
    OnMediaDownloadingProgress? onMediaDownloading,
  }) async {
    progress(ZIMMessage zimMessage, int currentFileSize, int totalFileSize) {
      message.updateCurrentDownloadSize(
        currentFileSize,
        totalFileSize,
        fileType,
      );
      onMediaDownloading?.call(message);
    }

    final ret = await ZIM.getInstance()!.downloadMediaFile(
      message.zimMessage,
      fileType,
      ZIMMediaDownloadConfig(messageInfoIndex: messageInfoIndex),
      progress,
    );
    message.updateZIMMessage(ret.message);

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<MessageModel> replyMessage({
    required ZIMMessage message,
    required ZIMMessage toOriginalMessage,
    required String conversationID,
    required ZIMConversationType conversationType,
    String? peerUserID,
    bool hasReceipt = false,
    OnMessageAttached? onAttached,
    OnMediaMessageUploadingProgress? onMediaUploading,
  }) async {
    final model = makeMessageModel(message);
    final notification = ZIMMessageSendNotification(
      onMessageAttached: (ZIMMessage message) {
        model.updateZIMMessage(message);
        onAttached?.call(model);
      },
      onMediaUploadingProgress: (
        ZIMMessage message,
        int currentFileSize,
        int totalFileSize,
      ) {
        model.updateZIMMessage(message);
        model.updateCurrentUploadSize(currentFileSize);
        onMediaUploading?.call(model);
      },
    );
    print(
      '当前回复消息的真正会话 ID: $conversationID，'
      '源消息 messageID: ${toOriginalMessage.messageID}',
    );
    final ret = await ZIM.getInstance()!.replyMessage(
      message,
      toOriginalMessage,
      ZIMMessageSendConfig(
        hasReceipt: hasReceipt,
        toPeerUserID: peerUserID ?? '',
      ),
      notification,
    );
    model.updateZIMMessage(ret.message);
    return model;
  }

  @override
  Future<ZIMMessageRepliedListQueriedResult> queryMessageRepliedList({
    required ZIMMessage message,
    required int count,
    int nextFlag = 0,
  }) async {
    return await ZIM.getInstance()!.queryMessageRepliedList(
      message,
      ZIMMessageRepliedListQueryConfig(nextFlag: nextFlag, count: count),
    );
  }

  @override
  Future<void> pinMessage({
    required ZIMMessage message,
    required bool isPinned,
    bool disableAutoReplace = false,
  }) async {
    // 和删除消息不同，pinMessage 成功后 SDK 会在「本端」也抛一次
    // onMessagePinStatusChanged（内部走 HandlePinInfoList），
    // 且回调里的消息才带着服务端下发的 pinnedTime / pinnedUserID。
    // 而这里的入参 message 是调用方手上的旧对象，pinnedTime 还是 0，
    // 所以绝对不能拿它自己补一次回调，否则置顶栏会拿到一条时间为 0 的脏数据。
    await ZIM.getInstance()!.pinMessage(
      message: message,
      isPinned: isPinned,
      config: ZIMMessagePinConfig(disableAutoReplace: disableAutoReplace),
    );
  }

  @override
  Future<List<MessageModel>> queryPinnedMessageList({
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    final ret = await ZIM.getInstance()!.queryPinnedMessageList(
      conversationID,
      conversationType,
    );
    return ret.messageList.map((m) => makeMessageModel(m)).toList();
  }

  @override
  Future<List<MessageModel>> queryMessagesBySeqs({
    required List<int> messageSeqs,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    final ret = await ZIM.getInstance()!.queryMessages(
      messageSeqs,
      conversationID,
      conversationType,
    );
    return ret.messageList.map((m) => makeMessageModel(m)).toList();
  }

  @override
  Future<List<MessageModel>> queryHistoryMessageList({
    required String conversationID,
    required ZIMConversationType conversationType,
    required int count,
    ZIMMessage? nextMessage,
    bool isReverse = true,
    ZIMMessageQueryMode mode = ZIMMessageQueryMode.general,
  }) async {
    final config = ZIMMessageQueryConfig(
      nextMessage: nextMessage,
      count: count,
      reverse: isReverse,
      mode: mode,
    );
    final ret = await ZIM.getInstance()!.queryHistoryMessage(
      conversationID,
      conversationType,
      config,
    );
    return ret.messageList.map((m) => makeMessageModel(m)).toList();
  }

  @override
  Future<void> revokeMessage({required MessageModel message}) async {
    // 撤回也支持离线推送（受接收方 messageOfflinePushEnabled 管控）：
    // 被撤回方离线时收到「对方撤回了一条消息」的推送
    final config = ZIMMessageRevokeConfig()
      ..pushConfig = (ZIMPushConfig()
        ..title = 'ZIM Demo'
        ..content = '对方撤回了一条消息');
    final ret = await ZIM.getInstance()!.revokeMessage(
      message.zimMessage,
      config,
    );
    message.updateMsgType(MessageType.revoke);
    message.updateZIMMessage(ret.message);

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<void> deleteMessages({
    required List<ZIMMessage> messageList,
    required String conversationID,
    required ZIMConversationType conversationType,
    required ZIMMessageDeleteConfig config,
  }) async {
    await ZIM.getInstance()!.deleteMessages(
      messageList,
      conversationID,
      conversationType,
      config,
    );
    // onMessageDeleted 只会回调到「执行删除的用户的其他端」，当前端不会收到，
    // 因此这里主动通知一次，让本端列表同步移除。
    final deletedInfo = ZIMMessageDeletedInfo(
      conversationID: conversationID,
      conversationType: conversationType,
      messageDeleteType: ZIMMessageDeleteType.messageListDeleted,
      messageList: messageList,
    );
    for (final listener in onMessageDeletedListeners) {
      listener(deletedInfo);
    }
  }

  @override
  Future<void> editMessage({
    required MessageModel message,
    OnMediaMessageUploadingProgress? onMediaUploading,
  }) async {
    final config = ZIMMessageEditConfig();
    final notification = ZIMMessageSendNotification(
      onMessageAttached: (ZIMMessage message) {},
      onMediaUploadingProgress: (
        ZIMMessage zimMsg,
        int currentFileSize,
        int totalFileSize,
      ) {
        message.updateZIMMessage(zimMsg);
        message.updateCurrentUploadSize(currentFileSize);
        onMediaUploading?.call(message);
      },
    );
    final ret = await ZIM.getInstance()!.editMessage(
      message.zimMessage,
      config,
      notification,
    );
    message.updateZIMMessage(ret.message);

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<void> sendMessageReceiptsRead({
    required List<ZIMMessage> messageList,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    const maxBatchSize = 10;
    for (var start = 0; start < messageList.length; start += maxBatchSize) {
      final end =
          start + maxBatchSize < messageList.length
              ? start + maxBatchSize
              : messageList.length;
      await ZIM.getInstance()!.sendMessageReceiptsRead(
        messageList.sublist(start, end),
        conversationID,
        conversationType,
      );
    }
  }

  @override
  Future<void> addMessageReaction({
    required String reaction,
    required MessageModel message,
    int? increateCount,
  }) async {
    final ret = await ZIM.getInstance()!.addMessageReaction(
      reactionType: reaction,
      message: message.zimMessage,
      config: ZIMMessageReactionAddConfig(increaseCount: increateCount ?? 0),
    );
    /*final index = message.zimMessage.reactions.indexWhere(
      (r) => r.reactionType == reaction,
    );
    if (index != -1) {
      message.zimMessage.reactions[index] = ret.reaction;
    } else {
      message.zimMessage.reactions.add(ret.reaction);
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }*/
    return;
  }

  @override
  Future<void> removeMessageReaction({
    required String reaction,
    required MessageModel message,
  }) async {
    final ret = await ZIM.getInstance()!.deleteMessageReaction(
      reactionType: reaction,
      message: message.zimMessage,
    );
    /*final index = message.zimMessage.reactions.indexWhere(
      (r) => r.reactionType == reaction,
    );
    if (index != -1) {
      if (ret.reaction.totalCount == 0) {
        message.zimMessage.reactions.removeAt(index);
      } else {
        message.zimMessage.reactions[index] = ret.reaction;
      }
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }*/
    return;
  }

  @override
  Future<void> removeMessageAllReactions({
    required MessageModel message,
  }) async {
    return await ZIM.getInstance()!.deleteMessageAllReactions(
      message: message.zimMessage,
    );
  }

  @override
  Future<Tuple2<List<UserInfoModel>, int?>> queryMessageReactionUserList({
    required String reaction,
    required MessageModel message,
    required int count,
    int? nextFlag,
  }) async {
    final ret = await ZIM.getInstance()!.queryMessageReactionUserList(
      message.zimMessage,
      ZIMMessageReactionUserQueryConfig(
        reactionType: reaction,
        count: count,
        nextFlag: nextFlag ?? 0,
      ),
    );

    List<UserInfoModel> userInfoModelList = [];
    for (final userInfo in ret.userInfoList) {
      userInfoModelList.add(
        UserInfoModel.fromZIMMessageReactionUserFullInfo(userInfo),
      );
    }
    return Tuple2(userInfoModelList, ret.nextFlag != 0 ? ret.nextFlag : null);
  }

  @override
  Future<List<MessageModel>> queryCombineMessageDetail({
    required MessageModel rootMessage,
  }) async {
    final ret = await ZIM.getInstance()!.queryCombineMessageDetail(
      rootMessage.zimMessage as ZIMCombineMessage,
    );
    List<MessageModel> subMsgModelList = [];
    for (final subMsg in ret.message.messageList) {
      subMsgModelList.add(makeMessageModel(subMsg));
    }

    return subMsgModelList;
  }

  @override
  Future<Tuple2<List<MessageModel>, ZIMMessage?>> searchLocalMessage({
    required String conversationID,
    required ZIMConversationType conversationType,
    required int count,
    ZIMMessage? nextMessage,
    ZIMMessageSearchConfig? config,
  }) async {
    ZIMMessageSearchConfig finalConfig = config ?? ZIMMessageSearchConfig();
    finalConfig.count = count;
    finalConfig.nextMessage = nextMessage;
    final ret = await ZIM.getInstance()!.searchLocalMessages(
      conversationID,
      conversationType,
      finalConfig,
    );
    List<MessageModel> messageModelList = [];
    for (final msg in ret.messageList) {
      messageModelList.add(makeMessageModel(msg));
    }
    print('[DEMO] SDK 搜索消息完成');

    return Tuple2(messageModelList, ret.nextMessage);
  }

  void _onPeerMessageReceived(
    ZIM zim,
    List<ZIMMessage> messageList,
    ZIMMessageReceivedInfo info,
    String conversationID,
  ) {
    List<MessageModel> messageModelList = [];
    for (final message in messageList) {
      messageModelList.add(
        makeMessageModel(message)..isOfflineMessage = info.isOfflineMessage,
      );
    }

    for (final listener in onMessageReceivedListeners) {
      listener(
        messageModelList,
        info.conversationID,
        info.conversationType,
        info.isOfflineMessage,
      );
    }
  }

  void _onGroupMessageReceived(
    ZIM zim,
    List<ZIMMessage> messageList,
    ZIMMessageReceivedInfo info,
    String conversationID,
  ) {
    List<MessageModel> messageModelList = [];
    for (final message in messageList) {
      messageModelList.add(
        makeMessageModel(message)..isOfflineMessage = info.isOfflineMessage,
      );
    }

    for (final listener in onMessageReceivedListeners) {
      listener(
        messageModelList,
        info.conversationID,
        info.conversationType,
        info.isOfflineMessage,
      );
    }
  }

  void _onMessageReceived(ZIM zim, ZIMMessageReceivedEventResult result) {
    List<MessageModel> messageModelList = [];
    for (final message in result.messageList) {
      messageModelList.add(
        makeMessageModel(message)
          ..isOfflineMessage = result.receivedInfo.isOfflineMessage,
      );
    }

    for (final listener in onMessageReceivedListeners) {
      listener(
        messageModelList,
        result.receivedInfo.conversationID,
        result.receivedInfo.conversationType,
        result.receivedInfo.isOfflineMessage,
      );
    }
  }

  void _onBroadcastMessageReceived(ZIM zim, ZIMMessage message) {}

  void _onMessageSentStatusChanged(
    ZIM zim,
    List<ZIMMessageSentStatusChangeInfo> infos,
  ) {
    List<MessageModel> messageModelList = [];
    for (final info in infos) {
      messageModelList.add(makeMessageModel(info.message!));
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener(messageModelList);
    }
  }

  void _onMessageReceiptChanged(ZIM zim, List<ZIMMessageReceiptInfo> infos) {
    for (final listener in onMessageReceiptChangedListeners) {
      listener(infos);
    }
  }

  void _onConversationMessageReceiptChanged(
    ZIM zim,
    List<ZIMMessageReceiptInfo> infos,
  ) {
    for (final listener in onConversationMessageReceiptChangedListeners) {
      listener(infos);
    }
  }

  void _onMessageRevokeReceived(ZIM zim, List<ZIMRevokeMessage> messageList) {
    List<MessageModel> messageModelList = [];
    for (final message in messageList) {
      messageModelList.add(makeMessageModel(message));
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener(messageModelList);
    }
  }

  void _onMessageReactionsChanged(
    ZIM zim,
    ZIMMessageReactionsChangedEventResult result,
  ) async {
    final changedMsgList = result.changeInfoList.map((r) => r.message).toList();
    List<MessageModel> messageModelList = [];
    for (final message in changedMsgList) {
      messageModelList.add(makeMessageModel(message));
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener(messageModelList);
    }

    for (final changeInfo in result.changeInfoList) {
      final changedUserList = changeInfo.userChangeInfoList;

      if (changedUserList.isNotEmpty) {
        // 实际上开发者一次仅会打开一条消息的详情，这里每条消息都给出去，由业务控制和过滤
        for (final listener in onMessageReactionUserListChanged) {
          listener(changedUserList);
        }
      }
    }
  }

  void _onMessageDeleted(ZIM zim, ZIMMessageDeletedInfo deletedInfo) {
    for (final listener in onMessageDeletedListeners) {
      listener(deletedInfo);
    }
  }

  void _onMessageRepliedInfoChanged(ZIM zim, List<ZIMMessage> messageList) {
    // 源消息被撤回 / 删除时，SDK 会把受影响的回复消息整条抛上来，
    // 回复消息自身的 repliedInfo.state 已经被校正过，直接走参数变更刷新气泡即可。
    List<MessageModel> messageModelList = [];
    for (final message in messageList) {
      messageModelList.add(makeMessageModel(message));
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener(messageModelList);
    }
  }

  void _onMessageRepliedCountChanged(
    ZIM zim,
    List<ZIMMessageRootRepliedCountInfo> infos,
  ) {
    // 这里只带回了 messageID 和最新的回复条数，没有完整消息对象，
    // 因此交给 VM 去列表里找到对应的源消息并更新 rootRepliedCount。
    for (final listener in onMessageRepliedCountChangedListeners) {
      listener(infos);
    }
  }

  void _onMessagePinStatusChanged(
    ZIM zim,
    List<ZIMMessagePinStatusChangeInfo> changeInfoList,
  ) {
    _dispatchPinStatusChanged(changeInfoList);
  }

  void _dispatchPinStatusChanged(
    List<ZIMMessagePinStatusChangeInfo> changeInfoList,
  ) {
    for (final info in changeInfoList) {
      if (info.pinStatus != ZIMMessagePinStatus.notPinned) continue;
      // 取消置顶时，SDK 是先从置顶表里把消息查出来、再删记录，
      // 因此回调带上来的消息对象上 pinnedTime / pinnedUserID 还留着旧值。
      // 气泡上的图钉只认 pinnedTime > 0，这里不抹掉的话图钉取消不掉。
      info.message.pinnedTime = 0;
      info.message.pinnedUserID = '';
    }

    for (final listener in onMessagePinStatusChangedListeners) {
      listener(changeInfoList);
    }

    // 变更信息里带的是完整消息对象，pinnedTime / pinnedUserID 都是新的，
    // 顺手走一遍普通的参数变更，聊天列表里那条消息的气泡图钉就会跟着刷新。
    final messageModelList =
        changeInfoList.map((info) => makeMessageModel(info.message)).toList();
    for (final listener in onMessageParamsChangedListeners) {
      listener(messageModelList);
    }
  }

  void _onMessageEdited(ZIM zim, List<ZIMMessage> messageList) {
    List<MessageModel> messageModelList = [];
    for (final message in messageList) {
      messageModelList.add(makeMessageModel(message));
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener(messageModelList);
    }
  }

  MessageModel makeMessageModel(ZIMMessage msg) {
    return MessageModel(type: saveConvertZIMMsgType(msg.type), zimMessage: msg);
  }

  MessageType saveConvertZIMMsgType(ZIMMessageType type) {
    switch (type) {
      case ZIMMessageType.text:
        return MessageType.text;
      case ZIMMessageType.image:
        return MessageType.image;
      case ZIMMessageType.file:
        return MessageType.file;
      case ZIMMessageType.audio:
        return MessageType.audio;
      case ZIMMessageType.video:
        return MessageType.video;
      case ZIMMessageType.revoke:
        return MessageType.revoke;
      case ZIMMessageType.tips:
        return MessageType.tips;
      case ZIMMessageType.combine:
        return MessageType.combine;
      case ZIMMessageType.multiple:
        return MessageType.multiple;
      case ZIMMessageType.custom:
        return MessageType.custom;
      case ZIMMessageType.barrage:
        return MessageType.barrage;
      case ZIMMessageType.command:
        return MessageType.command;
      case ZIMMessageType.unknown:
      default:
        return MessageType.unknown;
    }
  }
}
