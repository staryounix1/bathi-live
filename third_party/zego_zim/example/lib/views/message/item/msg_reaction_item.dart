import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

typedef OnEmojiTap = void Function(String emoji);
typedef OnViewMoreTap = void Function(String reaction);

class MsgReactionView extends StatelessWidget {
  final List<ZIMMessageReaction> reactions;
  final Map<String, UserInfoModel>? userInfos;
  final OnEmojiTap? onEmojiTap;
  final OnViewMoreTap? onViewMoreTap;
  final double maxWidth;

  const MsgReactionView({
    Key? key,
    required this.reactions,
    required this.maxWidth,
    this.userInfos,
    this.onEmojiTap,
    this.onViewMoreTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: reactions
            .map(
              (reaction) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _ReactionItem(
                  reaction: reaction,
                  userInfos: userInfos,
                  onEmojiTap: onEmojiTap,
                  onViewMoreTap: onViewMoreTap,
                  maxWidth: maxWidth,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ReactionItem extends StatelessWidget {
  final ZIMMessageReaction reaction;
  final Map<String, UserInfoModel>? userInfos;
  final OnEmojiTap? onEmojiTap;
  final OnViewMoreTap? onViewMoreTap;
  final double maxWidth;

  const _ReactionItem({
    Key? key,
    required this.reaction,
    required this.maxWidth,
    this.userInfos,
    this.onEmojiTap,
    this.onViewMoreTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final emoji = reaction.reactionType;
    final users = reaction.userList
        .map((e) => userInfos?[e.userID]?.userName ?? e.userID)
        .toList();

    // 显示最多 5 个用户
    final displayUsers = users.take(5).toList();
    final remainingUsers = users.length - displayUsers.length;

    // 如果 totalCount 比 userList 更大，则计算差额 N
    final totalRemaining = (reaction.totalCount > users.length)
        ? (reaction.totalCount - users.length)
        : 0;

    final selfIncluded = reaction.isSelfIncluded;

    final userText = displayUsers.asMap().entries.map((entry) {
      final i = entry.key;
      final user = entry.value;
      final isLast = i == displayUsers.length - 1;
      return '$user${!isLast ? ', ' : ''}';
    }).join('');

    String tooltipMessage = users.join(', ');
    if (totalRemaining > 0) {
      tooltipMessage += '\n... +$totalRemaining人，点击查看详情';
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color:
              selfIncluded ? const Color(0xFFE8F0FF) : const Color(0xFFF2F3F5),
          borderRadius: BorderRadius.circular(16),
          border: selfIncluded
              ? Border.all(color: Colors.blueAccent, width: 1)
              : null,
        ),
        child: GestureDetector(
          onTap: () => onEmojiTap?.call(emoji),
          child: Tooltip(
            message: tooltipMessage,
            preferBelow: false,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.85),
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.all(8),
            textStyle: const TextStyle(color: Colors.white, fontSize: 13),
            waitDuration: const Duration(milliseconds: 300),
            showDuration: const Duration(seconds: 2),
            child: Wrap(
              alignment: WrapAlignment.start,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 2,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 16)),
                Text(
                  reaction.sumCount.toString(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4F4F4F),
                  ),
                ),
                if (userText.isNotEmpty)
                  Text(
                    userText,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4F4F4F),
                    ),
                    softWrap: true,
                  ),
                if (remainingUsers > 0)
                  Text(
                    '... +$remainingUsers',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4F4F4F),
                    ),
                  ),
                if (totalRemaining > 0)
                  GestureDetector(
                    onTap: () => onViewMoreTap?.call(reaction.reactionType),
                    child: Text(
                      '... +$totalRemaining人',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4F4F4F),
                        //decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
