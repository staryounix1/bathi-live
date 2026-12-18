import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

// 维护自己加入的社群列表，以及在此监听社群列表增删事件
// ✅ Provider 定义
final communityFullInfoViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CommunityFullInfoViewModel, CommunityFullInfoModel, String>(
      CommunityFullInfoViewModel.new,
    );

// ✅ ViewModel 实现
class CommunityFullInfoViewModel
    extends AutoDisposeFamilyAsyncNotifier<CommunityFullInfoModel, String> {
  late String _communityID;
  late ICommunityService _service;

  @override
  Future<CommunityFullInfoModel> build(String communityID) async {
    _communityID = communityID;
    _service = ref.read(ZIMSDKServiceProvider).getCommunityService();

    ref.onDispose(() {
      print('[VM dispose] CommunityFullInfoViewModel dispose.');
      _service.removeCommunityFullInfoChangedListener(
        _onCommunityFullInfoChanged,
      );
    });
    // 初始化时加载社群详情
    _service.addCommunityFullInfoChangedListener(_onCommunityFullInfoChanged);
    final fullInfo = await _service.queryCommunityFullInfo(
      communityID: communityID,
    );
    return fullInfo;
  }

  Future<void> updateCommunityName(String communityName) async {
    return await _service.updateCommunityName(
      communityName: communityName,
      communityID: _communityID,
    );
  }

  Future<void> updateCommunityAvatarUrl(String communityAvatarUrl) async {
    return await _service.updateCommunityAvatarUrl(
      communityAvatarUrl: communityAvatarUrl,
      communityID: _communityID,
    );
  }

  Future<void> updateCommunityNotice(String communityNotice) async {
    return await _service.updateCommunityNotice(
      communityNotice: communityNotice,
      communityID: _communityID,
    );
  }

  /// 设置游客可拉取的消息条数（群主 / 管理员权限，由 SDK 校验）
  Future<void> updateVisitorFetchMessageCount(int count) async {
    return await _service.updateCommunityVisitorFetchMessageCount(
      communityID: _communityID,
      count: count,
    );
  }

  /// 设置游客可拉取的消息时间区间，单位秒（群主 / 管理员权限，由 SDK 校验）
  Future<void> updateVisitorFetchMessageDuration(int duration) async {
    return await _service.updateCommunityVisitorFetchMessageDuration(
      communityID: _communityID,
      duration: duration,
    );
  }

  Future<void> updateCommunityJoinMode(ZIMCommunityJoinMode joinMode) async {
    return await _service.updateCommunityJoinMode(
      joinMode: joinMode,
      communityID: _communityID,
    );
  }

  Future<void> setCommunityAttributes(
    Map<String, String> communityAttributes,
  ) async {
    return await _service.setCommunityAttributes(
      communityAttributes: communityAttributes,
      communityID: _communityID,
    );
  }

  Future<void> deleteCommunityAttributes(List<String> keys) async {
    return await _service.deleteCommunityAttributes(
      keys: keys,
      communityID: _communityID,
    );
  }

  Future<void> setCommunityNotificationStatus(
    ZIMCommunityMessageNotificationStatus status,
  ) async {
    return await _service.setCommunityNotificationStatus(
      status: status,
      communityID: _communityID,
    );
  }

  Future<CommunityFullInfoModel> queryCommunityFullInfo() async {
    return await _service.queryCommunityFullInfo(communityID: _communityID);
  }

  void _onCommunityFullInfoChanged(List<CommunityFullInfoModel> infoList) {
    for (final fullInfo in infoList) {
      if (fullInfo.communityID == _communityID) {
        state = AsyncData(fullInfo);
        break;
      }
    }
  }
}
