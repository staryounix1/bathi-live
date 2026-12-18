import 'package:tuple/tuple.dart';

import 'package:zego_zim_example/models/conversation/conversation_model.dart';

abstract class ConversationListViewModel {
  // 选中一个会话
  Future<void> selectedConversation({required ConversationKey conversationKey});
  // 供其他组件直接拿到会话列表，用于转发等场景
  Future<Tuple2<List<ConversationModel>, int>> queryConversationList({
    required int count,
    required int nextFlag,
  });
  // 重新调用一次拉取第一页的会话列表
  Future<void> refreshConversationList();
  // 加载下一页会话列表
  Future<void> loadNextPageConversation();
  // 设置会话是否免打扰
  Future<void> notifyConversation({
    required isNotify,
    required ConversationKey conversationKey,
  });
  // 删除会话
  Future<void> deleteConversation({required ConversationKey conversationKey});
  // 删除所有会话
  Future<void> deleteAllConversations({bool? isAlsoDeleteServerConversation});
  // 置顶会话
  Future<void> pinConversation({
    required bool isPinned,
    required ConversationKey conversationKey,
  });
  // 设置或取消会话标记
  Future<void> setConversationMark({
    required int markType,
    required bool enable,
    required ConversationKey conversationKey,
  });
  // 清理会话未读数
  Future<void> clearConversationUnreadMessageCount({
    required ConversationKey conversationKey,
  });
  // 清理全部会话未读数
  Future<void> clearTotalConversationUnreadMessageCount();
  // 设置会话操作
  Future<void> setConversationDraft({
    required String draft,
    required ConversationKey conversationKey,
  });
  // 创建频道（仅频道会话）
  Future<void> createCommunityChannel({
    required String communityID,
    required String channelID,
    String? channelName,
    String? channelAvatarUrl,
    String? channelNotice,
    Map<String, String>? channelAttributes,
  });
}
