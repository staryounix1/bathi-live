import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';

typedef ConversationKey = Tuple2<String, ZIMConversationType>;

class ConversationModel {
  // 会话 ID
  String conversationID;
  // 会话类型
  ZIMConversationType conversationType;
  // 关联 ID；频道会话中表示 communityID，自定义单聊中表示对端 userID
  String relatedID;

  /// 普通单聊的 conversationID 就是 userID；开启“同一用户多个单聊”后，
  /// conversationID 可自定义，此时 SDK 通过 relatedID 返回真实对端 userID。
  String get peerUserID => relatedID.isNotEmpty ? relatedID : conversationID;

  /// 普通单聊无需设置 toPeerUserID，只有自定义会话 ID 时才传给 SDK。
  String? get messageTargetPeerUserID =>
      peerUserID == conversationID ? null : peerUserID;
  // 会话名
  String conversationName;
  // 会话头像
  String conversationAvatarUrl;
  // 会话备注，peer 、group 专用
  String conversationAlias;
  // 会话属性 channel 专用
  Map<String, String> conversationAttributes;
  // 会话分组，目前通过会话属性实现，除了分组以外的 KV 用 attributes 承载
  String conversationCategory;
  // 会话免打扰状态
  ZIMConversationNotificationStatus notificationStatus;
  // 会话未读数
  int unreadMessageCount;
  // 会话是否置顶，channel 不支持
  bool isPinned;
  // 会话标记，channel 不支持
  List<int> marks;
  // 会话草稿
  String draft;
  // 会话被 at 信息列表
  List<ZIMMessageMentionedInfo> mentionedInfoList;
  // 会话 last msg
  MessageModel? lastMessage;
  // 会话排序字段
  int orderKey;
  // 会话是否已不可用（群解散 / 自己被踢 / 会话被封禁），channel 不支持
  bool isConversationDisabled;
  // 自己在该会话中的禁言到期时间，单位毫秒。0 表示未禁言，-1 表示永久禁言
  int selfMutedExpiredTime;
  // 定时消息销毁时长，单位秒；0 表示关闭
  int messageDestructDuration;

  // 会话 last msg 发送者名称
  String? lastMsgSenderName;
  // 会话 last msg 撤回者名称
  String? lastMsgRevokeOperatorName;

  ConversationModel({
    required this.conversationID,
    required this.conversationType,
    this.relatedID = '',
    required this.conversationName,
    required this.conversationAvatarUrl,
    required this.conversationAlias,
    required this.conversationAttributes,
    required this.conversationCategory,
    required this.notificationStatus,
    required this.unreadMessageCount,
    required this.isPinned,
    required this.marks,
    required this.draft,
    required this.mentionedInfoList,
    required this.lastMessage,
    required this.orderKey,
    this.isConversationDisabled = false,
    this.selfMutedExpiredTime = 0,
    this.messageDestructDuration = 0,
  });

  ConversationModel.fromEmpty(
    Tuple2<String, ZIMConversationType> conversationKey,
  ) : conversationID = conversationKey.item1,
      conversationType = conversationKey.item2,
      relatedID = '',
      conversationName = "unknown",
      conversationAvatarUrl = "",
      conversationAlias = "",
      conversationAttributes = {},
      conversationCategory = "",
      notificationStatus = ZIMConversationNotificationStatus.notify,
      unreadMessageCount = 0,
      isPinned = false,
      marks = [],
      draft = "",
      mentionedInfoList = [],
      orderKey = 0,
      isConversationDisabled = false,
      selfMutedExpiredTime = 0,
      messageDestructDuration = 0;

  ConversationModel.fromUserInfo({required ZIMUserInfo userInfo})
    : conversationID = userInfo.userID,
      conversationType = ZIMConversationType.peer,
      relatedID = userInfo.userID,
      conversationName = userInfo.userName,
      conversationAvatarUrl = userInfo.userAvatarUrl,
      conversationAlias = '',
      conversationAttributes = {},
      conversationCategory = '',
      notificationStatus = ZIMConversationNotificationStatus.notify,
      unreadMessageCount = 0,
      isPinned = false,
      marks = [],
      draft = '',
      mentionedInfoList = [],
      orderKey = 0,
      isConversationDisabled = false,
      selfMutedExpiredTime = 0,
      messageDestructDuration = 0;

  /// 由群信息构造一条群会话，用于刚创建 / 刚加入群、本地还没有会话记录时直接进聊天页
  ConversationModel.fromZIMGroupInfo({required ZIMGroupInfo groupInfo})
    : conversationID = groupInfo.groupID,
      conversationType = ZIMConversationType.group,
      relatedID = '',
      conversationName = groupInfo.groupName,
      conversationAvatarUrl = groupInfo.groupAvatarUrl,
      conversationAlias = '',
      conversationAttributes = {},
      conversationCategory = '',
      notificationStatus = ZIMConversationNotificationStatus.notify,
      unreadMessageCount = 0,
      isPinned = false,
      marks = [],
      draft = '',
      mentionedInfoList = [],
      orderKey = 0,
      isConversationDisabled = false,
      selfMutedExpiredTime = 0,
      messageDestructDuration = 0;

