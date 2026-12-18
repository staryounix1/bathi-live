import 'dart:math';

import 'package:tuple/tuple.dart';
import 'package:zego_zim_example/models/community/community_change_info_model.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/community/self_joined_community_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/app_config.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim/zego_zim.dart';

class CommunityService extends ICommunityService {
  static final CommunityService _instance = CommunityService._internal();
  factory CommunityService() => _instance;

  CommunityService._internal() {
    ZIMEventHandler.onCommunityListChanged = _onCommunityListChanged;
    ZIMEventHandler.onCommunityInfoUpdated = _onCommunityInfoUpdated;
    ZIMEventHandler.onCommunityMemberStateChanged =
        _onCommunityMemberStateChanged;
    ZIMEventHandler.onCommunityMemberInfoUpdated =
        _onCommunityMemberInfoUpdated;
    ZIMEventHandler.onCommunitySelfApplicationListChanged =
        _onCommunitySelfApplicationListChanged;
    ZIMEventHandler.onCommunityApplicationListChanged =
        _onCommunityApplicationListChanged;
  }

  @override
  Future<CommunityFullInfoModel> createCommunity({
    required String communityID,
    String? communityName,
    String? communityAvatarUrl,
    String? communityNotice,
    Map<String, String>? communityAttributes,
    ZIMCommunityJoinMode? joinMode,
  }) async {
    ZIMCommunityInfo communityInfo = ZIMCommunityInfo(
      communityID: communityID,
      communityName: communityName ?? '',
      communityAvatarUrl: communityAvatarUrl ?? '',
    );

    ZIMCommunityCreateConfig config = ZIMCommunityCreateConfig(
      communityNotice: communityNotice ?? '',
      communityAttributes: communityAttributes ?? {},
      joinMode: joinMode ?? ZIMCommunityJoinMode.any,
    );

    var ret = await ZIM.getInstance()!.createCommunity(
      communityInfo: communityInfo,
      config: config,
    );
    return CommunityFullInfoModel.fromCommunityFullInfo(ret.communityInfo);
  }

  @override
  Future<void> dismissCommunity({required String communityID}) async {
    await ZIM.getInstance()!.dismissCommunity(communityID: communityID);
    return;
  }

  @override
  Future<CommunityFullInfoModel> joinCommunity({
    required String communityID,
    bool? isDoNotNotify,
  }) async {
    var ret = await ZIM.getInstance()!.joinCommunity(communityID: communityID);
    return CommunityFullInfoModel.fromCommunityFullInfo(ret.communityInfo);
  }

  @override
  Future<void> leaveCommunity({required String communityID}) async {
    await ZIM.getInstance()!.leaveCommunity(communityID: communityID);
    return;
  }

