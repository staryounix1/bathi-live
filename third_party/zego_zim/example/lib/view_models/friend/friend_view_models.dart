import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/modules/friend_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

const _friendPageSize = 50;

class FriendListState {
  final List<ZIMFriendInfo> friends;
  final int nextFlag;
  final bool isLoadingMore;
  final String loadMoreError;

  const FriendListState({
    required this.friends,
    required this.nextFlag,
    this.isLoadingMore = false,
    this.loadMoreError = '',
  });

  bool get hasMore => nextFlag != 0;

  FriendListState copyWith({
    List<ZIMFriendInfo>? friends,
    int? nextFlag,
    bool? isLoadingMore,
    String? loadMoreError,
  }) {
    return FriendListState(
      friends: friends ?? this.friends,
      nextFlag: nextFlag ?? this.nextFlag,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError ?? this.loadMoreError,
    );
  }
}

final friendListViewModelProvider =
    AsyncNotifierProvider.autoDispose<FriendListViewModel, FriendListState>(
      FriendListViewModel.new,
    );

class FriendListViewModel extends AutoDisposeAsyncNotifier<FriendListState> {
  late final IFriendService _friendService;

  @override
  Future<FriendListState> build() async {
    _friendService = ref.read(ZIMSDKServiceProvider).getFriendService();
    _friendService.addFriendListChangedListener(_onFriendListChanged);
    _friendService.addFriendInfoUpdatedListener(_onFriendInfoUpdated);
    ref.onDispose(() {
      _friendService.removeFriendListChangedListener(_onFriendListChanged);
      _friendService.removeFriendInfoUpdatedListener(_onFriendInfoUpdated);
    });
    return _queryFirstPage();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_queryFirstPage);
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true, loadMoreError: ''));
    try {
      final result = await _friendService.queryFriendList(
        nextFlag: current.nextFlag,
        count: _friendPageSize,
      );
      state = AsyncData(
        current.copyWith(
          friends: _sortFriends(
            _upsertFriends(current.friends, result.friendList),
          ),
          nextFlag: result.nextFlag,
          isLoadingMore: false,
          loadMoreError: '',
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreError: error.toString()),
      );
    }
  }

  Future<FriendListState> _queryFirstPage() async {
    final result = await _friendService.queryFriendList(
      nextFlag: 0,
      count: _friendPageSize,
    );
    return FriendListState(
      friends: _sortFriends(result.friendList),
      nextFlag: result.nextFlag,
    );
  }

  void _onFriendListChanged(
    List<ZIMFriendInfo> friendInfoList,
    ZIMFriendListChangeAction action,
  ) {
    final current = state.asData?.value;
    if (current == null) return;

    final updatedFriends = switch (action) {
      ZIMFriendListChangeAction.added => _upsertFriends(
        current.friends,
        friendInfoList,
      ),
      ZIMFriendListChangeAction.deleted =>
        current.friends.where((friend) {
          return !friendInfoList.any((item) => item.userID == friend.userID);
        }).toList(),
    };
    state = AsyncData(current.copyWith(friends: _sortFriends(updatedFriends)));
  }

  void _onFriendInfoUpdated(List<ZIMFriendInfo> friendInfoList) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        friends: _sortFriends(_upsertFriends(current.friends, friendInfoList)),
      ),
    );
  }
}

class FriendApplicationListState {
  final List<ZIMFriendApplicationInfo> applications;
  final int nextFlag;
  final bool isLoadingMore;
  final String loadMoreError;
  final Set<String> processingUserIDs;

  const FriendApplicationListState({
    required this.applications,
    required this.nextFlag,
    this.isLoadingMore = false,
    this.loadMoreError = '',
    this.processingUserIDs = const {},
  });

  bool get hasMore => nextFlag != 0;

  int get waitingReceivedCount =>
      applications.where((application) {
        final isReceived =
            application.type == ZIMFriendApplicationType.received ||
            application.type == ZIMFriendApplicationType.both;
        return isReceived &&
            application.state == ZIMFriendApplicationState.waiting;
      }).length;

  FriendApplicationListState copyWith({
    List<ZIMFriendApplicationInfo>? applications,
    int? nextFlag,
    bool? isLoadingMore,
    String? loadMoreError,
    Set<String>? processingUserIDs,
  }) {
    return FriendApplicationListState(
      applications: applications ?? this.applications,
      nextFlag: nextFlag ?? this.nextFlag,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError ?? this.loadMoreError,
      processingUserIDs: processingUserIDs ?? this.processingUserIDs,
    );
  }
}

final friendApplicationListViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      FriendApplicationListViewModel,
      FriendApplicationListState
    >(FriendApplicationListViewModel.new);