  ConversationModel.fromConversation({required ZIMConversation conversation})
    : conversationID = conversation.conversationID,
      conversationType = conversation.type,
      relatedID = conversation.relatedID,
      conversationAvatarUrl = conversation.conversationAvatarUrl,
      conversationName = conversation.conversationName,
      conversationAlias = conversation.conversationAlias,
      conversationAttributes = {},
      conversationCategory = '',
      notificationStatus = conversation.notificationStatus,
      unreadMessageCount = conversation.unreadMessageCount,
      isPinned = conversation.isPinned,
      marks = conversation.marks,
      draft = conversation.draft,
      mentionedInfoList = conversation.mentionedInfoList,
      lastMessage =
          conversation.lastMessage != null
              ? MessageModel(
                type: MessageModel.getMessageType(
                  conversation.lastMessage!.type,
                ),
                zimMessage: conversation.lastMessage!,
              )
              : null,
      orderKey = conversation.orderKey,
      isConversationDisabled = conversation.isConversationDisabled,
      selfMutedExpiredTime = conversation.selfMutedExpiredTime,
      messageDestructDuration = conversation.messageDestructDuration;

  ConversationModel.fromZIMCommunityChannel({
    required ZIMCommunityChannel channel,
  }) : conversationID = channel.conversationID,
       conversationType = ZIMConversationType.communityChannel,
       relatedID = '',
       conversationName =
           channel.baseInfo.channelType == ZIMCommunityChannelType.general &&
                   channel.baseInfo.channelName.isEmpty
               ? '默认频道'
               : channel.baseInfo.channelName,
       conversationAvatarUrl = channel.baseInfo.channelAvatarUrl,
       conversationAlias = '',
       conversationAttributes = channel.channelAttributes,
       conversationCategory = '',
       notificationStatus = channel.notificationStatus,
       unreadMessageCount = channel.unreadMessageCount,
       isPinned = false,
       marks = [],
       draft = channel.draft,
       mentionedInfoList = channel.mentionedInfoList,
       lastMessage =
           channel.lastMessage != null
               ? MessageModel(
                 type: MessageModel.getMessageType(channel.lastMessage!.type),
                 zimMessage: channel.lastMessage!,
               )
               : null,
       orderKey = 1,
       // 频道没有"会话不可用"概念，被移出社群时频道会话会整条消失
       isConversationDisabled = false,
       selfMutedExpiredTime = channel.selfMutedExpiredTime,
       messageDestructDuration = 0;

  ConversationModel copyWith({
    String? conversationID,
    ZIMConversationType? conversationType,
    String? relatedID,
    String? conversationName,
    String? conversationAlias,
    String? conversationAvatarUrl,
    Map<String, String>? conversationAttributes,
    String? conversationCategory,
    int? unreadMessageCount,
    ZIMConversationNotificationStatus? notificationStatus,
    MessageModel? lastMessage,
    bool? isPinned,
    List<int>? marks,
    String? draft,
    List<ZIMMessageMentionedInfo>? mentionedInfoList,
    int? orderKey,
    bool? isConversationDisabled,
    int? selfMutedExpiredTime,
    int? messageDestructDuration,
  }) {
    return ConversationModel(
      conversationID: conversationID ?? this.conversationID,
      conversationType: conversationType ?? this.conversationType,
      relatedID: relatedID ?? this.relatedID,
      conversationName: conversationName ?? this.conversationName,
      conversationAlias: conversationAlias ?? this.conversationAlias,
      conversationAvatarUrl:
          conversationAvatarUrl ?? this.conversationAvatarUrl,
      conversationAttributes:
          conversationAttributes ?? this.conversationAttributes,
      conversationCategory: conversationCategory ?? this.conversationCategory,
      unreadMessageCount: unreadMessageCount ?? this.unreadMessageCount,
      notificationStatus: notificationStatus ?? this.notificationStatus,
      lastMessage: lastMessage ?? this.lastMessage,
      isPinned: isPinned ?? this.isPinned,
      marks: marks ?? this.marks,
      draft: draft ?? this.draft,
      mentionedInfoList: mentionedInfoList ?? this.mentionedInfoList,
      orderKey: orderKey ?? this.orderKey,
      isConversationDisabled:
          isConversationDisabled ?? this.isConversationDisabled,
      selfMutedExpiredTime: selfMutedExpiredTime ?? this.selfMutedExpiredTime,
      messageDestructDuration:
          messageDestructDuration ?? this.messageDestructDuration,
    );
  }

  void updateFrom(ConversationModel other) {
    if (conversationID != other.conversationID ||
        conversationType != other.conversationType) {
      return;
    }

    conversationName = other.conversationName;
    relatedID = other.relatedID;
    conversationAvatarUrl = other.conversationAvatarUrl;
    conversationAlias = other.conversationAlias;
    conversationAttributes = other.conversationAttributes;
    conversationCategory = other.conversationCategory;
    notificationStatus = other.notificationStatus;
    unreadMessageCount = other.unreadMessageCount;
    isPinned = other.isPinned;
    marks = other.marks;
    draft = other.draft;
    mentionedInfoList = other.mentionedInfoList;
    lastMessage = other.lastMessage;
    orderKey = other.orderKey;
    isConversationDisabled = other.isConversationDisabled;
    selfMutedExpiredTime = other.selfMutedExpiredTime;
    messageDestructDuration = other.messageDestructDuration;
  }

  ConversationKey getConversationKey() {
    return ConversationKey(conversationID, conversationType);
  }

  /// 自己当前是否处于禁言中。
  /// selfMutedExpiredTime 是毫秒级到期时间戳而非状态位，
  /// SDK 不会在到期时再给一次回调，所以这里必须每次读的时候跟当前时间比一次。
  bool get isSelfMuted {
    if (selfMutedExpiredTime == -1) return true;
    if (selfMutedExpiredTime <= 0) return false;
    return selfMutedExpiredTime > DateTime.now().millisecondsSinceEpoch;
  }

  /// 禁言到期时刻，永久禁言 / 未禁言时返回 null
  DateTime? get selfMutedExpireDate {
    if (selfMutedExpiredTime <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(selfMutedExpiredTime);
  }
}
