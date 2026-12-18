import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

import 'package:zego_zim_example/services/zim_sdk_service.dart';

import 'package:zego_zim_example/services/modules/group_service_interface.dart';

// 维护每个群组的成员列表，以及在此监听列表增删事件
// ✅ Provider 定义
final groupMemberListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<GroupMemberListViewModel, List<UserInfoModel>, String>(
  GroupMemberListViewModel.new,
);

// ✅ ViewModel 实现
class GroupMemberListViewModel
    extends AutoDisposeFamilyAsyncNotifier<List<UserInfoModel>, String> {
  late IGroupService _service;
  late String _groupID;
  int? _nextFlag;
  bool _isLoadDone = false;

  CommunityMemberListType listType = CommunityMemberListType.all;

  @override
  Future<List<UserInfoModel>> build(String groupID) async {
    _service = ref.read(ZIMSDKServiceProvider).getGroupService();
    _groupID = groupID;

    ref.onDispose(() {
      print('[VM dispose] CommunityMemberListViewModel dispose.');
      // 取消监听该 VM 需要维护的数据回调
    });
    // 监听该 VM 需要维护的数据回调

    // 初始化时加载社群列表
    return await _queryGroupMemberList(count: 100, isMutedMember: false);
  }

  bool hasMoreList() {
    return !_isLoadDone;
  }

  Future<bool> loadMoreGroupMemberList() async {
    final previousList = state.value ?? [];

    state = const AsyncLoading<List<UserInfoModel>>().copyWithPrevious(state);
    final result = await _queryGroupMemberList(
      count: 100,
      isMutedMember: listType == CommunityMemberListType.muted,
    );
    if (result.isEmpty) {
      state = AsyncData(previousList);
      return false;
    }

    final updated = [...previousList, ...result];
    state = AsyncData(updated);

    return !_isLoadDone;
  }

  Future<void> loadFirstPageGroupMemberList() async {
    listType = CommunityMemberListType.all;
    _resetPagination();
    final list = await _queryGroupMemberList(count: 100, isMutedMember: false);
    state = AsyncData(list);
  }

  Future<void> loadFirstPageMutedGroupMemberList() async {
    listType = CommunityMemberListType.muted;
    _resetPagination();
    final list = await _queryGroupMemberList(count: 100, isMutedMember: true);
    state = AsyncData(list);
  }

  Future<List<UserInfoModel>> queryGroupMemberList({required int count}) async {
    return await _queryGroupMemberList(count: count, isMutedMember: false);
  }

  Future<List<UserInfoModel>> queryGroupMembers({
    required List<String> userIDs,
  }) async {
    return await _service.queryGroupMembers(
      groupID: _groupID,
      userIDs: userIDs,
    );
  }

  Future<void> updateGroupMemberRole({
    required String forUserID,
    required int memberRole,
  }) async {
    /*return await _service.updateGroupMemberRole(
      memberRole: memberRole,
      forUserID: forUserID,
      groupID: _groupID,
    );*/
  }

  Future<void> transferGroupOwner({required String toUserID}) async {
    /*return await _service.transferGroupOwner(
      toUserID: toUserID,
      groupID: _groupID,
    );*/
  }

  Future<void> inviteUsersIntoGroup({required List<String> userIDs}) async {
    await _service.inviteUsersIntoGroup(userIDs: userIDs, groupID: _groupID);
    // 成员变更回调是主要刷新路径，本地操作后重查一次覆盖回调延迟/缺失的情况
    await _reloadCurrentList();
  }

  Future<void> kickGroupMembers({required List<String> userIDs}) async {
    await _service.kickGroupMembers(userIDs: userIDs, groupID: _groupID);
    await _reloadCurrentList();
  }

  Future<void> muteGroupMembers({
    required bool isMute,
    required List<String> userIDs,
    required String groupID,
    int? duration,
  }) async {
    /*return await _service.muteGroupMembers(
      isMute: isMute,
      userIDs: userIDs,
      groupID: groupID,
      config: ZIMGroupMemberMuteConfig(
        duration: duration ?? -1,
        channelID: channelID!,
      ),
    );*/
  }

  Future<List<UserInfoModel>> _queryGroupMemberList({
    required int count,
    required bool isMutedMember,
  }) async {
    final ret = await _service.queryGroupMemberList(
      groupID: _groupID,
      count: count,
      nextFlag: _nextFlag,
    );
    if (!_isLoadDone && ret.item2 == null) {
      _isLoadDone = true;
    }
    _nextFlag = ret.item2;
    return ret.item1;
  }

  void _resetPagination() {
    _nextFlag = null;
    _isLoadDone = false;
  }

  Future<void> _reloadCurrentList() async {
    if (listType == CommunityMemberListType.muted) {
      await loadFirstPageMutedGroupMemberList();
    } else {
      await loadFirstPageGroupMemberList();
    }
  }

  /*void _onCommunityMemberJoined(List<UserInfoModel> modelList) {
    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];

    for (final memberInfo in modelList) {
      if (!updatedList.any((u) => u.userID == memberInfo.userID)) {
        updatedList.add(memberInfo);
      }
    }
    // 会自动触发所有 ref.watch(myProvider) 的地方更新
    state = AsyncData(updatedList);
  }

  void _onCommunityMemberLeft(List<UserInfoModel> modelList) {
    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];

    for (final memberInfo in modelList) {
      updatedList.removeWhere((u) => u.userID == memberInfo.userID);
    }
    // 会自动触发所有 ref.watch(myProvider) 的地方更新
    state = AsyncData(updatedList);
  }

  void _onCommunityMemberInfoUpdated(List<UserInfoModel> modelList) {
    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];
    for (final memberInfo in modelList) {
      final index = updatedList.indexWhere(
            (u) => u.userID == memberInfo.userID,
      );
      if (index != -1) {
        updatedList[index] = memberInfo.copyWith();
      }
    }
    // 会自动触发所有 ref.watch(myProvider) 的地方更新
    state = AsyncData(updatedList);
  }*/
}
