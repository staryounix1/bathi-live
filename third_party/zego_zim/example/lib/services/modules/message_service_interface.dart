import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

typedef OnMessageAttached = void Function(MessageModel message);
typedef OnMediaMessageUploadingProgress = void Function(MessageModel message);
typedef OnMediaDownloadingProgress = void Function(MessageModel message);

typedef OnMessageReceived =
    void Function(
      List<MessageModel> messageList,
      String conversationID,
      ZIMConversationType conversationType,
      bool isOfflineMessage,
    );

typedef OnMessageParamsChanged =
    void Function(List<MessageModel> changedMessageList);

typedef OnMessageDeleted = void Function(ZIMMessageDeletedInfo deletedInfo);

typedef OnMessageReceiptChanged =
    void Function(List<ZIMMessageReceiptInfo> infos);

typedef OnConversationMessageReceiptChanged =
    void Function(List<ZIMMessageReceiptInfo> infos);

typedef OnMessageReactionUserListChanged =
    void Function(List<ZIMMessageReactionUserChangeInfo> changedInfoList);

/// 消息置顶状态变化（置顶 / 取消置顶 / 置顶信息更新）
typedef OnMessagePinStatusChanged =
    void Function(List<ZIMMessagePinStatusChangeInfo> changeInfoList);

/// 源消息被回复的条数变化
typedef OnMessageRepliedCountChanged =
    void Function(List<ZIMMessageRootRepliedCountInfo> infos);

