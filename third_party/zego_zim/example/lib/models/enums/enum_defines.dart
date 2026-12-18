enum ListChangeEvent { added, deleted }

enum MessageType {
  unknown,
  text,
  command,
  multiple,
  image,
  file,
  audio,
  video,
  barrage,
  system,
  revoke,
  tips,
  combine,
  custom,
}

enum MessageDirection { send, receive }

enum MessageSentStatus { sending, success, failed }

enum MessageReceiptStatus { unknown, none, processing, done, expired, failed }

enum MessageRevokeType { unknown, twoWay, oneWay }

enum MessageRevokeStatus {
  unknown,
  selfRevoke,
  systemRevoke,
  serviceAPIRevoke,
  groupAdminRevoke,
  groupOwnerRevoke,
  auditRejectRevoke,
}

enum TipsMessageEvent {
  unknown,
  groupCreated,
  groupDismissed,
  groupJoined,
  groupInvited,
  groupLeft,
  groupKickedOut,
  groupInfoChanged,
  groupMemberInfoChanged,
}

enum TypingAction { started, ended }

enum AvatarType { user, group, identicon }

enum CommunityMemberListType { all, muted }
