import 'package:zego_zim_example/models/conversation/conversation_model.dart';

class ConversationSortInfoModel {
  final ConversationKey conversationKey;
  int orderKey;

  ConversationSortInfoModel({
    required this.conversationKey,
    required this.orderKey,
  });

  void updateOrderKey(int orderKey) {
    this.orderKey = orderKey;
  }
}

/// 返回按 [ConversationSortInfoModel.orderKey] 从新到旧排列的新列表。
///
/// 会话列表的查询结果、分页结果和回调结果都通过这里归一化，避免各入口对
/// SDK 返回顺序作出不同假设。
List<ConversationSortInfoModel> sortConversationsByLatestOrderKey(
  Iterable<ConversationSortInfoModel> conversations,
) {
  return List<ConversationSortInfoModel>.of(conversations)
    ..sort((a, b) => b.orderKey.compareTo(a.orderKey));
}
