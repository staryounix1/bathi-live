import 'package:tuple/tuple.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';

// ✅ Provider 定义
final messageVMProvider =
    StateNotifierProvider.family<MessageViewModel, MessageModel, MessageKey>(
  (ref, messageKey) => MessageViewModel(
    MessageModel(type: MessageType.unknown, zimMessage: ZIMMessage()),
  ),
);

// ✅ ViewModel 实现: 单独对每个 conversation 抽出 VM 的目的是实现响应式的局部刷新优化
class MessageViewModel extends StateNotifier<MessageModel> {
  MessageViewModel(super.state);

  @override
  void dispose() {
    super.dispose();
    print('[VM dispose] MessageViewModel dispose.');
  }

  // TODO: 后续再拆分出来 update 不同的子项
  void updateMessage(MessageModel message) {
    // 不深拷贝的情况下会被认为无变化
    state = message.copyWith();
  }
}
