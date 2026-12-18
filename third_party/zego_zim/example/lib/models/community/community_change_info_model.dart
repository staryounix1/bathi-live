import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/self_joined_community_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';

class CommunityChangeInfoModel {
  ZIMCommunityListChangeAction event;
  SelfJoinedCommunityModel changedCommunity;

  CommunityChangeInfoModel({
    required this.event,
    required this.changedCommunity,
  });

  CommunityChangeInfoModel.from(ZIMCommunityChangeInfo changedInfo)
      : event = changedInfo.action,
        changedCommunity = SelfJoinedCommunityModel.fromCommunity(
          changedInfo.community,
        );
}
