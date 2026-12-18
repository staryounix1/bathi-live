import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/group/group_full_info_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/services/modules/group_service_interface.dart';

class GroupService extends IGroupService {
  static final GroupService _instance = GroupService._internal();

  factory GroupService() => _instance;

  GroupService._internal() {
    // 这几个回调各自只携带变更的那一部分，统一转成「该群详情有变化」抛给业务侧
    ZIMEventHandler.onGroupNameUpdated = (zim, groupName, operatedInfo, groupID) {
      _notifyGroupInfoChanged(groupID);
    };
    ZIMEventHandler.onGroupAvatarUrlUpdated = (
      zim,
      groupAvatarUrl,
      operatedInfo,
      groupID,
    ) {
      _notifyGroupInfoChanged(groupID);
    };
    ZIMEventHandler.onGroupNoticeUpdated = (
      zim,
      groupNotice,
      operatedInfo,
      groupID,
    ) {
      _notifyGroupInfoChanged(groupID);
    };
    ZIMEventHandler.onGroupAttributesUpdated = (
      zim,
      infoList,
      operatedInfo,
      groupID,
    ) {
      _notifyGroupInfoChanged(groupID);
    };
    ZIMEventHandler.onGroupMutedInfoUpdated = (
      zim,
      mutedInfo,
      operatedInfo,
      groupID,
    ) {
      print(
        '[DEMO] 群禁言信息变更. mode: ${mutedInfo.mode}, expired time: ${mutedInfo.expiredTime}, roles: ${mutedInfo.roles}',
      );
      _notifyGroupInfoChanged(groupID);
    };
  }

  @override
  Future<Tuple2<List<UserInfoModel>, int?>> queryGroupMemberList({
    required String groupID,
    required int count,
    int? nextFlag,
  }) async {
    final ret = await ZIM.getInstance()!.queryGroupMemberList(
          groupID,
          ZIMGroupMemberQueryConfig(count: count),
        );

    List<UserInfoModel> memberModelList = [];
    for (final member in ret.userList) {
      memberModelList.add(UserInfoModel.fromZIMGroupMemberInfo(member));
    }
    return Tuple2(memberModelList, ret.nextFlag == 0 ? null : ret.nextFlag);
  }

  @override
  Future<Tuple2<List<ZIMGroupApplicationInfo>, int?>>
  querySelfGroupApplicationList({required int count, int? nextFlag}) async {
    final ret = await ZIM.getInstance()!.querySelfGroupApplicationList(
        ZIMGroupApplicationListQueryConfig(
            count: count, nextFlag: nextFlag ?? 0));
    return Tuple2(ret.applicationList, ret.nextFlag == 0 ? null : ret.nextFlag);
  }

  @override
  Future<Tuple2<List<ZIMGroupApplicationInfo>, int?>>
  queryGroupApplicationListByGroupID({
    required String groupID,
    required int count,
    int? nextFlag,
  }) async {
    final ret = await ZIM.getInstance()!.queryGroupApplicationListByGroupID(
        groupID,
        ZIMGroupApplicationListQueryConfig(
            count: count, nextFlag: nextFlag ?? 0));
    return Tuple2(ret.applicationList, ret.nextFlag == 0 ? null : ret.nextFlag);
  }

  @override
  Future<List<UserInfoModel>> queryGroupMembers({
    required String groupID,
    required List<String> userIDs,
  }) async {
    List<UserInfoModel> memberModelList = [];
    for (final userID in userIDs) {
      final ret = await ZIM.getInstance()!.queryGroupMemberInfo(
            userID,
            groupID,
          );
      memberModelList.add(UserInfoModel.fromZIMGroupMemberInfo(ret.userInfo));
    }

    return memberModelList;
  }

  @override
  Future<void> inviteUsersIntoGroup({
    required List<String> userIDs,
    required String groupID,
  }) async {
    await ZIM.getInstance()!.inviteUsersIntoGroup(userIDs, groupID);
    return;
  }

  @override
  Future<void> kickGroupMembers({
    required List<String> userIDs,
    required String groupID,
  }) async {
    await ZIM.getInstance()!.kickGroupMembers(userIDs, groupID);
    return;
  }

  @override
  Future<GroupFullInfoModel> queryGroupFullInfo({
    required String groupID,
  }) async {
    final ret = await ZIM.getInstance()!.queryGroupInfo(groupID);
    return GroupFullInfoModel.fromZIMGroupFullInfo(ret.groupInfo);
  }

  @override
  Future<void> updateGroupName({
    required String groupName,
    required String groupID,
  }) async {
    await ZIM.getInstance()!.updateGroupName(groupName, groupID);
    return;
  }

  @override
  Future<void> updateGroupAvatarUrl({
    required String groupAvatarUrl,
    required String groupID,
  }) async {
    await ZIM.getInstance()!.updateGroupAvatarUrl(groupAvatarUrl, groupID);
    return;
  }

  @override
  Future<void> updateGroupNotice({
    required String groupNotice,
    required String groupID,
  }) async {
    await ZIM.getInstance()!.updateGroupNotice(groupNotice, groupID);
    return;
  }

  @override
  Future<void> setGroupAttributes({
    required Map<String, String> groupAttributes,
    required String groupID,
  }) async {
    await ZIM.getInstance()!.setGroupAttributes(groupAttributes, groupID);
    return;
  }

  @override
  Future<void> deleteGroupAttributes({
    required List<String> keys,
    required String groupID,
  }) async {
    await ZIM.getInstance()!.deleteGroupAttributes(keys, groupID);
    return;
  }

  @override
  Future<void> setGroupNotificationStatus({
    required ZIMConversationNotificationStatus status,
    required String groupID,
  }) async {
    // 群的免打扰走会话级设置，和频道会话保持一致
    await ZIM.getInstance()!.setConversationNotificationStatus(
          status,
          groupID,
          ZIMConversationType.group,
        );
    return;
  }

  @override
  Future<void> muteGroup({
    required bool isMute,
    required String groupID,
    ZIMGroupMuteConfig? config,
  }) async {
    await ZIM.getInstance()!.muteGroup(
          isMute,
          groupID,
          config ?? ZIMGroupMuteConfig(),
        );
    return;
  }

  @override
  Future<void> dismissGroup({required String groupID}) async {
    await ZIM.getInstance()!.dismissGroup(groupID);
    return;
  }

  @override
  Future<void> leaveGroup({required String groupID}) async {
    await ZIM.getInstance()!.leaveGroup(groupID);
    return;
  }

  void _notifyGroupInfoChanged(String groupID) {
    for (final listener in groupInfoChangedListeners) {
      listener(groupID);
    }
  }
}
