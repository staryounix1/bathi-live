import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:badges/badges.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';
import 'package:zego_zim_example/models/conversation/conversation_duration.dart';
import 'package:zego_zim_example/models/conversation/conversation_mark.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_view_model.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class ConversationListCell extends ConsumerStatefulWidget {
  final ConversationKey conversationKey;
  final bool? isDoNotDisturb;

  /// 本 cell 所属列表的 conv VM scope：[mainConversationVMScope] 为主会话列表，
  /// 否则为对应社群的频道列表（值即 communityID）。
  ///
  /// 同一个频道会话会同时出现在两个列表里，各自维护独立的 conv VM，靠这个值区分该读哪份。
  /// 它同时决定可用操作：主列表里频道会话就是一条普通会话，可以删除；
  /// 社群频道列表里删除频道会话没有意义。
  final String vmScope;

  bool get isInCommunityChannelList => vmScope != mainConversationVMScope;

  final Function(
    ConversationKey conversationKey,
    String action,
    bool isCurrentEnable,
  )?
  onToggleSlidableButton;
  final Future<void> Function(ConversationKey conversationKey)
  onDeleteConversation;
  final Future<void> Function(ConversationModel conversation)
  onMarkConversation;
  final Function(ConversationModel conversation) onTap;

  const ConversationListCell({
    required this.conversationKey,
    required this.onTap,
    required this.onToggleSlidableButton,
    required this.onDeleteConversation,
    required this.onMarkConversation,
    this.isDoNotDisturb,
    this.vmScope = mainConversationVMScope,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ConversationListCellState();
}

class _ConversationListCellState extends ConsumerState<ConversationListCell> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final conversation = ref.watch(
      conversationVMProvider(widget.conversationKey.inScope(widget.vmScope)),
    );
    // reaction summary
    final reactionView = _buildReactionSummary(conversation);
    // status icon for last message
    final statusIcon = _buildStatusIconForLastMsg(conversation);

    // 会话已不可用是终态，此时再提示禁言没有意义，两者互斥展示
    final isDisabled = conversation.isConversationDisabled;
    final isSelfMuted = !isDisabled && conversation.isSelfMuted;
    final markEmojis = conversationMarkEmojis(conversation.marks);
    final slidableActions = _getSlidableActions(conversation);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Slidable(
              key: Key(widget.conversationKey.toString()),
              endActionPane: ActionPane(
                motion: const DrawerMotion(),
                extentRatio:
                    (slidableActions.length * 0.2).clamp(0.25, 0.8).toDouble(),
                children: slidableActions,
              ),
              child: MouseRegion(
                onEnter: (_) => setState(() => _isHovered = true),
                onExit: (_) => setState(() => _isHovered = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTapDown: (_) => setState(() => _isPressed = true),
                  onTapUp: (_) => setState(() => _isPressed = false),
                  onTapCancel: () => setState(() => _isPressed = false),
                  onTap: () {
                    widget.onTap(conversation);
                  },
                  child: Container(
                    color:
                        _isPressed
                            ? Colors.grey[400] // 点击深灰
                            : _isHovered
                            ? Colors.grey[200] // 悬停浅灰
                            : conversation.isPinned
                            ? const Color(0xFFF0F3F7) // 更柔和的浅蓝灰底
                            : Colors.white, // 默认白色
                    height: markEmojis.isEmpty ? 64.0 : 78.0,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildAvatarArea(
                          conversation,
                          isDisabled: isDisabled,
                          markEmojis: markEmojis,
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            _getTitleValue(conversation),
                                            style: TextStyle(
                                              fontSize: 16.0,
                                              color:
                                                  isDisabled
                                                      ? const Color(0xFFa9a9a9)
                                                      : const Color(0xFF353535),
                                              fontWeight: FontWeight.normal,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (isDisabled) _buildDisabledTag(),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12.0),
                                    child: Text(
                                      _getTime(conversation),
                                      style: const TextStyle(
                                        fontSize: 12.0,
                                        color: Color(0xFFa9a9a9),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  if (reactionView != null) reactionView,
                                  if (reactionView != null)
                                    const SizedBox(width: 4),
                                  if (statusIcon != null) statusIcon,
                                  Expanded(
                                    child: Text(
                                      conversation.draft.isNotEmpty
                                          ? "[草稿]：${conversation.draft}"
                                          : _getLastMessageValue(conversation),
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        color:
                                            conversation.draft.isNotEmpty
                                                ? const Color(
                                                  0xFFE53935,
                                                ) // 红色草稿
                                                : const Color(
                                                  0xFFa9a9a9,
                                                ), // 默认灰色
                                        fontWeight:
                                            conversation.draft.isNotEmpty
                                                ? FontWeight.w500
                                                : FontWeight.normal,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 14,
                                    child:
                                        isSelfMuted
                                            ? _buildSelfMutedIcon(conversation)
                                            : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 14,
                                    child:
                                        conversation.isPinned
                                            ? const Icon(
                                              Icons.push_pin,
                                              size: 14,
                                              color: Colors.orange,
                                            )
                                            : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 14,
                                    child:
                                        conversation.notificationStatus ==
                                                ZIMConversationNotificationStatus
                                                    .doNotDisturb
                                            ? const Icon(
                                              Icons.notifications_off,
                                              size: 14,
                                              color: Colors.grey,
                                            )
                                            : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            /// ====== 外层最高层级 mention overlay（永远最顶层） ======
            if (conversation.mentionedInfoList.isNotEmpty)
              Positioned(
                bottom: 10,
                right: 12, // 与 icon 稍微错开，可以按你要求继续调
                child: _buildMentionOverlay(conversation),
              ),
          ],
        ),
      ],
    );
  }

  /// 会话已不可用（群解散 / 被踢 / 被封禁），是终态，用标签直接说明
  Widget _buildDisabledTag() {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: const Text(
        '已失效',
        style: TextStyle(fontSize: 11, color: Color(0xFF8C8C8C)),
      ),
    );
  }

  /// 自己被禁言：会话本身还可用，只做一个图标提示，具体到期时间放 tooltip
  Widget _buildSelfMutedIcon(ConversationModel conversation) {
    final expire = conversation.selfMutedExpireDate;
    final String tooltip;
    if (expire == null) {
      // selfMutedExpiredTime == -1
      tooltip = '你已被永久禁言';
    } else {
      final y = expire.year.toString().padLeft(4, '0');
      final m = expire.month.toString().padLeft(2, '0');
      final d = expire.day.toString().padLeft(2, '0');
      final hh = expire.hour.toString().padLeft(2, '0');
      final mm = expire.minute.toString().padLeft(2, '0');
      tooltip = '你已被禁言至 $y-$m-$d $hh:$mm';
    }

    return Tooltip(
      message: tooltip,
      child: const Icon(Icons.mic_off, size: 14, color: Color(0xFFE6A23C)),
    );
  }

  String _getTitleValue(ConversationModel conversation) {
    return conversation.conversationAlias.isNotEmpty
        ? conversation.conversationAlias
        : conversation.conversationName.isNotEmpty
        ? conversation.conversationName
        : conversation.conversationID;
  }

  String _getLastMessageValue(ConversationModel conversation) {
    final lastMessage = conversation.lastMessage;
    if (lastMessage == null) return '';

    final summary = MessageSummaryUtils.summaryOfMessage(
      lastMessage.zimMessage,
    );

    // 撤回和系统提示的文案本身就点明了是谁做的，再加一次发送者前缀会重复
    switch (lastMessage.type) {
      case MessageType.revoke:
      case MessageType.tips:
        return summary;
      default:
        return '${lastMessage.zimMessage.senderUserID}: $summary';
    }
  }

  String _getTime(ConversationModel conversation) {
    if (conversation.lastMessage == null) return '';
    final int timestamp =
        (conversation.lastMessage!.zimMessage.timestamp / 1000).round();
    final DateTime msgTime = DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
    );
    final DateTime now = DateTime.now();

    final Duration diff = now.difference(msgTime);

    if (diff.inDays == 0) {
      // 今天，显示 HH:mm
      return "${msgTime.hour.toString().padLeft(2, '0')}:${msgTime.minute.toString().padLeft(2, '0')}";
    } else if (diff.inDays < 7) {
      // 一周内，显示星期几
      const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
      return weekdays[msgTime.weekday - 1];
    } else if (msgTime.year == now.year) {
      // 一年内，显示 MM/dd HH:mm
      return "${msgTime.month.toString().padLeft(2, '0')}/${msgTime.day.toString().padLeft(2, '0')} ${msgTime.hour.toString().padLeft(2, '0')}:${msgTime.minute.toString().padLeft(2, '0')}";
    } else {
      // 上一年及以前，显示 yy/MM/dd HH:mm
      return "${msgTime.year % 100}/${msgTime.month.toString().padLeft(2, '0')}/${msgTime.day.toString().padLeft(2, '0')} ${msgTime.hour.toString().padLeft(2, '0')}:${msgTime.minute.toString().padLeft(2, '0')}";
    }
  }

  AvatarType _getAvatarShowType(ZIMConversationType convType) {
    switch (convType) {
      case ZIMConversationType.peer:
        return AvatarType.user;
      case ZIMConversationType.group:
        return AvatarType.group;
      case ZIMConversationType.communityChannel:
        return AvatarType.identicon;
      default:
        return AvatarType.user;
    }
  }

  Widget _getAvatar(ConversationModel conversation) {
    if (conversation.conversationAvatarUrl != "") {
      return SVGNetworkAvatar(
        avatarUrl: conversation.conversationAvatarUrl,
        displayName: conversation.conversationName,
        type: _getAvatarShowType(conversation.conversationType),
      );
    } else {
      switch (conversation.conversationType) {
        case ZIMConversationType.peer:
          return const Icon(Icons.person, size: 40);
        case ZIMConversationType.group:
        case ZIMConversationType.communityChannel:
          return const Icon(Icons.group, size: 40);
        case ZIMConversationType.room:
          return const Icon(Icons.home, size: 40);
        default:
          return const Icon(Icons.person, size: 40);
      }
    }
  }

  Widget _buildAvatarArea(
    ConversationModel conversation, {
    required bool isDisabled,
    required String markEmojis,
  }) {
    final avatar =
        isDisabled
            ? Opacity(opacity: 0.45, child: _getAvatar(conversation))
            : _getAvatar(conversation);
    return Container(
      width: 53,
      margin: const EdgeInsets.symmetric(horizontal: 9),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 45,
            width: 45,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Badge(
                    showBadge: conversation.unreadMessageCount > 0,
                    toAnimate: false,
                    position: BadgePosition.topEnd(top: -4, end: -4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    shape: BadgeShape.square,
                    borderRadius: BorderRadius.circular(999),
                    badgeColor:
                        (widget.isDoNotDisturb == true ||
                                conversation.notificationStatus ==
                                    ZIMConversationNotificationStatus
                                        .doNotDisturb)
                            ? Colors.grey
                            : const Color(0xFFFF4D4F),
                    badgeContent: Text(
                      conversation.unreadMessageCount > 999
                          ? '999+'
                          : conversation.unreadMessageCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: avatar,
                  ),
                ),
                if (conversation.messageDestructDuration > 0)
                  Positioned(
                    right: -7,
                    bottom: -4,
                    child: Tooltip(
                      message:
                          '消息将在 ${formatMessageDestructDuration(conversation.messageDestructDuration)} 后销毁',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 9,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            Text(
                              formatMessageDestructDuration(
                                conversation.messageDestructDuration,
                                compact: true,
                              ),
                              style: TextStyle(
                                fontSize: 8,
                                height: 1.1,
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (markEmojis.isNotEmpty) ...[
            const SizedBox(height: 3),
            SizedBox(
              width: 53,
              height: 13,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(markEmojis, style: const TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _getSlidableActions(ConversationModel conversation) {
    final notifySlidableAction = SlidableAction(
      onPressed: (_) {
        bool isNotify =
            conversation.notificationStatus ==
            ZIMConversationNotificationStatus.notify;
        widget.onToggleSlidableButton?.call(
          widget.conversationKey,
          'notify',
          isNotify,
        );
      },
      backgroundColor: Colors.grey,
      foregroundColor: Colors.white,
      icon:
          conversation.notificationStatus ==
                  ZIMConversationNotificationStatus.doNotDisturb
              ? Icons.notifications_off
              : Icons.notifications,
      label:
          conversation.notificationStatus ==
                  ZIMConversationNotificationStatus.doNotDisturb
              ? '取消免打扰'
              : '免打扰',
    );

    final pinSlidableAction = SlidableAction(
      onPressed: (_) {
        widget.onToggleSlidableButton?.call(
          widget.conversationKey,
          'pin',
          conversation.isPinned,
        );
      },
      backgroundColor: Colors.orange,
      foregroundColor: Colors.white,
      icon: conversation.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
      label: conversation.isPinned ? '取消置顶' : '置顶',
    );

    final markSlidableAction = SlidableAction(
      onPressed: (_) => widget.onMarkConversation(conversation),
      backgroundColor: const Color(0xFF2F6FED),
      foregroundColor: Colors.white,
      icon: Icons.emoji_emotions_outlined,
      label: '标记',
    );

    final deleteSlidableAction = SlidableAction(
      onPressed: (_) async {
        await widget.onDeleteConversation(widget.conversationKey);
      },
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      icon: Icons.delete,
      label: '删除',
    );

    if (conversation.conversationType == ZIMConversationType.communityChannel) {
      // 频道会话不支持置顶；删除只在主会话列表里给，社群页的频道列表不给
      return widget.isInCommunityChannelList
          ? [notifySlidableAction]
          : [notifySlidableAction, deleteSlidableAction];
    } else {
      return [
        markSlidableAction,
        pinSlidableAction,
        notifySlidableAction,
        deleteSlidableAction,
      ];
    }
  }

  /// 仿飞书的会话列表表态汇总展示
  Widget? _buildReactionSummary(ConversationModel conversation) {
    if (conversation.lastMessage == null) {
      return null;
    }

    final reactions = conversation.lastMessage!.zimMessage.reactions;
    if (reactions.isEmpty) {
      return null;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children:
          reactions.map((r) {
            final String reaction = r.reactionType;
            final int count = r.totalCount;

            return Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(reaction, style: const TextStyle(fontSize: 11)),
                  // totalCount == 1 → 不展示数字
                  if (count > 1) ...[
                    const SizedBox(width: 2),
                    Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8C8C8C),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget? _buildStatusIconForLastMsg(ConversationModel conversation) {
    final msg = conversation.lastMessage;
    if (msg == null) return null;

    final zim = msg.zimMessage;

    // 仅展示自己发的消息才需要送达状态
    if (zim.direction != ZIMMessageDirection.send) return null;

    Widget? icon;
    if (zim.sentStatus == ZIMMessageSentStatus.sending) {
      icon = const SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
        ),
      );
    } else if (zim.sentStatus == ZIMMessageSentStatus.failed) {
      icon = const Icon(Icons.error, color: Colors.red, size: 16);
    } else if (zim.sentStatus == ZIMMessageSentStatus.success &&
        zim.receiptStatus == ZIMMessageReceiptStatus.processing) {
      icon = const Icon(Icons.done_all, color: Colors.grey, size: 16);
    } else if (zim.sentStatus == ZIMMessageSentStatus.success &&
        zim.receiptStatus == ZIMMessageReceiptStatus.done) {
      icon = const Icon(Icons.done_all, color: Colors.green, size: 16);
    }

    if (icon == null) return null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: icon,
    );
  }

  Widget _buildMentionOverlay(ConversationModel conversation) {
    final mentions = conversation.mentionedInfoList;
    final count = mentions.length;

    final tooltipText = mentions
        .map((m) {
          final typeText =
              m.type == ZIMMessageMentionedType.mentionAll ? "@所有人" : "@你";
          return "来自：${m.fromUserID} · $typeText";
        })
        .join("\n");

    return Tooltip(
      message: tooltipText,
      padding: const EdgeInsets.all(8),
      textStyle: const TextStyle(fontSize: 13, color: Colors.white),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6E5),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFFFDFA3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.alternate_email,
              size: 14,
              color: Color(0xFFE6A23C),
            ),
            const SizedBox(width: 4),
            Text(
              "有人 @ 我 × $count",
              style: const TextStyle(fontSize: 12, color: Color(0xFFE6A23C)),
            ),
          ],
        ),
      ),
    );
  }
}
