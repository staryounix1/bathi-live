import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';

// 维护消息列表，且该 VM 仅维护列表更新顺序，而每个会话的属性变更则交给各自的 Message VM 去响应
// ✅ Provider 定义
final combineMessageDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CombineMessageDetailViewModel, List<ZIMMessage>, MessageModel>(
  CombineMessageDetailViewModel.new,
);

// ✅ ViewModel 实现
class CombineMessageDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<List<ZIMMessage>, MessageModel> {
  late final IMessageService _messageService;
  late final MessageModel _message;

  @override
  Future<List<ZIMMessage>> build(MessageModel message) async {
    _messageService = ref.read(ZIMSDKServiceProvider).getMessageService();
    _message = message;
    ref.onDispose(() {
      print('[VM dispose] CombineMessageDetailViewModel dispose.');
      // 取消监听该 VM 需要维护的数据回调
      _messageService.removeMessageParamsChangedListener(
        _onMessageParamsChanged,
      );
    });
    // 监听该 VM 需要维护的数据回调
    _messageService.addMessageParamsChangedListener(_onMessageParamsChanged);

    return await _queryCombineMessageDetail(_message);
  }

  // 下载媒体消息或组合消息
  Future<void> downloadMediaFile(
    MessageModel msg,
    ZIMMediaFileType fileType,
  ) async {
    await _messageService.downloadMediaFile(
      message: msg,
      fileType: fileType,
      onMediaDownloading: (MessageModel downloadingMsg) {
        _updateVMMessage(downloadingMsg);
      },
    );
  }

  Future<List<ZIMMessage>> _queryCombineMessageDetail(
    MessageModel rootMessage,
  ) async {
    // 初始化时加载会话列表
    final result = await _messageService.queryCombineMessageDetail(
      rootMessage: rootMessage,
    );
    for (final msg in result) {
      _updateVMMessage(msg);
    }
    return result.map((e) => e.zimMessage).toList();
  }

  void _onMessageParamsChanged(List<MessageModel> messageList) {
    final currentList = state.value ?? [];
    final updatedList = [...currentList];
    bool needsSort = false;

    for (final msg in messageList) {
      final index = updatedList.indexWhere(
        (m) => MessageModel.compareMessage(m, msg.zimMessage),
      );
      if (index != -1) {
        final oldMsg = updatedList[index];
        if (oldMsg.orderKey != msg.zimMessage.orderKey) {
          needsSort = true;
        }
        updatedList[index] = msg.zimMessage;
        _updateVMMessage(msg);
      }
    }

    if (needsSort) {
      updatedList.sort((a, b) => a.orderKey.compareTo(b.orderKey));
    }

    state = AsyncData(updatedList);
  }

  // 内部方法：用于更新消息对象属性之后使得 View 响应更新
  void _updateVMMessage(MessageModel msg) {
    // 合并消息的子消息里的 key 改为其 cbInnerID 区分
    ref
        .read(
          messageVMProvider(
            MessageKey(
              msg.zimMessage.cbInnerID,
              msg.zimMessage.senderUserID,
              msg.zimMessage.orderKey,
            ),
          ).notifier,
        )
        .updateMessage(msg);
  }
}
