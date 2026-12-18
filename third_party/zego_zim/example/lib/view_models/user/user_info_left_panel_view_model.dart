import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/services/modules/user_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

/// =================================================
/// ✅ Provider: 管理用户信息加载与更新
/// =================================================
final userInfoLeftPanelProvider = AsyncNotifierProvider.autoDispose<
  UserInfoLeftPanelViewModel,
  UserInfoModel
>(UserInfoLeftPanelViewModel.new);

class UserInfoLeftPanelViewModel
    extends AutoDisposeAsyncNotifier<UserInfoModel> {
  late final IUserService _userService;

  @override
  Future<UserInfoModel> build() async {
    _userService = ref.read(ZIMSDKServiceProvider).getUserService();
    ref.onDispose(() {
      // 取消监听该 VM 需要维护的数据回调
      _userService.removeSelfUserInfoUpdatedListener(_onSelfUserInfoUpdated);
    });
    _userService.addSelfUserInfoUpdatedListener(_onSelfUserInfoUpdated);
    // 监听该 VM 需要维护的数据回调
    return await _userService.querySelfUserInfo();
  }

  Future<void> updateUserName(String userName) async {
    await _userService.updateUserName(userName: userName);
    _refreshFromServiceSnapshot();
  }

  Future<void> updateUserAvatarUrl(String userAvatarUrl) async {
    await _userService.updateUserAvatarUrl(userAvatarUrl: userAvatarUrl);
    _refreshFromServiceSnapshot();
  }

  Future<void> updateUserExtendedData(String userExtendedData) async {
    await _userService.updateUserExtendedData(
      userExtendedData: userExtendedData,
    );
    _refreshFromServiceSnapshot();
  }

  Future<List<UserInfoModel>> queryUsersInfo({
    required List<String> userIDs,
    required bool isQueryFromServer,
  }) async {
    return await _userService.queryUsersInfo(
      userIDs: userIDs,
      isQueryFromServer: isQueryFromServer,
    );
  }

  Future<UserInfoModel> querySelfUserInfo() async {
    final userInfoModel = await _userService.querySelfUserInfo();
    state = AsyncData(userInfoModel);
    return userInfoModel;
  }

  Future<void> logout() async {
    return await _userService.logout();
  }

  void _onSelfUserInfoUpdated(UserInfoModel selfInfoModel) {
    state = AsyncData(selfInfoModel);
  }

  void _refreshFromServiceSnapshot() {
    final userInfoModel = _userService.getSelfUserInfo();
    if (userInfoModel != null) {
      state = AsyncData(userInfoModel);
    }
  }
}
