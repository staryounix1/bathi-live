import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_do_search_info_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

final messageSearchedResultViewModelProvider = AsyncNotifierProvider.family<
    MessageSearchedResultViewModel,
    List<MessageModel>,
    MessageDoSearchInfoModel>(
  /*(ref, tuple) {
  final (conversationKey, config) = tuple;
  return MessageSearchedResultViewModel(ref, conversationKey, config);
}*/
  MessageSearchedResultViewModel.new,
);

class MessageSearchedResultViewModel
    extends FamilyAsyncNotifier<List<MessageModel>, MessageDoSearchInfoModel> {
  late final ConversationKey _conversationKey;
  late final ZIMMessageSearchConfig _config;
  late final IMessageService _messageService;
  ZIMMessage? _nextMessage;
  bool _isLoadDone = false;

  @override
  Future<List<MessageModel>> build(MessageDoSearchInfoModel infoModel) async {
    ref.onDispose(() {
      print('[VM dispose] MessageSearchedResultViewModel dispose.');
    });
    _messageService = ref.read(ZIMSDKServiceProvider).getMessageService();
    _conversationKey = infoModel.conversationKey;
    _config = infoModel.config;
    final msgList = await _searchMessages();
    print(
      '[DEMO] first search message list size: ${msgList.length}, keywords: ${_config.keywords}, msg types: ${_config.messageTypes}, sub types: ${_config.subMessageTypes}, sender ids: ${_config.senderUserIDs}, time scale: (${_config.startTime}, ${_config.endTime})',
    );
    return msgList;
  }

  Future<List<MessageModel>> _searchMessages() async {
    final ret = await _messageService.searchLocalMessage(
      conversationID: _conversationKey.item1,
      conversationType: _conversationKey.item2,
      count: _config.count,
      nextMessage: _nextMessage,
      config: _config,
    );
    print('[DEMO] search message list : ${ret.item1.length}');
    _nextMessage = ret.item2;
    if (ret.item2 == null) {
      _isLoadDone = true;
    }
    return ret.item1;
  }

  Future<bool> loadMore({
    required ZIMMessageOrder order,
    required BuildContext context,
  }) async {
    final nextBatch = await _searchMessages();
    if (nextBatch.isEmpty || _isLoadDone) return false;

    // 取出当前列表（如果还没有就用空数组）
    final currentList = state.value ?? [];

    // 按顺序拼接新数据
    final mergedList = order == ZIMMessageOrder.descending
        ? [...currentList, ...nextBatch] // 降序：旧消息往下加载
        : [...nextBatch, ...currentList]; // 升序：旧消息往上加载

    // ✅ 更新 state
    state = AsyncData(mergedList);

    return true;
  }
}
