import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

typedef OnSelfUserInfoUpdated = void Function(UserInfoModel userInfo);

typedef OnUserRuleUpdated = void Function(ZIMUserRule userRule);

abstract class IUserService {
  final List<OnSelfUserInfoUpdated> onSelfUserInfoUpdatedListeners = [];
  final List<OnUserRuleUpdated> onUserRuleUpdatedListeners = [];

  Future<void> login({required String userID, String? userName});

  Future<void> logout();

  Future<List<UserInfoModel>> queryUsersInfo({
    required List<String> userIDs,
    required bool isQueryFromServer,
  });

  Future<UserInfoModel> querySelfUserInfo();

  /// 获取 Service 当前维护的自用户信息快照；尚未完成登录或查询时返回 null。
  UserInfoModel? getSelfUserInfo();

  Future<void> updateUserName({required String userName});

  Future<void> updateUserAvatarUrl({required String userAvatarUrl});

  Future<void> updateUserExtendedData({required String userExtendedData});

  /// 全量覆盖更新离线推送规则（开关 + 免打扰）。
  /// 返回服务端回显的规则。改单项应先 queryOfflinePushRule 再整份提交。
  Future<ZIMUserOfflinePushRule> updateUserOfflinePushRule({
    required ZIMUserOfflinePushRule rule,
  });

  /// 查询当前离线推送规则（经 querySelfUserInfo 回读）。
  Future<ZIMUserOfflinePushRule> queryOfflinePushRule();

  void addSelfUserInfoUpdatedListener(OnSelfUserInfoUpdated listener) {
    onSelfUserInfoUpdatedListeners.add(listener);
  }

  void removeSelfUserInfoUpdatedListener(OnSelfUserInfoUpdated listener) {
    onSelfUserInfoUpdatedListeners.remove(listener);
  }

  void addUserRuleUpdatedListener(OnUserRuleUpdated listener) {
    onUserRuleUpdatedListeners.add(listener);
  }

  void removeUserRuleUpdatedListener(OnUserRuleUpdated listener) {
    onUserRuleUpdatedListeners.remove(listener);
  }
}
