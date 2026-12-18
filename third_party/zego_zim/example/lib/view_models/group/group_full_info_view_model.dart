import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/group/group_full_info_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/services/modules/group_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';

// 维护单个群的详情，对标 ChannelFullInfoViewModel
// ✅ Provider 定义
final groupFullInfoViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<GroupFullInfoViewModel, GroupFullInfoModel, String>(
  GroupFullInfoViewModel.new,
);

// ✅ ViewModel 实现
class GroupFullInfoViewModel
    extends AutoDisposeFamilyAsyncNotifier<GroupFullInfoModel, String> {
  late IGroupService _service;
  late String _groupID;

  @override
  Future<GroupFullInfoModel> build(String groupID) async {
    _groupID = groupID;
    _service = ref.read(ZIMSDKServiceProvider).getGroupService();

    ref.onDispose(() {
      print('[VM dispose] GroupFullInfoViewModel dispose.');
      _service.removeGroupInfoChangedListener(_onGroupInfoChanged);
    });
    _service.addGroupInfoChangedListener(_onGroupInfoChanged);

    return _queryGroupFullInfo();
  }

  Future<void> updateGroupName(String groupName) async {
    return await _service.updateGroupName(
      groupName: groupName,
      groupID: _groupID,
    );
  }

  Future<void> updateGroupAvatarUrl(String groupAvatarUrl) async {
    return await _service.updateGroupAvatarUrl(
      groupAvatarUrl: groupAvatarUrl,
      groupID: _groupID,
    );
  }

  Future<void> updateGroupNotice(String groupNotice) async {
    return await _service.updateGroupNotice(
      groupNotice: groupNotice,
      groupID: _groupID,
    );
  }

  Future<void> setGroupAttributes(Map<String, String> groupAttributes) async {
    return await _service.setGroupAttributes(
      groupAttributes: groupAttributes,
      groupID: _groupID,
    );
  }

  Future<void> deleteGroupAttributes(List<String> keys) async {
    return await _service.deleteGroupAttributes(keys: keys, groupID: _groupID);
  }

  Future<void> setConversationNotificationStatus(
    ZIMConversationNotificationStatus status,
  ) async {
    return await _service.setGroupNotificationStatus(
      status: status,
      groupID: _groupID,
    );
  }

  Future<void> muteGroup(bool isMute, ZIMGroupMuteConfig config) async {
    return await _service.muteGroup(
      isMute: isMute,
      groupID: _groupID,
      config: config,
    );
  }

  Future<void> dismissGroup() async {
    return await _service.dismissGroup(groupID: _groupID);
  }

  Future<void> leaveGroup() async {
    return await _service.leaveGroup(groupID: _groupID);
  }

  /// 群成员列表，用于设置页里的「群组成员」入口
  Future<List<UserInfoModel>> queryGroupMemberList({int count = 100}) async {
    final ret = await _service.queryGroupMemberList(
      groupID: _groupID,
      count: count,
    );
    return ret.item1;
  }

  Future<GroupFullInfoModel> _queryGroupFullInfo() async {
    final info = await _service.queryGroupFullInfo(groupID: _groupID);
    return info.copyWith(selfMemberRole: await _querySelfMemberRole());
  }

  /// 查询自己在该群的角色，用于区分「解散群组」还是「离开群组」
  Future<int> _querySelfMemberRole() async {
    final selfUserID = UserModel.shared().userInfo?.userID;
    if (selfUserID == null || selfUserID.isEmpty) {
      return GroupMemberRole.member;
    }
    try {
      final members = await _service.queryGroupMembers(
        groupID: _groupID,
        userIDs: [selfUserID],
      );
      return members.isNotEmpty
          ? (members.first.memberRole ?? GroupMemberRole.member)
          : GroupMemberRole.member;
    } catch (error) {
      // 查不到角色时按普通成员处理，页面只会少展示「解散群组」
      print('[DEMO] 查询自己的群成员角色失败: $error');
      return GroupMemberRole.member;
    }
  }

  void _onGroupInfoChanged(String groupID) async {
    if (groupID != _groupID) {
      return;
    }
    // SDK 的群变更回调只带变更的那一部分，这里直接重查一次完整详情
    print('[DEMO] 收到群详情变更，重新查询群详情. 群 ID: $groupID');
    state = await AsyncValue.guard(_queryGroupFullInfo);
  }
}
