import 'package:date_format/date_format.dart';
import 'package:zego_zim/zego_zim.dart';

class UserInfoModel {
  String userID;
  String userName;
  String userAvatarUrl;
  String userExtendedData;

  ZIMConversationType? conversationType;
  int? memberRole;
  String? memberNickname;

  int? muteExpiredTime;

  List<ZIMMessageReactionSimpleInfo>? reactions;

  UserInfoModel({
    required this.userID,
    this.userName = '',
    this.userAvatarUrl = '',
    this.userExtendedData = '',
    this.conversationType,
    this.memberRole,
    this.memberNickname,
    this.muteExpiredTime,
    this.reactions,
  });

  UserInfoModel.fromZIMUserInfo(ZIMUserInfo userInfo)
    : userID = userInfo.userID,
      userName = userInfo.userName,
      userAvatarUrl = userInfo.userAvatarUrl,
      userExtendedData = userInfo.userExtendedData;

  UserInfoModel.fromZIMCommunityMemberInfo(
    ZIMCommunityMemberInfo communityMemberInfo,
  ) : userID = communityMemberInfo.userID,
      userName = communityMemberInfo.userName,
      userAvatarUrl = communityMemberInfo.userAvatarUrl,
      userExtendedData = communityMemberInfo.userExtendedData,
      memberRole = communityMemberInfo.memberRole,
      conversationType = ZIMConversationType.communityChannel,
      muteExpiredTime = communityMemberInfo.muteInfo.muteExpiredTime;

  UserInfoModel.fromZIMCommunityMemberSimpleInfo(
    ZIMCommunityMemberSimpleInfo communityMemberInfo,
  ) : userID = communityMemberInfo.userID,
      userName = communityMemberInfo.userName,
      userAvatarUrl = communityMemberInfo.userAvatarUrl,
      userExtendedData = communityMemberInfo.userExtendedData,
      memberRole = communityMemberInfo.memberRole,
      conversationType = ZIMConversationType.communityChannel;

  UserInfoModel.fromZIMGroupMemberInfo(ZIMGroupMemberInfo groupMemberInfo)
    : userID = groupMemberInfo.userID,
      userName = groupMemberInfo.userName,
      userAvatarUrl = groupMemberInfo.userAvatarUrl,
      userExtendedData = groupMemberInfo.userExtendedData,
      memberRole = groupMemberInfo.memberRole,
      memberNickname = groupMemberInfo.memberNickname,
      conversationType = ZIMConversationType.group,
      muteExpiredTime = groupMemberInfo.muteExpiredTime;

  UserInfoModel.fromZIMMessageReactionUserFullInfo(
    ZIMMessageReactionUserFullInfo userInfo,
  ) : userID = userInfo.userID,
      userName = '',
      userAvatarUrl = '',
      userExtendedData = '',
      reactions = userInfo.reactions;

  UserInfoModel copyWith({
    String? userID,
    String? userName,
    String? userAvatarUrl,
    String? userExtendedData,
    ZIMConversationType? conversationType,
    int? memberRole,
    String? memberNickname,
    int? muteExpiredTime,
    List<ZIMMessageReactionSimpleInfo>? simpleReactions,
  }) {
    return UserInfoModel(
      userID: userID ?? this.userID,
      userName: userName ?? this.userName,
      userAvatarUrl: userAvatarUrl ?? this.userAvatarUrl,
      userExtendedData: userExtendedData ?? this.userExtendedData,
      conversationType: conversationType ?? this.conversationType,
      memberRole: memberRole ?? this.memberRole,
      memberNickname: memberNickname ?? this.memberNickname,
      muteExpiredTime: muteExpiredTime ?? this.muteExpiredTime,
      reactions: simpleReactions ?? this.reactions,
    );
  }

  void updateUserFullInfo(UserInfoModel userInfo) {
    this.userName = userInfo.userName;
    this.userAvatarUrl = userInfo.userAvatarUrl;
    this.userExtendedData = userInfo.userExtendedData;
  }

  void updateSimpleReactions(
    List<ZIMMessageReactionSimpleInfo> simpleReactions,
  ) {
    this.reactions = simpleReactions;
  }
}