  @override
  Future<void> inviteUsersIntoCommunity({
    required List<String> userIDs,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.inviteUsersIntoCommunity(
      userIDs: userIDs,
      communityID: communityID,
    );
    if (communityFullInfoChangedListeners.isNotEmpty) {
      await _refreshCommunityFullInfo(communityID);
    }
    return;
  }

  @override
  Future<void> kickCommunityMembers({
    required List<String> userIDs,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.kickCommunityMembers(
      userIDs: userIDs,
      communityID: communityID,
    );
    if (communityFullInfoChangedListeners.isNotEmpty) {
      await _refreshCommunityFullInfo(communityID);
    }
    return;
  }

  @override
  Future<Tuple2<List<UserInfoModel>, int?>> queryCommunityMemberList({
    required String communityID,
    required int count,
    int? nextFlag,
    String? channelID,
    bool? isMutedMember,
  }) async {
    final ret = await ZIM.getInstance()!.queryCommunityMemberList(
      communityID: communityID,
      count: count,
      config: ZIMCommunityMemberListQueryConfig(
        channelID: channelID ?? '',
        isMutedMember: isMutedMember ?? false,
        nextFlag: nextFlag ?? 0,
      ),
    );
    List<UserInfoModel> memberModelList = [];
    for (final member in ret.memberList) {
      memberModelList.add(UserInfoModel.fromZIMCommunityMemberInfo(member));
    }
    return Tuple2(memberModelList, ret.nextFlag == 0 ? null : ret.nextFlag);
  }

  @override
  Future<List<UserInfoModel>> queryCommunityMembers({
    required String communityID,
    required List<String> userIDs,
  }) async {
    final ret = await ZIM.getInstance()!.queryCommunityMembers(
      communityID: communityID,
      userIDs: userIDs,
    );
    List<UserInfoModel> memberModelList = [];
    for (final member in ret.memberList) {
      memberModelList.add(UserInfoModel.fromZIMCommunityMemberInfo(member));
    }
    return memberModelList;
  }

  @override
  Future<void> transferCommunityOwner({
    required String toUserID,
    required String communityID,
  }) async {
    final ret = await ZIM.getInstance()!.transferCommunityOwner(
      toUserID: toUserID,
      communityID: communityID,
    );
    return;
  }

  @override
  Future<void> updateCommunityMemberRole({
    required int memberRole,
    required String forUserID,
    required String communityID,
  }) async {
    final ret = await ZIM.getInstance()!.updateCommunityMemberRole(
      memberRole: memberRole,
      forUserID: forUserID,
      communityID: communityID,
    );
    return;
  }

  @override
  Future<void> muteCommunityMembers({
    required bool isMute,
    required List<String> userIDs,
    required String communityID,
    ZIMCommunityMemberMuteConfig? config,
  }) async {
    final ret = await ZIM.getInstance()!.muteCommunityMembers(
      isMute: isMute,
      userIDs: userIDs,
      communityID: communityID,
      config: config ?? ZIMCommunityMemberMuteConfig(),
    );
    return;
  }

  @override
  Future<CommunityFullInfoModel> enterCommunityAsVisitor({
    required String communityID,
  }) async {
    final ret = await ZIM
        .getInstance()!
        .enterCommunityAsVisitor(communityID: communityID);
    return CommunityFullInfoModel.fromCommunityFullInfo(ret.communityInfo);
  }

  @override
  Future<void> quitCommunityAsVisitor({required String communityID}) async {
    await ZIM.getInstance()!.quitCommunityAsVisitor(communityID: communityID);
  }

  @override
  Future<void> updateCommunityVisitorFetchMessageCount({
    required String communityID,
    required int count,
  }) async {
    await ZIM.getInstance()!.updateCommunityVisitorFetchMessageCount(
          communityID: communityID,
          count: count,
        );
  }

  @override
  Future<void> updateCommunityVisitorFetchMessageDuration({
    required String communityID,
    required int duration,
  }) async {
    await ZIM.getInstance()!.updateCommunityVisitorFetchMessageDuration(
          communityID: communityID,
          duration: duration,
        );
  }

  @override
  Future<CommunityFullInfoModel> queryCommunityFullInfo({
    required String communityID,
  }) async {
    var ret = await ZIM.getInstance()!.queryCommunityInfo(
      communityID: communityID,
    );
    return CommunityFullInfoModel.fromCommunityFullInfo(ret.communityInfo);
  }

  @override
  Future<List<SelfJoinedCommunityModel>> queryJoinedCommunityList({
    required int count,
    int? nextFlag,
  }) async {
    final ret = await ZIM.getInstance()!.queryCommunityList(
      count: count,
      config: ZIMCommunityListQueryConfig(nextFlag: nextFlag ?? 0),
    );
    List<SelfJoinedCommunityModel> modelList = [];
    for (final community in ret.communityList) {
      modelList.add(SelfJoinedCommunityModel.fromCommunity(community));
    }
    return modelList;
  }

  @override
  Future<void> updateCommunityAvatarUrl({
    required String communityAvatarUrl,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.updateCommunityAvatarUrl(
      communityAvatarUrl: communityAvatarUrl,
      communityID: communityID,
    );
    return;
  }

  @override
  Future<void> updateCommunityName({
    required String communityName,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.updateCommunityName(
      communityName: communityName,
      communityID: communityID,
    );
    return;
  }

  @override
  Future<void> updateCommunityNotice({
    required String communityNotice,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.updateCommunityNotice(
      communityNotice: communityNotice,
      communityID: communityID,
    );
    return;
  }

  @override
  Future<void> updateCommunityJoinMode({
    required ZIMCommunityJoinMode joinMode,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.updateCommunityJoinMode(
          joinMode: joinMode,
          communityID: communityID,
        );
    return;
  }

  @override
  Future<void> sendCommunityJoinApplication({
    required String communityID,
    String wording = '',
  }) async {
    await ZIM.getInstance()!.sendCommunityJoinApplication(
          communityID: communityID,
          config: ZIMCommunityJoinApplicationSendConfig(
            wording: wording,
            pushConfig: AppConfig().buildOtherPushConfig(),
          ),
        );
    return;
  }

  @override
  Future<Tuple2<List<ZIMCommunityApplicationInfo>, int?>>
      queryCommunitySelfApplicationList({
        required int count,
        int nextFlag = 0,
      }) async {
    var ret = await ZIM.getInstance()!.queryCommunitySelfApplicationList(
          count: count,
          config: ZIMCommunitySelfApplicationListQueryConfig(
            nextFlag: nextFlag,
          ),
        );
    return Tuple2(
      ret.applicationList,
      ret.nextFlag == 0 ? null : ret.nextFlag,
    );
  }

  @override
  Future<void> cancelCommunityJoinApplication({
    required String communityID,
    required int applyID,
  }) async {
    await ZIM.getInstance()!.cancelCommunityJoinApplication(
          communityID: communityID,
          applyID: applyID,
          config: ZIMCommunityJoinApplicationCancelConfig(),
        );
    return;
  }

  @override
  Future<Tuple2<List<ZIMCommunityApplicationInfo>, int?>>
      queryCommunityApplicationList({
        required String communityID,
        required int count,
        int nextFlag = 0,
      }) async {
    var ret = await ZIM.getInstance()!.queryCommunityApplicationList(
          communityID: communityID,
          count: count,
          config: ZIMCommunityApplicationListQueryConfig(nextFlag: nextFlag),
        );
    return Tuple2(
      ret.applicationList,
      ret.nextFlag == 0 ? null : ret.nextFlag,
    );
  }

  @override
  Future<void> acceptCommunityJoinApplication({
    required String userID,
    required String communityID,
    required int applyID,
  }) async {
    await ZIM.getInstance()!.acceptCommunityJoinApplication(
          userID: userID,
          communityID: communityID,
          applyID: applyID,
          config: ZIMCommunityJoinApplicationAcceptConfig(
            pushConfig: AppConfig().buildOtherPushConfig(),
          ),
        );
    return;
  }

  @override
  Future<void> rejectCommunityJoinApplication({
    required String userID,
    required String communityID,
    required int applyID,
  }) async {
    await ZIM.getInstance()!.rejectCommunityJoinApplication(
          userID: userID,
          communityID: communityID,
          applyID: applyID,
          config: ZIMCommunityJoinApplicationRejectConfig(
            pushConfig: AppConfig().buildOtherPushConfig(),
          ),
        );
    return;
  }

  @override
  Future<void> setCommunityAttributes({
    required Map<String, String> communityAttributes,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.setCommunityAttributes(
      communityAttributes: communityAttributes,
      communityID: communityID,
    );
    return;
  }

  @override
  Future<void> deleteCommunityAttributes({
    required List<String> keys,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.deleteCommunityAttributes(
      keys: keys,
      communityID: communityID,
    );
    return;
  }

  @override
  Future<void> setCommunityNotificationStatus({
    required ZIMCommunityMessageNotificationStatus status,
    required String communityID,
  }) async {
    await ZIM.getInstance()!.setCommunityNotificationStatus(
      status: status,
      communityID: communityID,
    );
    return;
  }

  void _onCommunityListChanged(
    ZIM zim,
    ZIMCommunityListChangedEventResult result,
  ) {
    List<CommunityChangeInfoModel> modelList = [];
    for (final info in result.changeInfoList) {
      modelList.add(CommunityChangeInfoModel.from(info));
    }

    for (final listener in selfJoinedCommunityChangedListeners) {
      listener(modelList);
    }
  }

  void _onCommunityInfoUpdated(
    ZIM zim,
    ZIMCommunityInfoUpdatedEventResult result,
  ) {
    List<CommunityFullInfoModel> modelList = [];
    for (final info in result.updateInfoList) {
      modelList.add(
        CommunityFullInfoModel.fromCommunityFullInfo(info.communityInfo),
      );
    }

    for (final listener in communityFullInfoChangedListeners) {
      listener(modelList);
    }
  }

  void _onCommunitySelfApplicationListChanged(
    ZIM zim,
    ZIMCommunitySelfApplicationListChangedEventResult result,
  ) {
    for (final listener in communitySelfApplicationListChangedListeners) {
      listener(result.changeInfoList);
    }
  }

  void _onCommunityApplicationListChanged(
    ZIM zim,
    ZIMCommunityApplicationListChangedEventResult result,
  ) {
    for (final listener in communityApplicationListChangedListeners) {
      listener(result.communityID, result.changeInfoList);
    }
  }

  void _onCommunityMemberStateChanged(
    ZIM zim,
    ZIMCommunityMemberStateChangedEventResult result,
  ) {
    final joinedMemberList = <UserInfoModel>[];
    final leftMemberList = <UserInfoModel>[];

    for (final changeInfo in result.changeInfoList) {
      final member = UserInfoModel.fromZIMCommunityMemberSimpleInfo(
        changeInfo.memberInfo,
      );
      if (changeInfo.state == ZIMCommunityMemberChangeState.entered) {
        joinedMemberList.add(member);
      } else if (changeInfo.state == ZIMCommunityMemberChangeState.exited) {
        leftMemberList.add(member);
      }
    }

    if (joinedMemberList.isNotEmpty) {
      for (final listener in communityMemberJoinedListeners) {
        listener(result.communityID, joinedMemberList);
      }
    }
    if (leftMemberList.isNotEmpty) {
      for (final listener in communityMemberLeftListeners) {
        listener(result.communityID, leftMemberList);
      }
    }

    // onCommunityInfoUpdated mainly covers community metadata changes. Refresh
    // the full info after member changes so currentMemberCount stays accurate.
    if (communityFullInfoChangedListeners.isNotEmpty) {
      _refreshCommunityFullInfo(result.communityID);
    }
  }

  Future<void> _refreshCommunityFullInfo(String communityID) async {
    try {
      final fullInfo = await queryCommunityFullInfo(communityID: communityID);
      for (final listener in communityFullInfoChangedListeners) {
        listener([fullInfo]);
      }
    } catch (error) {
      print(
        '[CommunityService] Failed to refresh community info after member '
        'state changed: $error',
      );
    }
  }

  void _onCommunityMemberInfoUpdated(
    ZIM zim,
    ZIMCommunityMemberInfoUpdatedEventResult result,
  ) {
    List<UserInfoModel> memberModelList = [];
    for (final updateInfo in result.updateInfoList) {
      memberModelList.add(
        UserInfoModel.fromZIMCommunityMemberInfo(updateInfo.memberInfo),
      );
    }

    for (final listener in communityMemberInfoUpdatedListeners) {
      listener(result.communityID, memberModelList);
    }
  }
}