class FriendApplicationListViewModel
    extends AutoDisposeAsyncNotifier<FriendApplicationListState> {
  late final IFriendService _friendService;

  @override
  Future<FriendApplicationListState> build() async {
    _friendService = ref.read(ZIMSDKServiceProvider).getFriendService();
    _friendService.addFriendApplicationListChangedListener(
      _onFriendApplicationListChanged,
    );
    _friendService.addFriendApplicationUpdatedListener(
      _onFriendApplicationUpdated,
    );
    ref.onDispose(() {
      _friendService.removeFriendApplicationListChangedListener(
        _onFriendApplicationListChanged,
      );
      _friendService.removeFriendApplicationUpdatedListener(
        _onFriendApplicationUpdated,
      );
    });
    return _queryFirstPage();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_queryFirstPage);
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true, loadMoreError: ''));
    try {
      final result = await _friendService.queryFriendApplicationList(
        nextFlag: current.nextFlag,
        count: _friendPageSize,
      );
      state = AsyncData(
        current.copyWith(
          applications: _sortApplications(
            _upsertApplications(current.applications, result.applicationList),
          ),
          nextFlag: result.nextFlag,
          isLoadingMore: false,
          loadMoreError: '',
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreError: error.toString()),
      );
    }
  }

  Future<void> accept(String userID) {
    return _respondToApplication(userID, accept: true);
  }

  Future<void> reject(String userID) {
    return _respondToApplication(userID, accept: false);
  }

  Future<void> _respondToApplication(
    String userID, {
    required bool accept,
  }) async {
    final current = state.asData?.value;
    if (current == null || current.processingUserIDs.contains(userID)) return;

    state = AsyncData(
      current.copyWith(
        processingUserIDs: {...current.processingUserIDs, userID},
      ),
    );
    try {
      if (accept) {
        await _friendService.acceptFriendApplication(userID: userID);
      } else {
        await _friendService.rejectFriendApplication(userID: userID);
      }
      final refreshed = await _queryFirstPage();
      state = AsyncData(refreshed);
    } catch (_) {
      final latest = state.asData?.value ?? current;
      state = AsyncData(
        latest.copyWith(
          processingUserIDs: {...latest.processingUserIDs}..remove(userID),
        ),
      );
      rethrow;
    }
  }

  Future<FriendApplicationListState> _queryFirstPage() async {
    final result = await _friendService.queryFriendApplicationList(
      nextFlag: 0,
      count: _friendPageSize,
    );
    return FriendApplicationListState(
      applications: _sortApplications(result.applicationList),
      nextFlag: result.nextFlag,
    );
  }

  void _onFriendApplicationListChanged(
    List<ZIMFriendApplicationInfo> applicationInfoList,
    ZIMFriendApplicationListChangeAction action,
  ) {
    final current = state.asData?.value;
    if (current == null) return;

    final updatedApplications = switch (action) {
      ZIMFriendApplicationListChangeAction.added => _upsertApplications(
        current.applications,
        applicationInfoList,
      ),
      ZIMFriendApplicationListChangeAction.deleted =>
        current.applications.where((application) {
          return !applicationInfoList.any(
            (item) => item.applyUser.userID == application.applyUser.userID,
          );
        }).toList(),
    };
    state = AsyncData(
      current.copyWith(applications: _sortApplications(updatedApplications)),
    );
  }

  void _onFriendApplicationUpdated(
    List<ZIMFriendApplicationInfo> applicationInfoList,
  ) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        applications: _sortApplications(
          _upsertApplications(current.applications, applicationInfoList),
        ),
      ),
    );
  }
}

List<ZIMFriendInfo> _upsertFriends(
  List<ZIMFriendInfo> current,
  List<ZIMFriendInfo> updates,
) {
  final byUserID = {for (final friend in current) friend.userID: friend};
  for (final friend in updates) {
    byUserID[friend.userID] = friend;
  }
  return byUserID.values.toList();
}

List<ZIMFriendInfo> _sortFriends(List<ZIMFriendInfo> friends) {
  final sorted = [...friends];
  sorted.sort((a, b) => _friendDisplayName(a).compareTo(_friendDisplayName(b)));
  return sorted;
}

String _friendDisplayName(ZIMFriendInfo friend) {
  if (friend.friendAlias.isNotEmpty) return friend.friendAlias.toLowerCase();
  if (friend.userName.isNotEmpty) return friend.userName.toLowerCase();
  return friend.userID.toLowerCase();
}

List<ZIMFriendApplicationInfo> _upsertApplications(
  List<ZIMFriendApplicationInfo> current,
  List<ZIMFriendApplicationInfo> updates,
) {
  final byUserID = {
    for (final application in current)
      application.applyUser.userID: application,
  };
  for (final application in updates) {
    byUserID[application.applyUser.userID] = application;
  }
  return byUserID.values.toList();
}

List<ZIMFriendApplicationInfo> _sortApplications(
  List<ZIMFriendApplicationInfo> applications,
) {
  final sorted = [...applications];
  sorted.sort((a, b) {
    final aTime = a.updateTime > 0 ? a.updateTime : a.createTime;
    final bTime = b.updateTime > 0 ? b.updateTime : b.createTime;
    return bTime.compareTo(aTime);
  });
  return sorted;
}
