import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

// 维护当前用户的社群入群申请列表：
// 进入页面时先注册变更监听，再按页查询（服务端按申请时间从新到旧返回）；
// 滚动到底部时通过 loadMore 以 nextFlag 续拉下一页；
// 后续以变更事件（added/deleted/updated）增量合并，保证数据不丢不重。
final communitySelfApplicationListViewModelProvider =
    AsyncNotifierProvider.autoDispose<CommunitySelfApplicationListViewModel,
        List<ZIMCommunityApplicationInfo>>(
  CommunitySelfApplicationListViewModel.new,
);

class CommunitySelfApplicationListViewModel
    extends AutoDisposeAsyncNotifier<List<ZIMCommunityApplicationInfo>> {
  static const int _pageSize = 30;

  late ICommunityService _service;

  /// 下一页查询 flag，null 表示已拉完。
  int? _nextFlag;

  bool _isLoadDone = false;
  bool _isLoadingMore = false;

  @override
  Future<List<ZIMCommunityApplicationInfo>> build() async {
    _service = ref.read(ZIMSDKServiceProvider).getCommunityService();

    ref.onDispose(() {
      _service.removeCommunitySelfApplicationListChangedListener(
        _onSelfApplicationListChanged,
      );
    });

    // 先监听，再查询：注册监听之前的变更不会丢给本次查询之后的 merge
    _service.addCommunitySelfApplicationListChangedListener(
      _onSelfApplicationListChanged,
    );

    final ret = await _service.queryCommunitySelfApplicationList(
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
      final ret = await _service.queryCommunitySelfApplicationList(
        count: _pageSize,
        nextFlag: _nextFlag ?? 0,
      );
      _nextFlag = ret.item2;
      _isLoadDone = ret.item2 == null;

      final current = List<ZIMCommunityApplicationInfo>.from(
        state.value ?? [],
      );
      // 与变更事件合并时可能出现重复，按唯一键去重后追加
      for (final info in ret.item1) {
        if (!current.any((e) => _applicationKey(e) == _applicationKey(info))) {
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
      final ret = await _service.queryCommunitySelfApplicationList(
        count: _pageSize,
      );
      _nextFlag = ret.item2;
      _isLoadDone = ret.item2 == null;
      return ret.item1;
    });
  }

  /// 撤销一条待审核的入群申请。
  /// 服务端保留记录并置为已取消状态，本地同步置为 cancelled；
  /// 随后到达的 updated/deleted 变更事件由对应分支幂等覆盖。
  Future<void> cancel(ZIMCommunityApplicationInfo info) async {
    await _service.cancelCommunityJoinApplication(
      communityID: info.communityInfo.communityID,
      applyID: info.applyID,
    );
    final current = List<ZIMCommunityApplicationInfo>.from(state.value ?? []);
    final index = current.indexWhere(
      (e) => _applicationKey(e) == _applicationKey(info),
    );
    if (index >= 0) {
      final old = current[index];
      current[index] = ZIMCommunityApplicationInfo(
        applyID: old.applyID,
        type: old.type,
        state: ZIMCommunityApplicationState.cancelled,
        communityInfo: old.communityInfo,
        applyUser: old.applyUser,
        operatedUserID: old.operatedUserID,
        wording: old.wording,
        createTime: old.createTime,
        updateTime: DateTime.now().millisecondsSinceEpoch,
      );
      state = AsyncData(current);
    }
  }

  void _onSelfApplicationListChanged(
    List<ZIMCommunityApplicationChangeInfo> changeInfoList,
  ) {
    final current = List<ZIMCommunityApplicationInfo>.from(
      state.value ?? [],
    );
    for (final change in changeInfoList) {
      final key = _applicationKey(change.applicationInfo);
      switch (change.action) {
        case ZIMCommunityApplicationListAction.added:
          if (!current.any((e) => _applicationKey(e) == key)) {
            current.add(change.applicationInfo);
          }
          break;
        case ZIMCommunityApplicationListAction.deleted:
          current.removeWhere((e) => _applicationKey(e) == key);
          break;
        case ZIMCommunityApplicationListAction.updated:
          final index = current.indexWhere((e) => _applicationKey(e) == key);
          if (index >= 0) {
            current[index] = change.applicationInfo;
          } else {
            current.add(change.applicationInfo);
          }
          break;
      }
    }
    // 展示顺序与分页查询一致：按申请时间从新到旧
    current.sort((a, b) => b.createTime.compareTo(a.createTime));
    state = AsyncData(current);
  }

  String _applicationKey(ZIMCommunityApplicationInfo info) =>
      '${info.communityInfo.communityID}-${info.type.value}';
}
