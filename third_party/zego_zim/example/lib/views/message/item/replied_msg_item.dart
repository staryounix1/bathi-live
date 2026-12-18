import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';

/// 消息气泡「上方」的源消息引用条。
///
/// 当一条消息带有 [ZIMMessageRepliedInfo] 时，说明它是某条源消息的回复，
/// 参照飞书的交互，在气泡上方压一条灰色的源消息概要，单击可以打开回复列表详情。
class RepliedSourceItem extends StatelessWidget {
  final ZIMMessageRepliedInfo repliedInfo;

  /// 源消息发送者的展示名，取不到时回落为 userID。
  final String? senderDisplayName;

  /// 概要条的最大宽度，和气泡保持一致，避免长文本把消息列撑宽。
  final double maxWidth;

  /// 自己发的消息靠右排布，概要条也要跟着右对齐。
  final bool isSelf;

  final VoidCallback? onTap;

  const RepliedSourceItem({
    super.key,
    required this.repliedInfo,
    required this.maxWidth,
    this.senderDisplayName,
    this.isSelf = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = MessageSummaryUtils.isRepliedSourceAvailable(
      repliedInfo,
    );
    final summary = MessageSummaryUtils.summaryLineOfRepliedInfo(
      repliedInfo,
      displayName: senderDisplayName,
    );

    return Align(
      alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            // 源消息已被删除 / 查不到时不再提供跳转，避免点了没有任何反馈
            onTap: isAvailable ? onTap : null,
            borderRadius: BorderRadius.circular(4),
            child: Container(
              margin: const EdgeInsets.only(bottom: 3),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F5),
                borderRadius: BorderRadius.circular(4),
                border: const Border(
                  left: BorderSide(color: Color(0xFFBFC5D1), width: 2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.reply, size: 12, color: Color(0xFF8A94A6)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF6B7280),
                        fontStyle:
                            isAvailable ? FontStyle.normal : FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 消息气泡「下方」的被回复条数按钮。
///
/// 依据源消息自身的 [ZIMMessage.rootRepliedCount] 展示「N 条回复」，
/// 单击后同样打开回复列表详情。
class RepliedCountItem extends StatelessWidget {
  final int repliedCount;
  final bool isSelf;
  final VoidCallback? onTap;

  const RepliedCountItem({
    super.key,
    required this.repliedCount,
    this.isSelf = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (repliedCount <= 0) return const SizedBox.shrink();

    return Align(
      alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.forum_outlined,
                  size: 12,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(width: 4),
                Text(
                  '$repliedCount 条回复',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 14,
                  color: Color(0xFF2563EB),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
