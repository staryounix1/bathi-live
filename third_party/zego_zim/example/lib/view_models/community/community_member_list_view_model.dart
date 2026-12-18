import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_change_info_model.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/community/self_joined_community_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/community/selected_community_id_provider.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';

// 维护自己加入的社群列表，以及在此监听社群列表增删事件
// ✅ Provider 定义
final communityMemberListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<
      CommunityMemberListViewModel,
      List<UserInfoModel>,
      CommunityChannelKey
    >(CommunityMemberListViewModel.new);

// ✅ ViewModel 实现
class CommunityMemberListViewModel
    extends
        AutoDisposeFamilyAsyncNotifier<
          List<UserInfoModel>,
          CommunityChannelKey
        > {
  late ICommunityService _service;
  late String _communityID;
  late String _channelID;
  int? _nextFlag;
  bool _isLoadDone = false;

  CommunityMemberListType listType = CommunityMemberListType.all;

  @override
  Future<List<UserInfoModel>> build(
    CommunityChannelKey communityChannelKey,
  ) async {
    _service = ref.read(ZIMSDKServiceProvider).getCommunityService();
    _communityID = communityChannelKey.item1;
    _channelID = communityChannelKey.item2;
    ref.onDispose(() {
      print('[VM dispose] CommunityMemberListViewModel dispose.');
      // 取消监听该 VM 需要维护的数据回调
      _service.removeCommunityMemberJoinedListener(_onCommunityMemberJoined);
      _service.removeCommunityMemberLeftListener(_onCommunityMemberLeft);
      _service.removeCommunityMemberInfoUpdatedListener(
        _onCommunityMemberInfoUpdated,
      );
    });
    // 监听该 VM 需要维护的数据回调
    _service.addCommunityMemberJoinedListener(_onCommunityMemberJoined);
    _service.addCommunityMemberLeftListener(_onCommunityMemberLeft);
    _service.addCommunityMemberInfoUpdatedListener(
      _onCommunityMemberInfoUpdated,
    );

    // 初始化时加载社群列表
    return await _queryCommunityMemberList(count: 100, isMutedMember: false);
  }

  bool hasMoreList() {
    return !_isLoadDone;
  }

  Future<bool> loadMoreCommunityMemberList() async {
    final previousList = state.value ?? [];

    state = const AsyncLoading<List<UserInfoModel>>().copyWithPrevious(state);
    final result = await _queryCommunityMemberList(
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

  Future<void> loadFirstPageCommunityMemberList() async {
    listType = CommunityMemberListType.all;
    _resetPagination();
    final list = await _queryCommunityMemberList(
      count: 100,
      isMutedMember: false,
    );
    state = AsyncData(list);
  }

  Future<void> loadFirstPageMutedChannelMemberList() async {
    listType = CommunityMemberListType.muted;
    _resetPagination();
    final list = await _queryCommunityMemberList(
      count: 100,
      isMutedMember: true,
    );
    state = AsyncData(list);
  }

  Future<List<UserInfoModel>> queryCommunityMemberList({
    required int count,
  }) async {
    return await _queryCommunityMemberList(count: count, isMutedMember: false);
  }

  Future<List<UserInfoModel>> queryCommunityMembers({
    required List<String> userIDs,
  }) async {
    return await _service.queryCommunityMembers(
      communityID: _communityID,
      userIDs: userIDs,
    );
  }

  Future<void> updateCommunityMemberRole({
    required String forUserID,
    required int memberRole,
  }) async {
    return await _service.updateCommunityMemberRole(
      memberRole: memberRole,
      forUserID: forUserID,
      communityID: _communityID,
    );
  }

  Future<void> transferCommunityOwner({required String toUserID}) async {
    return await _service.transferCommunityOwner(
      toUserID: toUserID,
      communityID: _communityID,
    );
  }

  Future<void> inviteUsersIntoCommunity({required List<String> userIDs}) async {
    await _service.inviteUsersIntoCommunity(
      userIDs: userIDs,
      communityID: _communityID,
    );
    // The member-state push is the primary refresh path. Reloading after this
    // local operation also covers cases where that push is delayed or omitted.
    await _reloadCurrentList();
  }

  Future<void> kickCommunityMembers({required List<String> userIDs}) async {
    await _service.kickCommunityMembers(
      userIDs: userIDs,
      communityID: _communityID,
    );
    await _reloadCurrentList();
  }

  Future<void> muteCommunityMembers({
    required bool isMute,
    required List<String> userIDs,
    required String communityID,
    int? duration,
    String? channelID,
  }) async {
    return await _service.muteCommunityMembers(
      isMute: isMute,
      userIDs: userIDs,
      communityID: communityID,
      config: ZIMCommunityMemberMuteConfig(
        duration: duration ?? -1,
        channelID: channelID!,
      ),
    );
  }

  Future<List<UserInfoModel>> _queryCommunityMemberList({
    required int count,
    required bool isMutedMember,
  }) async {
    final ret = await _service.queryCommunityMemberList(
      communityID: _communityID,
      count: count,
      nextFlag: _nextFlag,
      channelID: isMutedMember ? _channelID : '',
      isMutedMember: isMutedMember,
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
      await loadFirstPageMutedChannelMemberList();
    } else {
      await loadFirstPageCommunityMemberList();
    }
  }

  void _onCommunityMemberJoined(
    String communityID,
    List<UserInfoModel> modelList,
  ) {
    if (communityID != _communityID ||
        listType != CommunityMemberListType.all) {
      return;
    }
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

  void _onCommunityMemberLeft(
    String communityID,
    List<UserInfoModel> modelList,
  ) {
    if (communityID != _communityID) return;
    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];

    for (final memberInfo in modelList) {
      updatedList.removeWhere((u) => u.userID == memberInfo.userID);
    }
    // 会自动触发所有 ref.watch(myProvider) 的地方更新
    state = AsyncData(updatedList);
  }

  void _onCommunityMemberInfoUpdated(
    String communityID,
    List<UserInfoModel> modelList,
  ) {
    if (communityID != _communityID) return;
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
  }
}
