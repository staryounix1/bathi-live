import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';

/// 输入栏上方的「正在回复某条消息」展示条。
///
/// 参照微信 / 飞书的交互：选中「回复消息」之后，源消息以一行灰色概要的形式
/// 附着在输入栏上方，右侧提供一个关掉的入口。
///
/// 注意这里只负责展示，真正被完整保存下来的 [ZIMMessage] 由
/// chatInputReplyMessageProvider 持有 —— 发送时需要把源消息原样交回 SDK，
/// 概要是现算的，不能反过来用概要去还原消息。
class ReplySourcePreviewBar extends StatelessWidget {
  final ZIMMessage replyToMessage;

  /// 源消息发送者的展示名，取不到时回落为 userID。
  final String? senderDisplayName;

  final VoidCallback? onCancel;

  const ReplySourcePreviewBar({
    super.key,
    required this.replyToMessage,
    this.senderDisplayName,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final summary = MessageSummaryUtils.summaryLineOfMessage(
      replyToMessage,
      displayName: senderDisplayName,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F2F5),
          borderRadius: BorderRadius.circular(4),
          border: const Border(
            left: BorderSide(color: Color(0xFFBFC5D1), width: 2),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.reply, size: 14, color: Color(0xFF8A94A6)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '回复 $summary',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              color: const Color(0xFF8A94A6),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              tooltip: '取消回复',
              onPressed: onCancel,
            ),
          ],
        ),
      ),
    );
  }
}
