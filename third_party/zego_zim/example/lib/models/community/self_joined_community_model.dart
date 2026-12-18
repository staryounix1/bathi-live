import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';

class SelfJoinedCommunityModel {
  String communityID;
  String communityName;
  String communityAvatarUrl;
  int totalUnreadMessageCount;

  SelfJoinedCommunityModel({
    required this.communityID,
    required this.communityName,
    required this.communityAvatarUrl,
    required this.totalUnreadMessageCount,
  });

  SelfJoinedCommunityModel.fromCommunity(ZIMCommunity community)
      : communityID = community.baseInfo.communityID,
        communityName = community.baseInfo.communityName,
        communityAvatarUrl = community.baseInfo.communityAvatarUrl,
        totalUnreadMessageCount = community.totalUnreadMessageCount;

  SelfJoinedCommunityModel.fromCommunityFullInfo(CommunityFullInfoModel model)
      : communityID = model.communityID,
        communityName = model.communityName,
        communityAvatarUrl = model.communityAvatarUrl,
        // full info 目前没有携带总未读数，因此赋 0
        totalUnreadMessageCount = 0;

  void updateFrom(CommunityFullInfoModel model) {
    communityID = model.communityID;
    communityName = model.communityName;
    communityAvatarUrl = model.communityAvatarUrl;
  }
}
