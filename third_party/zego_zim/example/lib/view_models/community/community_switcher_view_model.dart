import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_change_info_model.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/community/self_joined_community_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/providers/community/selected_community_id_provider.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

// 维护自己加入的社群列表，以及在此监听社群列表增删事件
// ✅ Provider 定义
final communitySwitcherViewModelProvider = AsyncNotifierProvider.autoDispose<
    CommunitySwitcherViewModel,
    List<SelfJoinedCommunityModel>>(CommunitySwitcherViewModel.new);

// ✅ ViewModel 实现
class CommunitySwitcherViewModel
    extends AutoDisposeAsyncNotifier<List<SelfJoinedCommunityModel>> {
  late ICommunityService _service;
  String? _lastOperatedCommunityID;

  @override
  Future<List<SelfJoinedCommunityModel>> build() async {
    _service = ref.read(ZIMSDKServiceProvider).getCommunityService();
    ref.onDispose(() {
      print('[VM dispose] CommunitySwitcherViewModel dispose.');
      // 取消监听该 VM 需要维护的数据回调
      _service.removeSelfCommunityChangedListener(
        _onSelfJoinedCommunityChanged,
      );
      _service.removeCommunityFullInfoChangedListener(
        _onCommunityFullInfoChanged,
      );
    });
    // 监听该 VM 需要维护的数据回调
    _service.addSelfCommunityChangedListener(_onSelfJoinedCommunityChanged);
    _service.addCommunityFullInfoChangedListener(_onCommunityFullInfoChanged);

    // 初始化时加载社群列表
    final list = await _service.queryJoinedCommunityList(
      count: 100,
      nextFlag: 0,
    );
    return list;
  }

  // 手动刷新
  Future<void> refreshCommunityList() async {
    state = const AsyncLoading(); // 设置为加载中
    state = await AsyncValue.guard(() async {
      final communities = await _service.queryJoinedCommunityList(
        count: 100,
        nextFlag: 0,
      );
      return communities;
    });
  }

  // 选中一个社群，选中后 show full info 也会同步将页面更新成这个被选中的社群并加载详情
  void selectedCommunity(String communityID, bool isUserOperated) async {
    /*if (isUserOperated) {
      // 切换社群时调用一下，使得 SDK 将其识别为当前活跃社群，无需取内容
      _service.queryCommunityFullInfo(communityID: communityID);
    }*/
    final selectedIDVM = ref.read(selectedCommunityIDProvider.notifier);
    selectedIDVM.state = communityID;
    _lastOperatedCommunityID = communityID;
  }

  // 创建新社群
  void createCommunity(
    String communityID, {
    String? communityName,
    String? communityAvatarUrl,
    String? communityNotice,
    ZIMCommunityJoinMode? joinMode,
  }) async {
    await _service.createCommunity(
      communityID: communityID,
      communityName: communityName,
      communityAvatarUrl: communityAvatarUrl,
      communityNotice: communityNotice,
      joinMode: joinMode,
    );
    // 便于在社群在列表被新增后直接选中
    _lastOperatedCommunityID = communityID;
  }

  // 加入社群
  void joinCommunity(String communityID) async {
    await _service.joinCommunity(communityID: communityID);
    _lastOperatedCommunityID = communityID;
  }

  // 发送入群申请（社群加入模式为审核加入时使用）
  Future<void> sendCommunityJoinApplication(
    String communityID, {
    String wording = '',
  }) async {
    await _service.sendCommunityJoinApplication(
      communityID: communityID,
      wording: wording,
    );
  }

  // 离开社群
  void leaveCommunity(String communityID) async {
    await _service.leaveCommunity(communityID: communityID);
  }

  // 解散社群
  void dismissCommunity(String communityID) async {
    await _service.dismissCommunity(communityID: communityID);
  }

  void _onSelfJoinedCommunityChanged(List<CommunityChangeInfoModel> infoList) {
    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];

    for (final info in infoList) {
      final community = info.changedCommunity;
      if (info.event == ZIMCommunityListChangeAction.added) {
        // 添加新社群
        if (!updatedList.any((c) => c.communityID == community.communityID)) {
          updatedList.add(community);
        }
      } else if (info.event == ZIMCommunityListChangeAction.deleted) {
        // 移除指定社群
        updatedList.removeWhere((c) => c.communityID == community.communityID);
      } else if (info.event == ZIMCommunityListChangeAction.updated) {
        // 社群总未读数更新
        final index = updatedList.indexWhere(
          (c) => c.communityID == community.communityID,
        );
        if (index != -1) {
          final currentCommunity = updatedList[index];
          currentCommunity.totalUnreadMessageCount =
              community.totalUnreadMessageCount;
          updatedList[index] = currentCommunity;
        }
      }
    }
    // 会自动触发所有 ref.watch(myProvider) 的地方更新
    state = AsyncData(updatedList);

    if (_lastOperatedCommunityID != null &&
        infoList.any(
          (c) =>
              c.changedCommunity.communityID == _lastOperatedCommunityID &&
              c.event == ZIMCommunityListChangeAction.added,
        )) {
      // 默认选中所操作过 add 的最后一个会话
      selectedCommunity(_lastOperatedCommunityID!, false);
    } else if (_lastOperatedCommunityID != null &&
        infoList.any(
          (c) =>
              c.changedCommunity.communityID == _lastOperatedCommunityID &&
              c.event == ZIMCommunityListChangeAction.deleted,
        )) {
      // 取消选中所操作过 del 的最后一个会话
      selectedCommunity('', false);
    }
  }

  void _onCommunityFullInfoChanged(List<CommunityFullInfoModel> infoList) {
    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];
    for (final fullInfo in infoList) {
      // 更新已有社群（例如 name 变更）
      final index = updatedList.indexWhere(
        (c) => c.communityID == fullInfo.communityID,
      );
      if (index != -1) {
        final community = updatedList[index];
        community.updateFrom(fullInfo);
        updatedList[index] = community;
      }
    }
    // 会自动触发所有 ref.watch(myProvider) 的地方更新
    state = AsyncData(updatedList);
  }
}
