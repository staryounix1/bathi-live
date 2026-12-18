import 'package:zego_zim/zego_zim.dart';

typedef OnFriendListChanged =
    void Function(
      List<ZIMFriendInfo> friendInfoList,
      ZIMFriendListChangeAction action,
    );
typedef OnFriendInfoUpdated = void Function(List<ZIMFriendInfo> friendInfoList);
typedef OnFriendApplicationListChanged =
    void Function(
      List<ZIMFriendApplicationInfo> applicationInfoList,
      ZIMFriendApplicationListChangeAction action,
    );
typedef OnFriendApplicationUpdated =
    void Function(List<ZIMFriendApplicationInfo> applicationInfoList);

abstract class IFriendService {
  final List<OnFriendListChanged> onFriendListChangedListeners = [];
  final List<OnFriendInfoUpdated> onFriendInfoUpdatedListeners = [];
  final List<OnFriendApplicationListChanged>
  onFriendApplicationListChangedListeners = [];
  final List<OnFriendApplicationUpdated> onFriendApplicationUpdatedListeners =
      [];

  Future<ZIMFriendListQueriedResult> queryFriendList({
    required int nextFlag,
    required int count,
  });

  Future<ZIMFriendInfo> queryFriendInfo({required String userID});

  Future<ZIMFriendInfo> updateFriendAlias({
    required String userID,
    required String friendAlias,
  });

  Future<ZIMFriendInfo> updateFriendAttributes({
    required String userID,
    required Map<String, String> friendAttributes,
  });

  Future<void> deleteFriend({
    required String userID,
    required ZIMFriendDeleteType type,
  });

  Future<ZIMFriendApplicationListQueriedResult> queryFriendApplicationList({
    required int nextFlag,
    required int count,
  });

  Future<ZIMFriendApplicationAcceptedResult> acceptFriendApplication({
    required String userID,
  });

  Future<ZIMFriendApplicationRejectedResult> rejectFriendApplication({
    required String userID,
  });

  void addFriendListChangedListener(OnFriendListChanged listener) {
    onFriendListChangedListeners.add(listener);
  }

  void removeFriendListChangedListener(OnFriendListChanged listener) {
    onFriendListChangedListeners.remove(listener);
  }

  void addFriendInfoUpdatedListener(OnFriendInfoUpdated listener) {
    onFriendInfoUpdatedListeners.add(listener);
  }

  void removeFriendInfoUpdatedListener(OnFriendInfoUpdated listener) {
    onFriendInfoUpdatedListeners.remove(listener);
  }

  void addFriendApplicationListChangedListener(
    OnFriendApplicationListChanged listener,
  ) {
    onFriendApplicationListChangedListeners.add(listener);
  }

  void removeFriendApplicationListChangedListener(
    OnFriendApplicationListChanged listener,
  ) {
    onFriendApplicationListChangedListeners.remove(listener);
  }

  void addFriendApplicationUpdatedListener(
    OnFriendApplicationUpdated listener,
  ) {
    onFriendApplicationUpdatedListeners.add(listener);
  }

  void removeFriendApplicationUpdatedListener(
    OnFriendApplicationUpdated listener,
  ) {
    onFriendApplicationUpdatedListeners.remove(listener);
  }
}
