import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

// 维护指定社群的入群申请审核列表（管理员视角）：
// 服务端按申请时间从新到旧分页返回（nextFlag 为 applyID 锚点）；
// 滚动到底部时通过 loadMore 续拉下一页；
// 通过 onCommunityApplicationListChanged 监听增量变更（added/updated/deleted）
// 并按 applyID 幂等合并，同意/拒绝成功后也会本地先行更新。
final communityApplicationListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CommunityApplicationListViewModel, List<ZIMCommunityApplicationInfo>,
        String>(CommunityApplicationListViewModel.new);

class CommunityApplicationListViewModel
    extends AutoDisposeFamilyAsyncNotifier<List<ZIMCommunityApplicationInfo>,
        String> {
  static const int _pageSize = 30;

  late ICommunityService _service;
  late String _communityID;

  /// 下一页查询 flag，null 表示已拉完。
  int? _nextFlag;

  bool _isLoadDone = false;
  bool _isLoadingMore = false;

  @override
  Future<List<ZIMCommunityApplicationInfo>> build(String communityID) async {
    _service = ref.read(ZIMSDKServiceProvider).getCommunityService();
    _communityID = communityID;

    ref.onDispose(() {
      _service.removeCommunityApplicationListChangedListener(
        _onCommunityApplicationListChanged,
      );
    });

    // 先监听，再查询：注册监听之前的变更不会丢给本次查询之后的 merge
    _service.addCommunityApplicationListChangedListener(
      _onCommunityApplicationListChanged,
    );

    final ret = await _service.queryCommunityApplicationList(
      communityID: _communityID,
      count: _pageSize,
    );
    _nextFlag = ret.item2;
    _isLoadDone = ret.item2 == null;
    return ret.item1;
  }

  bool hasMore() => !_isLoadDone;

  /// 滚动到底部时加载下一页，返回是否还有更多数据。
  /// 加载期间不切换 loading 态，避免整页闪烁，由页面底部 footer 展示进度。
  Future<bool> loadMore() async {
    if (_isLoadDone || _isLoadingMore) {
      return !_isLoadDone;
    }
    _isLoadingMore = true;
    try {
      final ret = await _service.queryCommunityApplicationList(
        communityID: _communityID,
        count: _pageSize,
        nextFlag: _nextFlag ?? 0,
      );
      _nextFlag = ret.item2;
      _isLoadDone = ret.item2 == null;

      final current = List<ZIMCommunityApplicationInfo>.from(
        state.value ?? [],
      );
      // 服务端无事件推送，翻页期间可能出现重复，按 applyID 去重后追加
      for (final info in ret.item1) {
        if (!current.any((e) => e.applyID == info.applyID)) {
          current.add(info);
        }
      }
      state = AsyncData(current);
      return !_isLoadDone;
    } finally {
      _isLoadingMore = false;
    }
  }

  /// 回到第一页重新查询。
  Future<void> refresh() async {
    _nextFlag = null;
    _isLoadDone = false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final ret = await _service.queryCommunityApplicationList(
        communityID: _communityID,
        count: _pageSize,
      );
      _nextFlag = ret.item2;
      _isLoadDone = ret.item2 == null;
      return ret.item1;
    });
  }

  /// 审核列表变更事件（新申请/状态变化/记录删除），按 applyID 增量合并。
  /// 仅处理当前社群的变更；与查询结果、本地审批更新幂等合并。
  void _onCommunityApplicationListChanged(
    String communityID,
    List<ZIMCommunityApplicationChangeInfo> changeInfoList,
  ) {
    if (communityID != _communityID) {
      return;
    }
    final current = List<ZIMCommunityApplicationInfo>.from(state.value ?? []);
    for (final change in changeInfoList) {
      final info = change.applicationInfo;
      switch (change.action) {
        case ZIMCommunityApplicationListAction.added:
          if (!current.any((e) => e.applyID == info.applyID)) {
            current.add(info);
          }
          break;
        case ZIMCommunityApplicationListAction.deleted:
          current.removeWhere((e) => e.applyID == info.applyID);
          break;
        case ZIMCommunityApplicationListAction.updated:
          final index = current.indexWhere((e) => e.applyID == info.applyID);
          if (index >= 0) {
            current[index] = info;
          } else {
            current.add(info);
          }
          break;
      }
    }
    // 展示顺序与分页查询一致：按申请时间从新到旧
    current.sort((a, b) => b.createTime.compareTo(a.createTime));
    state = AsyncData(current);
  }

  /// 同意一条待审核申请，成功后本地置为已通过。
  Future<void> accept(ZIMCommunityApplicationInfo info) async {
    await _service.acceptCommunityJoinApplication(
      userID: info.applyUser.userID,
      communityID: info.communityInfo.communityID,
      applyID: info.applyID,
    );
    await _updateLocalState(info.applyID, ZIMCommunityApplicationState.accepted);
  }

  /// 拒绝一条待审核申请，成功后本地置为已拒绝。
  Future<void> reject(ZIMCommunityApplicationInfo info) async {
    await _service.rejectCommunityJoinApplication(
      userID: info.applyUser.userID,
      communityID: info.communityInfo.communityID,
      applyID: info.applyID,
    );
    await _updateLocalState(info.applyID, ZIMCommunityApplicationState.rejected);
  }

  /// 审核成功后本地更新单条状态，操作者标记为当前登录用户；
  /// 精确值以服务端为准，重新查询（refresh）后会被覆盖。
  Future<void> _updateLocalState(
    int applyID,
    ZIMCommunityApplicationState newState,
  ) async {
    String? operatorUserID;
    try {
      final selfInfo = await ref
          .read(ZIMSDKServiceProvider)
          .getUserService()
          .querySelfUserInfo();
      operatorUserID = selfInfo.userID;
    } catch (_) {
      // 拿不到当前用户时不影响状态更新，操作者留待服务端数据
    }

    final current = List<ZIMCommunityApplicationInfo>.from(state.value ?? []);
    final index = current.indexWhere((e) => e.applyID == applyID);
    if (index < 0) {
      return;
    }
    final info = current[index];
    current[index] = ZIMCommunityApplicationInfo(
      applyID: info.applyID,
      type: info.type,
      state: newState,
      communityInfo: ZIMCommunityInfo(communityID: info.communityInfo.communityID, communityName: info.communityInfo.communityName, communityAvatarUrl: info.communityInfo.communityAvatarUrl),
      applyUser: info.applyUser,
      operatedUserID: operatorUserID ?? info.operatedUserID,
      wording: info.wording,
      createTime: info.createTime,
      updateTime: DateTime.now().millisecondsSinceEpoch,
    );
    state = AsyncData(current);
  }
}
