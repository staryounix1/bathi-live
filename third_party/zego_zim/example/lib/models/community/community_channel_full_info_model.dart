import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';

typedef CommunityChannelKey = Tuple2<String, String>;

class CommunityChannelFullInfoModel {
  // 社群 ID
  String communityID;
  // 频道 ID
  String channelID;
  // 频道名
  String channelName;
  // 频道头像
  String channelAvatarUrl;
  // 频道类型
  ZIMCommunityChannelType channelType;
  // 社群公告
  String channelNotice;
  // 社群自定义 KV 属性
  Map<String, String> channelAttributes;
  // 频道创建时间
  int createTime;
  // 频道创建者
  String creatorUserID;
  // 当前频道成员人数
  int currentMemberCount;
  // 当前禁言模式
  ZIMCommunityChannelMuteMode muteMode;
  // 当前禁言模式下的禁言过期时间
  int mutedExpiredTime;
  // 自定义禁言模式下的角色列表
  List<int> mutedRoles;

  CommunityChannelFullInfoModel({
    required this.communityID,
    required this.channelID,
    required this.channelName,
    required this.channelAvatarUrl,
    required this.channelType,
    required this.channelNotice,
    required this.channelAttributes,
    required this.createTime,
    required this.creatorUserID,
    required this.currentMemberCount,
    required this.muteMode,
    required this.mutedExpiredTime,
    required this.mutedRoles,
  });

  factory CommunityChannelFullInfoModel.fromCommunityChannelFullInfo(
    ZIMCommunityChannelFullInfo info,
  ) {
    return CommunityChannelFullInfoModel(
      communityID: info.baseInfo.communityID,
      channelID: info.baseInfo.channelID,
      channelName: info.baseInfo.channelName,
      channelAvatarUrl: info.baseInfo.channelAvatarUrl,
      channelType: info.baseInfo.channelType,
      channelNotice: info.channelNotice,
      channelAttributes: info.channelAttributes,
      createTime: info.createTime,
      creatorUserID: info.creatorUserID,
      currentMemberCount: info.currentMemberCount,
      muteMode: info.muteInfo.mode,
      mutedExpiredTime: info.muteInfo.expiredTime,
      mutedRoles: info.muteInfo.roles,
    );
  }
}
