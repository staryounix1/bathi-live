import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/community/self_joined_community_model.dart';
import 'package:zego_zim_example/providers/community/selected_community_id_provider.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

/// 以游客身份进入的社群列表。
///
/// ⚠️ 为什么要单独维护这么一份，而不是复用 CommunitySwitcherViewModel：
/// 游客进入社群时 SDK **不会**抛 onCommunityListChanged，
/// queryJoinedCommunityList 也查不到这些社群 —— 那两个都只认正式成员。
/// 所以左侧栏要展示游客社群，只能由 demo 自己在内存里记一份。
///
/// 「内存里」也正是产品语义：不落盘，App 重启后这块就没了。
/// 用户若想保留身份，得下次再进一次；若想干净退出，用长按菜单里的
/// 「以游客方式退出社群」调一次 quitCommunityAsVisitor。
///
/// 列表里存的只是定位信息（communityID + 名称 + 头像）。
/// 详情、频道列表、消息列表都不在这里缓存 —— UI 拿 communityID 去走
/// CommunityFullInfoViewModel 那套既有链路（内部是 queryCommunityFullInfo），
/// 和正式成员完全一致，不必为游客再写一套访问逻辑。
final visitorCommunityListProvider = StateNotifierProvider<
  VisitorCommunityListViewModel,
  List<SelfJoinedCommunityModel>
>(VisitorCommunityListViewModel.new);

class VisitorCommunityListViewModel
    extends StateNotifier<List<SelfJoinedCommunityModel>> {
  final Ref _ref;

  VisitorCommunityListViewModel(this._ref) : super([]);

  ICommunityService get _service =>
      _ref.read(ZIMSDKServiceProvider).getCommunityService();

  /// 该社群是否是以游客身份进来的。
  ///
  /// UI 靠它决定要不要收起「社群管理」这类成员专属入口 ——
  /// 游客能看公共信息、频道列表和消息，但不能操作设置。
  bool isVisitorCommunity(String communityID) {
    return state.any((c) => c.communityID == communityID);
  }

  /// 以游客身份进入社群，成功后记进内存列表并选中它
  Future<void> enterAsVisitor(String communityID) async {
    final fullInfo = await _service.enterCommunityAsVisitor(
      communityID: communityID,
    );
    _upsert(fullInfo);
    _ref.read(selectedCommunityIDProvider.notifier).state = communityID;
  }

  /// 以游客身份退出社群，成功后从内存列表里摘掉
  Future<void> quitAsVisitor(String communityID) async {
    await _service.quitCommunityAsVisitor(communityID: communityID);
    state = state.where((c) => c.communityID != communityID).toList();

    // 退出的正好是当前选中的那个，就清掉选中态，避免右侧还停在已退出的社群上
    final selectedIDNotifier = _ref.read(selectedCommunityIDProvider.notifier);
    if (selectedIDNotifier.state == communityID) {
      selectedIDNotifier.state = '';
    }
  }

  /// 社群资料变更后同步一下展示用的名称 / 头像
  void updateFromFullInfo(CommunityFullInfoModel fullInfo) {
    if (!isVisitorCommunity(fullInfo.communityID)) return;
    _upsert(fullInfo);
  }

  void _upsert(CommunityFullInfoModel fullInfo) {
    final updated = [...state];
    final index = updated.indexWhere(
      (c) => c.communityID == fullInfo.communityID,
    );
    final model = SelfJoinedCommunityModel.fromCommunityFullInfo(fullInfo);
    if (index == -1) {
      updated.add(model);
    } else {
      updated[index] = model;
    }
    state = updated;
  }
}
