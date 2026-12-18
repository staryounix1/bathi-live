import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/modules/friend_service_interface.dart';

class FriendService extends IFriendService {
  static final FriendService _instance = FriendService._internal();

  factory FriendService() => _instance;

  FriendService._internal() {
    ZIMEventHandler.onFriendListChanged = _onFriendListChanged;
    ZIMEventHandler.onFriendInfoUpdated = _onFriendInfoUpdated;
    ZIMEventHandler.onFriendApplicationListChanged =
        _onFriendApplicationListChanged;
    ZIMEventHandler.onFriendApplicationUpdated = _onFriendApplicationUpdated;
  }

  @override
  Future<ZIMFriendListQueriedResult> queryFriendList({
    required int nextFlag,
    required int count,
  }) {
    return ZIM.getInstance()!.queryFriendList(
      ZIMFriendListQueryConfig(nextFlag: nextFlag, count: count),
    );
  }

  @override
  Future<ZIMFriendInfo> queryFriendInfo({required String userID}) async {
    final result = await ZIM.getInstance()!.queryFriendsInfo([userID]);
    if (result.errorUserList.isNotEmpty) {
      final error = result.errorUserList.first;
      throw StateError('${error.userID} 查询失败，错误码：${error.reason}');
    }
    if (result.friendInfos.isEmpty) {
      throw StateError('未查询到好友 $userID');
    }
    return result.friendInfos.first;
  }

  @override
  Future<ZIMFriendInfo> updateFriendAlias({
    required String userID,
    required String friendAlias,
  }) async {
    final result = await ZIM.getInstance()!.updateFriendAlias(
      friendAlias,
      userID,
    );
    return result.friendInfo;
  }

  @override
  Future<ZIMFriendInfo> updateFriendAttributes({
    required String userID,
    required Map<String, String> friendAttributes,
  }) async {
    final result = await ZIM.getInstance()!.updateFriendAttributes(
      friendAttributes,
      userID,
    );
    return result.friendInfo;
  }

  @override
  Future<void> deleteFriend({
    required String userID,
    required ZIMFriendDeleteType type,
  }) async {
    final result = await ZIM.getInstance()!.deleteFriends([
      userID,
    ], ZIMFriendDeleteConfig(type: type));
    if (result.errorUserList.isNotEmpty) {
      final error = result.errorUserList.first;
      throw StateError('${error.userID} 删除失败，错误码：${error.reason}');
    }
  }

  @override
  Future<ZIMFriendApplicationListQueriedResult> queryFriendApplicationList({
    required int nextFlag,
    required int count,
  }) {
    return ZIM.getInstance()!.queryFriendApplicationList(
      ZIMFriendApplicationListQueryConfig(nextFlag: nextFlag, count: count),
    );
  }

  @override
  Future<ZIMFriendApplicationAcceptedResult> acceptFriendApplication({
    required String userID,
  }) {
    return ZIM.getInstance()!.acceptFriendApplication(
      userID,
      ZIMFriendApplicationAcceptConfig(),
    );
  }

  @override
  Future<ZIMFriendApplicationRejectedResult> rejectFriendApplication({
    required String userID,
  }) {
    return ZIM.getInstance()!.rejectFriendApplication(
      userID,
      ZIMFriendApplicationRejectConfig(),
    );
  }

  void _onFriendListChanged(
    ZIM zim,
    List<ZIMFriendInfo> friendInfoList,
    ZIMFriendListChangeAction action,
  ) {
    for (final listener in List<OnFriendListChanged>.of(
      onFriendListChangedListeners,
    )) {
      listener(friendInfoList, action);
    }
  }

  void _onFriendInfoUpdated(ZIM zim, List<ZIMFriendInfo> friendInfoList) {
    for (final listener in List<OnFriendInfoUpdated>.of(
      onFriendInfoUpdatedListeners,
    )) {
      listener(friendInfoList);
    }
  }

  void _onFriendApplicationListChanged(
    ZIM zim,
    List<ZIMFriendApplicationInfo> applicationInfoList,
    ZIMFriendApplicationListChangeAction action,
  ) {
    for (final listener in List<OnFriendApplicationListChanged>.of(
      onFriendApplicationListChangedListeners,
    )) {
      listener(applicationInfoList, action);
    }
  }

  void _onFriendApplicationUpdated(
    ZIM zim,
    List<ZIMFriendApplicationInfo> applicationInfoList,
  ) {
    for (final listener in List<OnFriendApplicationUpdated>.of(
      onFriendApplicationUpdatedListeners,
    )) {
      listener(applicationInfoList);
    }
  }
}
