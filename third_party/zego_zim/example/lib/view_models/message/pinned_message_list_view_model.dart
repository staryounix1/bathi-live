import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

/// 维护单个会话的置顶消息列表。
///
/// 数据有两个来源，缺一不可：
///   1. 进入聊天页时 queryPinnedMessageList 拉一次全量，补齐本端还不知道的置顶；
///   2. onMessagePinStatusChanged 增量维护，其他端置顶 / 取消置顶时跟着变。
///
/// ✅ Provider 定义
final pinnedMessageListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<PinnedMessageListViewModel, List<ZIMMessage>, ConversationKey>(
      PinnedMessageListViewModel.new,
    );

// ✅ ViewModel 实现
class PinnedMessageListViewModel
    extends AutoDisposeFamilyAsyncNotifier<List<ZIMMessage>, ConversationKey> {
  late final IMessageService _messageService;
  late final ConversationKey _conversationKey;

  @override
  Future<List<ZIMMessage>> build(ConversationKey conversationKey) async {
    _messageService = ref.read(ZIMSDKServiceProvider).getMessageService();
    _conversationKey = conversationKey;
    ref.onDispose(() {
      print(
        '[VM dispose] PinnedMessageListViewModel dispose. '
        'conv id: ${_conversationKey.item1}',
      );
      _messageService.removeMessagePinStatusChangedListener(
        _onMessagePinStatusChanged,
      );
    });
    _messageService.addMessagePinStatusChangedListener(
      _onMessagePinStatusChanged,
    );

    return await _queryPinnedMessageList();
  }

  /// 取消置顶
  Future<void> unpinMessage(ZIMMessage message) async {
    await _messageService.pinMessage(message: message, isPinned: false);
  }

  /// 置顶
  Future<void> pinMessage(ZIMMessage message) async {
    await _messageService.pinMessage(message: message, isPinned: true);
  }

  /// 重新拉取全量置顶列表
  Future<void> refreshPinnedMessageList() async {
    state = await AsyncValue.guard(_queryPinnedMessageList);
  }

  Future<List<ZIMMessage>> _queryPinnedMessageList() async {
    final result = await _messageService.queryPinnedMessageList(
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
    );
    return _sorted(result.map((e) => e.zimMessage).toList());
  }

  void _onMessagePinStatusChanged(
    List<ZIMMessagePinStatusChangeInfo> changeInfoList,
  ) {
    final currentList = state.value;
    if (currentList == null) return;

    final updatedList = [...currentList];
    bool hasChanges = false;

    for (final info in changeInfoList) {
      final message = info.message;
      if (message.conversationID != _conversationKey.item1 ||
          message.conversationType != _conversationKey.item2) {
        continue;
      }

      final index = updatedList.indexWhere(
        (m) => MessageModel.compareMessage(m, message),
      );

      switch (info.pinStatus) {
        case ZIMMessagePinStatus.notPinned:
          if (index != -1) {
            updatedList.removeAt(index);
            hasChanges = true;
          }
          break;
        case ZIMMessagePinStatus.pinned:
        case ZIMMessagePinStatus.updated:
          // updated 表示置顶信息有变（比如换了置顶人），同样按整条替换处理；
          // 本端还没有这条置顶时则补进列表
          if (index != -1) {
            updatedList[index] = message;
          } else {
            updatedList.add(message);
          }
          hasChanges = true;
          break;
      }
    }

    if (hasChanges) {
      state = AsyncData(_sorted(updatedList));
    }
  }

  // 最近置顶的排在最前面，和飞书 / WhatsApp 的置顶栏一致
  List<ZIMMessage> _sorted(List<ZIMMessage> list) {
    return list..sort((a, b) => b.pinnedTime.compareTo(a.pinnedTime));
  }
}
