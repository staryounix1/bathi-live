import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';

/// 输入栏当前挂载的「待回复源消息」。
///
/// 这里保存的是完整的 [ZIMMessage] 对象而不是概要文本，
/// 因为发送时 `replyMessage` 需要把源消息原样传回 SDK；
/// 展示用的概要由 MessageSummaryUtils 现场转换。
/// 按会话隔离，避免在多个会话间串台。
final chatInputReplyMessageProvider =
    StateProvider.family<ZIMMessage?, ConversationKey>((ref, key) => null);

/// 当前在聊天页右侧展开的「回复列表详情」所属的消息。
///
/// 值为 null 表示详情面板关闭。传入的是被点击的那条消息（可能是源消息本身，
/// 也可能是某条回复消息），queryMessageRepliedList 会据此查出同一棵回复树。
final repliedListPanelMessageProvider =
    StateProvider.family<ZIMMessage?, ConversationKey>((ref, key) => null);

/// 「回到原文」的定位请求。
///
/// 详情页只负责发出请求，真正的「查询 + 滚动 + 高亮」由消息列表页消费，
/// 因为只有列表页持有 ScrollController 和每条消息的 GlobalKey。
class MessageLocateRequest {
  /// 目标消息 ID，列表中已有该消息时可直接命中。
  final dynamic messageID;

  /// 目标消息 seq，列表中没有时用于走 queryMessages 精确拉取。
  final int messageSeq;

  /// 每次请求递增，保证「连续两次定位同一条消息」也能被 ref.listen 感知到。
  final int nonce;

  const MessageLocateRequest({
    required this.messageID,
    required this.messageSeq,
    required this.nonce,
  });
}

final messageLocateRequestProvider =
    StateProvider.family<MessageLocateRequest?, ConversationKey>(
      (ref, key) => null,
    );

/// 定位请求的自增序号，全局唯一即可。
int _locateRequestNonce = 0;

int nextLocateRequestNonce() => ++_locateRequestNonce;
