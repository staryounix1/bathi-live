import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/services/modules/user_service_interface.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';

class UserService extends IUserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;

  String? lastLoginUserID;
  UserInfoModel? _selfUserInfo;

  UserService._internal() {
    ZIMEventHandler.onUserInfoUpdated = _onUserInfoUpdated;
    ZIMEventHandler.onUserRuleUpdated = _onUserRuleUpdated;
  }

  @override
  Future<void> login({required userID, String? userName}) async {
    await ZIM.getInstance()!.login(
      userID,
      ZIMLoginConfig(userName: userName ?? ''),
    );
    lastLoginUserID = userID;
  }

  @override
  Future<void> logout() async {
    ZIM.getInstance()!.logout();
    lastLoginUserID = null;
    _selfUserInfo = null;
    UserModel.release();
  }

  @override
  Future<List<UserInfoModel>> queryUsersInfo({
    required List<String> userIDs,
    required bool isQueryFromServer,
  }) async {
    final ret = await ZIM.getInstance()!.queryUsersInfo(
      userIDs,
      ZIMUserInfoQueryConfig(isQueryFromServer: isQueryFromServer),
    );
    List<UserInfoModel> userModelList = [];
    for (final userInfo in ret.userList) {
      userModelList.add(UserInfoModel.fromZIMUserInfo(userInfo.baseInfo));
    }
    return userModelList;
  }

  @override
  Future<UserInfoModel> querySelfUserInfo() async {
    final ret = await ZIM.getInstance()!.querySelfUserInfo();
    final userInfoModel = UserInfoModel.fromZIMUserInfo(
      ret.selfUserInfo.userFullInfo.baseInfo,
    );
    _setSelfUserInfo(userInfoModel);
    return userInfoModel.copyWith();
  }

  @override
  UserInfoModel? getSelfUserInfo() {
    return _selfUserInfo?.copyWith();
  }

  @override
  Future<void> updateUserName({required String userName}) async {
    await ZIM.getInstance()!.updateUserName(userName);
    _patchSelfUserInfo(userName: userName);
  }

  @override
  Future<void> updateUserAvatarUrl({required String userAvatarUrl}) async {
    await ZIM.getInstance()!.updateUserAvatarUrl(userAvatarUrl);
    _patchSelfUserInfo(userAvatarUrl: userAvatarUrl);
  }

  @override
  Future<void> updateUserExtendedData({
    required String userExtendedData,
  }) async {
    await ZIM.getInstance()!.updateUserExtendedData(userExtendedData);
    _patchSelfUserInfo(userExtendedData: userExtendedData);
  }

  @override
  Future<ZIMUserOfflinePushRule> updateUserOfflinePushRule({
    required ZIMUserOfflinePushRule rule,
  }) async {
    final ret = await ZIM.getInstance()!.updateUserOfflinePushRule(rule);
    return ret.offlinePushRule;
  }

  @override
  Future<ZIMUserOfflinePushRule> queryOfflinePushRule() async {
    final ret = await ZIM.getInstance()!.querySelfUserInfo();
    return ret.selfUserInfo.userRule.offlinePushRule;
  }

  void _onUserRuleUpdated(ZIM zim, ZIMUserRule userRule) {
    for (final listener in List<OnUserRuleUpdated>.of(
      onUserRuleUpdatedListeners,
    )) {
      listener(userRule);
    }
  }

  void _onUserInfoUpdated(ZIM zim, ZIMUserFullInfo fullInfo) {
    final eventUserInfo = UserInfoModel.fromZIMUserInfo(fullInfo.baseInfo);
    final currentUserInfo = getSelfUserInfo();
    final mergedUserInfo =
        currentUserInfo == null
            ? eventUserInfo
            : currentUserInfo.copyWith(
              // 部分平台的更新事件只携带发生变化的字段；空字段沿用快照。
              userID:
                  eventUserInfo.userID.isNotEmpty
                      ? eventUserInfo.userID
                      : currentUserInfo.userID,
              userName:
                  eventUserInfo.userName.isNotEmpty
                      ? eventUserInfo.userName
                      : currentUserInfo.userName,
              userAvatarUrl:
                  eventUserInfo.userAvatarUrl.isNotEmpty
                      ? eventUserInfo.userAvatarUrl
                      : currentUserInfo.userAvatarUrl,
              userExtendedData:
                  eventUserInfo.userExtendedData.isNotEmpty
                      ? eventUserInfo.userExtendedData
                      : currentUserInfo.userExtendedData,
            );
    _setSelfUserInfo(mergedUserInfo);

    for (final listener in List<OnSelfUserInfoUpdated>.of(
      onSelfUserInfoUpdatedListeners,
    )) {
      listener(mergedUserInfo.copyWith());
    }
  }

  void _patchSelfUserInfo({
    String? userName,
    String? userAvatarUrl,
    String? userExtendedData,
  }) {
    final currentUserInfo = getSelfUserInfo();
    if (currentUserInfo == null) return;
    _setSelfUserInfo(
      currentUserInfo.copyWith(
        userName: userName,
        userAvatarUrl: userAvatarUrl,
        userExtendedData: userExtendedData,
      ),
    );
  }

  void _setSelfUserInfo(UserInfoModel userInfoModel) {
    _selfUserInfo = userInfoModel.copyWith();
    lastLoginUserID = userInfoModel.userID;
    UserModel.shared().userInfo = ZIMUserInfo(
      userID: userInfoModel.userID,
      userName: userInfoModel.userName,
      userAvatarUrl: userInfoModel.userAvatarUrl,
      userExtendedData: userInfoModel.userExtendedData,
    );
  }
}
