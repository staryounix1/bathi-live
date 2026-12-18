import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';

import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/community/selected_community_id_provider.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/services/modules/group_service_interface.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';

// 维护每个群组的成员列表，以及在此监听列表增删事件
// ✅ Provider 定义
final messageReactionsUserListViewModelProvider =
    AsyncNotifierProvider.autoDispose.family<
        MessageReactionsUserListViewModel,
        List<UserInfoModel>,
        MessageSelectedReaction>(MessageReactionsUserListViewModel.new);

// ✅ ViewModel 实现
class MessageReactionsUserListViewModel extends AutoDisposeFamilyAsyncNotifier<
    List<UserInfoModel>, MessageSelectedReaction> {
  late IMessageService _service;
  late MessageModel _messageModel;
  String _seletedReaction = '';
  int? _nextFlag;
  bool _isLoadDone = false;

  @override
  Future<List<UserInfoModel>> build(
    MessageSelectedReaction msgSelectedReaction,
  ) async {
    _service = ref.read(ZIMSDKServiceProvider).getMessageService();
    _messageModel = msgSelectedReaction.item1;
    _seletedReaction = msgSelectedReaction.item2;

    ref.onDispose(() {
      print('[VM dispose] MessageReactionsUserListViewModel dispose.');
      // 取消监听该 VM 需要维护的数据回调
      _service.removeMessageReactionUserListChangedListener(
        _onMessageReactionUserListChanged,
      );
    });
    // 监听该 VM 需要维护的数据回调
    _service.addMessageReactionUserListChangedListener(
      _onMessageReactionUserListChanged,
    );

    // 初始化时加载表态列表
    return await _queryMessageReactionUserList(
      count: 100,
      reaction: _seletedReaction,
    );
  }

  bool hasMoreList() {
    return !_isLoadDone;
  }

  Future<bool> loadMoreReactionUserList() async {
    final previousList = state.value ?? [];

    state = const AsyncLoading<List<UserInfoModel>>().copyWithPrevious(state);
    final result = await _queryMessageReactionUserList(
      count: 100,
      reaction: _seletedReaction,
    );
    if (result.isEmpty) {
      state = AsyncData(previousList);
      return false;
    }

    final updated = [...previousList, ...result];
    state = AsyncData(updated);

    return !_isLoadDone;
  }

  Future<void> loadFirstPageAllReactionsUserList() async {
    _seletedReaction = '';
    final list = await _queryMessageReactionUserList(
      count: 100,
      reaction: _seletedReaction,
    );
    state = AsyncData(list);
  }

  Future<void> loadFirstPageReactionUserList({required String reaction}) async {
    _seletedReaction = reaction;
    final list = await _queryMessageReactionUserList(
      count: 100,
      reaction: _seletedReaction,
    );
    state = AsyncData(list);
  }

  Future<List<UserInfoModel>> _queryMessageReactionUserList({
    required int count,
    required String reaction,
    bool resetPaging = false,
  }) async {
    if (resetPaging) {
      _nextFlag = 0;
      _isLoadDone = false;
    }

    final ret = await _service.queryMessageReactionUserList(
      reaction: reaction,
      message: _messageModel,
      count: count,
      nextFlag: _nextFlag,
    );
    if (!_isLoadDone && ret.item2 == null) {
      _isLoadDone = true;
    }
    _nextFlag = ret.item2;

    return ret.item1;
  }

  void _onMessageReactionUserListChanged(
    List<ZIMMessageReactionUserChangeInfo> userChangeInfoList,
  ) {
    final currentList = state.value;
    if (currentList == null) return;

    final changeInfoList = _seletedReaction.isEmpty
        ? userChangeInfoList
        : userChangeInfoList
            .where((info) => info.reactionType == _seletedReaction)
            .toList();

    if (changeInfoList.isEmpty) return;

    final updatedList = List<UserInfoModel>.from(currentList);

    for (final changeInfo in changeInfoList) {
      final userIndex = updatedList.indexWhere(
        (user) => user.userID == changeInfo.userID,
      );

      switch (changeInfo.action) {
        case ZIMMessageReactionUserChangeAction.added:
          if (userIndex >= 0) {
            final oldUser = updatedList[userIndex];
            final oldReactions = List<ZIMMessageReactionSimpleInfo>.from(
              oldUser.reactions ?? const [],
            );

            final reactionIndex = oldReactions.indexWhere(
              (r) => r.reactionType == changeInfo.reactionType,
            );

            if (reactionIndex >= 0) {
              oldReactions[reactionIndex] = ZIMMessageReactionSimpleInfo(
                reactionType: changeInfo.reactionType,
                sumCount: changeInfo.sumCount,
              );
            } else {
              oldReactions.add(
                ZIMMessageReactionSimpleInfo(
                  reactionType: changeInfo.reactionType,
                  sumCount: changeInfo.sumCount,
                ),
              );
            }

            updatedList[userIndex] = oldUser.copyWith(
              simpleReactions: oldReactions,
            );
          } else {
            updatedList.add(
              UserInfoModel(
                userID: changeInfo.userID,
                reactions: [
                  ZIMMessageReactionSimpleInfo(
                    reactionType: changeInfo.reactionType,
                    sumCount: changeInfo.sumCount,
                  ),
                ],
              ),
            );
          }
          break;

        case ZIMMessageReactionUserChangeAction.deleted:
          if (userIndex < 0) {
            break;
          }

          // 当前是某个具体表态 tab：直接删整条用户
          if (_seletedReaction.isNotEmpty) {
            updatedList.removeAt(userIndex);
            break;
          }

          // 当前是“全部表态”：只删对应 reactionType
          final oldUser = updatedList[userIndex];
          final oldReactions = List<ZIMMessageReactionSimpleInfo>.from(
            oldUser.reactions ?? const [],
          );

          oldReactions.removeWhere(
            (r) => r.reactionType == changeInfo.reactionType,
          );

          if (oldReactions.isEmpty) {
            updatedList.removeAt(userIndex);
          } else {
            updatedList[userIndex] = oldUser.copyWith(
              simpleReactions: oldReactions,
            );
          }
          break;
      }
    }

    state = AsyncData(updatedList);
  }
}
