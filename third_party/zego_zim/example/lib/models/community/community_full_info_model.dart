import 'package:zego_zim/zego_zim.dart';

class CommunityFullInfoModel {
  // 社群 ID
  String communityID;
  // 社群名
  String communityName;
  // 社群头像
  String communityAvatarUrl;
  // 社群公告
  String communityNotice;
  // 社群自定义 KV 属性
  Map<String, String> communityAttributes;
  // 社群创建时间
  int createTime;
  // 社群创建者
  String creatorUserID;
  // 社群当前成员人数
  int currentMemberCount;
  // 是否社群全局免打扰
  bool isDoNotDisturb;
  // 社群加入验证模式
  ZIMCommunityJoinMode joinMode;
  // 游客可拉取的消息条数（0 表示未设置）
  int visitorFetchMessageCount;
  // 游客可拉取的消息时间区间，单位秒（0 表示未设置）
  int visitorFetchMessageDuration;

  CommunityFullInfoModel({
    required this.communityID,
    required this.communityName,
    required this.communityAvatarUrl,
    required this.communityNotice,
    required this.communityAttributes,
    required this.createTime,
    required this.creatorUserID,
    required this.currentMemberCount,
    required this.isDoNotDisturb,
    this.joinMode = ZIMCommunityJoinMode.any,
    this.visitorFetchMessageCount = 0,
    this.visitorFetchMessageDuration = 0,
  });

  factory CommunityFullInfoModel.fromCommunityFullInfo(
    ZIMCommunityFullInfo info,
  ) {
    return CommunityFullInfoModel(
      communityID: info.baseInfo.communityID,
      communityName: info.baseInfo.communityName,
      communityAvatarUrl: info.baseInfo.communityAvatarUrl,
      communityNotice: info.communityNotice,
      communityAttributes: info.communityAttributes,
      createTime: info.createTime,
      creatorUserID: info.creatorUserID,
      currentMemberCount: info.currentMemberCount,
      isDoNotDisturb:
          info.notificationStatus ==
          ZIMCommunityMessageNotificationStatus.doNotDisturb,
      joinMode: info.verifyInfo.joinMode,
      visitorFetchMessageCount: info.visitorAccessInfo.fetchMessageCount,
      visitorFetchMessageDuration: info.visitorAccessInfo.fetchMessageDuration,
    );
  }
}
