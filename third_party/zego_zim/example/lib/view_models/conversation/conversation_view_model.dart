import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';

/// 主会话列表的 scope 值。空串表示「不属于任何社群」，即传统会话列表。
const String mainConversationVMScope = '';

/// conv VM 的 family key = 会话身份（ID + 类型）+ 归属列表（scope）。
///
/// 频道会话会同时出现在主会话列表和社群频道列表里，但两边的数据源不同：
/// 主列表喂的是会话域的 ZIMConversation，频道列表喂的是频道域的 ZIMCommunityChannel。
/// 如果两边共用一个 VM，后写的会盖掉先写的，等于两个数据源互相补齐，
/// 反而会掩盖掉某一域字段缺失的 SDK 问题。所以按列表隔离，各自维护各自的数据。
typedef ConversationVMKey = Tuple3<String, ZIMConversationType, String>;

extension ConversationKeyScopeExtension on ConversationKey {
  /// [scope] 为 [mainConversationVMScope] 时属于主会话列表，否则为对应社群的频道列表
  ConversationVMKey inScope(String scope) =>
      ConversationVMKey(item1, item2, scope);
}

// ✅ Provider 定义
final conversationVMProvider = StateNotifierProvider.family<
    ConversationViewModel, ConversationModel, ConversationVMKey>(
  (ref, vmKey) => ConversationViewModel(
    ConversationModel.fromEmpty(ConversationKey(vmKey.item1, vmKey.item2)),
  ),
);

// ✅ ViewModel 实现: 单独对每个 conversation 抽出 VM 的目的是实现响应式的局部刷新优化
class ConversationViewModel extends StateNotifier<ConversationModel> {
  ConversationViewModel(super.state);

  @override
  void dispose() {
    super.dispose();
    print('[VM dispose] ConversationViewModel dispose.');
  }

  void updateConversation(ConversationModel conversation) {
    // 不深拷贝的情况下会被认为无变化
    state = conversation.copyWith();
  }
}
