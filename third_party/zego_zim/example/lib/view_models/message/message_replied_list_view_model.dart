import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';

/// 回复列表详情页的数据模型：一棵回复树 = 一条源消息 + 若干条回复消息。
class MessageRepliedListModel {
  /// 源（根）消息的回复信息，其中 message 字段为源消息本体。
  final ZIMMessageRootRepliedInfo rootRepliedInfo;

  /// 该源消息下的回复消息列表，按 orderKey 升序。
  final List<ZIMMessage> replyList;

  /// 分页锚点，为 0 表示已经拉完了。
  final int nextFlag;

  const MessageRepliedListModel({
    required this.rootRepliedInfo,
    required this.replyList,
    required this.nextFlag,
  });

  bool get hasMore => nextFlag != 0;

  MessageRepliedListModel copyWith({
    ZIMMessageRootRepliedInfo? rootRepliedInfo,
    List<ZIMMessage>? replyList,
    int? nextFlag,
  }) {
    return MessageRepliedListModel(
      rootRepliedInfo: rootRepliedInfo ?? this.rootRepliedInfo,
      replyList: replyList ?? this.replyList,
      nextFlag: nextFlag ?? this.nextFlag,
    );
  }
}

/// ✅ Provider 定义
///
/// family 的入参是「被点击的那条消息」：既可以是源消息本身，也可以是回复树里的
/// 任意一条回复消息，SDK 都会返回同一棵回复树。
final messageRepliedListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<MessageRepliedListViewModel, MessageRepliedListModel, ZIMMessage>(
      MessageRepliedListViewModel.new,
    );

// ✅ ViewModel 实现
class MessageRepliedListViewModel
    extends
        AutoDisposeFamilyAsyncNotifier<MessageRepliedListModel, ZIMMessage> {
  static const int _pageCount = 20;

  late final IMessageService _messageService;
  late final ZIMMessage _anchorMessage;

  @override
  Future<MessageRepliedListModel> build(ZIMMessage anchorMessage) async {
    _messageService = ref.read(ZIMSDKServiceProvider).getMessageService();
    _anchorMessage = anchorMessage;
    ref.onDispose(() {
      print('[VM dispose] MessageRepliedListViewModel dispose.');
      _messageService.removeMessageParamsChangedListener(
        _onMessageParamsChanged,
      );
    });
    _messageService.addMessageParamsChangedListener(_onMessageParamsChanged);

    return await _queryRepliedList(nextFlag: 0);
  }

  /// 加载下一页回复消息
  Future<void> loadMoreRepliedList() async {
    final previous = state.value;
    if (previous == null || !previous.hasMore) return;

    state = const AsyncLoading<MessageRepliedListModel>().copyWithPrevious(
      state,
    );
    final result = await _queryRepliedList(nextFlag: previous.nextFlag);
    state = AsyncData(
      result.copyWith(replyList: [...previous.replyList, ...result.replyList]),
    );
  }

  /// 重新拉取整棵回复树
  Future<void> refreshRepliedList() async {
    state = const AsyncLoading<MessageRepliedListModel>().copyWithPrevious(
      state,
    );
    state = await AsyncValue.guard(() => _queryRepliedList(nextFlag: 0));
  }

  Future<MessageRepliedListModel> _queryRepliedList({
    required int nextFlag,
  }) async {
    final result = await _messageService.queryMessageRepliedList(
      message: _anchorMessage,
      count: _pageCount,
      nextFlag: nextFlag,
    );

    // 媒体消息在详情页里要渲染真实内容（缩略图、首帧、下载进度），
    // 这些都挂在 MessageModel 上，所以同步一份到 messageVMProvider。
    // 用的 MessageKey 和聊天列表完全一致，两边看到的是同一份状态。
    final rootMessage = result.rootRepliedInfo.message;
    if (rootMessage != null) {
      _syncMessageToVM(rootMessage);
    }
    for (final msg in result.messageList) {
      _syncMessageToVM(msg);
    }

    final replyList = [...result.messageList]
      ..sort((a, b) => a.orderKey.compareTo(b.orderKey));

    return MessageRepliedListModel(
      rootRepliedInfo: result.rootRepliedInfo,
      replyList: replyList,
      nextFlag: result.nextFlag,
    );
  }

  void _onMessageParamsChanged(List<MessageModel> messageList) {
    final current = state.value;
    if (current == null) return;

    final updatedList = [...current.replyList];
    bool hasChanges = false;

    for (final msg in messageList) {
      final index = updatedList.indexWhere(
        (m) => MessageModel.compareMessage(m, msg.zimMessage),
      );
      if (index != -1) {
        hasChanges = true;
        updatedList[index] = msg.zimMessage;
        // 详情页里可能有聊天列表还没加载到的老回复，这类消息的变更
        // 只有这里会同步，不能漏
        _syncMessageModelToVM(msg);
      }

      final rootMessage = current.rootRepliedInfo.message;
      if (rootMessage != null &&
          MessageModel.compareMessage(rootMessage, msg.zimMessage)) {
        hasChanges = true;
        current.rootRepliedInfo.message = msg.zimMessage;
        _syncMessageModelToVM(msg);
      }
    }

    if (hasChanges) {
      state = AsyncData(current.copyWith(replyList: updatedList));
    }
  }

  /// 下载详情页里媒体消息的文件。
  ///
  /// 进度直接写回 messageVMProvider 里的同一份 MessageModel，
  /// 所以详情页和聊天列表里的同一条消息会一起动。
  Future<void> downloadMediaFile(
    MessageModel msg,
    ZIMMediaFileType fileType,
  ) async {
    await _messageService.downloadMediaFile(
      message: msg,
      fileType: fileType,
      onMediaDownloading: (MessageModel downloadingMsg) {
        _syncMessageModelToVM(downloadingMsg);
      },
    );
  }

  void _syncMessageToVM(ZIMMessage message) {
    _syncMessageModelToVM(
      MessageModel(
        type: MessageModel.getMessageType(message.type),
        zimMessage: message,
      ),
    );
  }

  void _syncMessageModelToVM(MessageModel msg) {
    ref
        .read(
          messageVMProvider(
            MessageKey(
              msg.zimMessage.localMessageID,
              msg.zimMessage.senderUserID,
              msg.zimMessage.orderKey,
            ),
          ).notifier,
        )
        .updateMessage(msg);
  }
}