abstract class IMessageService {
  final List<OnMessageReceived> onMessageReceivedListeners = [];
  final List<OnMessageParamsChanged> onMessageParamsChangedListeners = [];
  final List<OnMessageDeleted> onMessageDeletedListeners = [];
  final List<OnMessageReceiptChanged> onMessageReceiptChangedListeners = [];
  final List<OnConversationMessageReceiptChanged>
  onConversationMessageReceiptChangedListeners = [];
  final List<OnMessageReactionUserListChanged>
  onMessageReactionUserListChanged = [];
  final List<OnMessageRepliedCountChanged>
  onMessageRepliedCountChangedListeners = [];
  final List<OnMessagePinStatusChanged> onMessagePinStatusChangedListeners = [];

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
  });

  Future<void> cancelSendingMessage({required MessageModel message});

  Future<void> downloadMediaFile({
    required MessageModel message,
    required ZIMMediaFileType fileType,
    int messageInfoIndex = 0,
    OnMediaDownloadingProgress? onMediaDownloading,
  });

  Future<void> revokeMessage({required MessageModel message});

  Future<void> deleteMessages({
    required List<ZIMMessage> messageList,
    required String conversationID,
    required ZIMConversationType conversationType,
    required ZIMMessageDeleteConfig config,
  });

  Future<void> editMessage({required MessageModel message});

  Future<void> sendMessageReceiptsRead({
    required List<ZIMMessage> messageList,
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  Future<void> addMessageReaction({
    required String reaction,
    required MessageModel message,
    int? increateCount,
  });

  Future<void> removeMessageReaction({
    required String reaction,
    required MessageModel message,
  });

  Future<void> removeMessageAllReactions({required MessageModel message});

  Future<Tuple2<List<UserInfoModel>, int?>> queryMessageReactionUserList({
    required String reaction,
    required MessageModel message,
    required int count,
    int? nextFlag,
  });

  /// 回复消息：把 [message] 作为 [toOriginalMessage] 的回复发送出去。
  Future<MessageModel> replyMessage({
    required ZIMMessage message,
    required ZIMMessage toOriginalMessage,
    required String conversationID,
    required ZIMConversationType conversationType,
    String? peerUserID,
    bool hasReceipt = false,
    OnMessageAttached? onAttached,
    OnMediaMessageUploadingProgress? onMediaUploading,
  });

  /// 查询 [message] 所在回复树的回复列表。
  ///
  /// 无论传入的是源消息还是其中任意一条回复消息，SDK 都会返回同一棵树。
  Future<ZIMMessageRepliedListQueriedResult> queryMessageRepliedList({
    required ZIMMessage message,
    required int count,
    int nextFlag = 0,
  });

  /// 置顶 / 取消置顶一条消息。
  Future<void> pinMessage({
    required ZIMMessage message,
    required bool isPinned,
    bool disableAutoReplace = false,
  });

  /// 查询会话内当前的置顶消息列表。
  Future<List<MessageModel>> queryPinnedMessageList({
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  /// 按 messageSeq 精确查询消息，用于「回到原文」的第一重定位。
  Future<List<MessageModel>> queryMessagesBySeqs({
    required List<int> messageSeqs,
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  Future<List<MessageModel>> queryHistoryMessageList({
    required String conversationID,
    required ZIMConversationType conversationType,
    required int count,
    ZIMMessage? nextMessage,
    bool isReverse = true,
    ZIMMessageQueryMode mode = ZIMMessageQueryMode.general,
  });

  Future<List<MessageModel>> queryCombineMessageDetail({
    required MessageModel rootMessage,
  });

  Future<Tuple2<List<MessageModel>, ZIMMessage?>> searchLocalMessage({
    required String conversationID,
    required ZIMConversationType conversationType,
    required int count,
    ZIMMessage? nextMessage,
    ZIMMessageSearchConfig? config,
  });

  void addMessageReceivedListener(OnMessageReceived listener) {
    onMessageReceivedListeners.add(listener);
  }

  void removeMessageReceivedListener(OnMessageReceived listener) {
    onMessageReceivedListeners.remove(listener);
  }

  void addMessageParamsChangedListener(OnMessageParamsChanged listener) {
    onMessageParamsChangedListeners.add(listener);
  }

  void removeMessageParamsChangedListener(OnMessageParamsChanged listener) {
    onMessageParamsChangedListeners.remove(listener);
  }

  void addMessageDeletedListener(OnMessageDeleted listener) {
    onMessageDeletedListeners.add(listener);
  }

  void removeMessageDeletedListener(OnMessageDeleted listener) {
    onMessageDeletedListeners.remove(listener);
  }

  void addMessageReceiptChangedListener(OnMessageReceiptChanged listener) {
    onMessageReceiptChangedListeners.add(listener);
  }

  void removeMessageReceiptChangedListener(OnMessageReceiptChanged listener) {
    onMessageReceiptChangedListeners.remove(listener);
  }

  void addConversationMessageReceiptChangedListener(
    OnConversationMessageReceiptChanged listener,
  ) {
    onConversationMessageReceiptChangedListeners.add(listener);
  }

  void removeConversationMessageReceiptChangedListener(
    OnConversationMessageReceiptChanged listener,
  ) {
    onConversationMessageReceiptChangedListeners.remove(listener);
  }

  void addMessageReactionUserListChangedListener(
    OnMessageReactionUserListChanged listener,
  ) {
    onMessageReactionUserListChanged.add(listener);
  }

  void removeMessageReactionUserListChangedListener(
    OnMessageReactionUserListChanged listener,
  ) {
    onMessageReactionUserListChanged.remove(listener);
  }

  void addMessageRepliedCountChangedListener(
    OnMessageRepliedCountChanged listener,
  ) {
    onMessageRepliedCountChangedListeners.add(listener);
  }

  void removeMessageRepliedCountChangedListener(
    OnMessageRepliedCountChanged listener,
  ) {
    onMessageRepliedCountChangedListeners.remove(listener);
  }

  void addMessagePinStatusChangedListener(OnMessagePinStatusChanged listener) {
    onMessagePinStatusChangedListeners.add(listener);
  }

  void removeMessagePinStatusChangedListener(
    OnMessagePinStatusChanged listener,
  ) {
    onMessagePinStatusChangedListeners.remove(listener);
  }
}
