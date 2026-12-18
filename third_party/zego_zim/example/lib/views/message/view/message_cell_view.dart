import 'package:flutter/material.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/topics/items/avatar_items/user_avatar_item.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';
import 'package:zego_zim_example/views/message/item/combine_msg_item.dart';
import 'package:zego_zim_example/views/message/item/custom_msg_item.dart';
import 'package:zego_zim_example/views/message/item/text_msg_item.dart';
import 'package:zego_zim_example/views/message/item/image_msg_item.dart';
import 'package:zego_zim_example/views/message/item/file_msg_item.dart';
import 'package:zego_zim_example/views/message/item/tips_msg_item.dart';
import 'package:zego_zim_example/views/message/item/video_msg_item.dart';
import 'package:zego_zim_example/views/message/item/audio_msg_item.dart';
import 'package:zego_zim_example/views/message/item/revoke_msg_item.dart';
import 'package:zego_zim_example/views/message/item/msg_reaction_item.dart';
import 'package:zego_zim_example/views/message/item/multiple_msg_item.dart';
import 'package:zego_zim_example/views/message/item/replied_msg_item.dart';
import 'package:zego_zim_example/views/message/view/message_action_menu.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class MessageCellView extends ConsumerStatefulWidget {
  final double availableWidth;
  final MessageKey messageKey;
  final Map<String, UserInfoModel>? userInfos;
  final bool isMultiSelectMode;
  final ValueChanged<bool>? onSelectedChanged;
  final ValueChanged<MessageModel>? onResend;
  final ValueChanged<String>? onReEditText;
  final ValueChanged<MessageModel>? onCancelSend;
  final ValueChanged<MessageModel>? onRevoked;
  final ValueChanged<MessageModel>? onDeleted;
  final void Function(MessageModel, Offset position)? onReactMsg;
  final void Function(MessageModel)? onDeleteAllReactions;
  final void Function(MessageModel)? onQueryAllReactionsList;
  final void Function(MessageModel msg, String reaction)? onClickedReaction;
  final void Function(MessageModel msg, String reaction)?
      onClickedQueryMoreReaction;
  final ValueChanged<MessageModel>? onEditMsg;
  final void Function(MessageModel, String text)? onSaveEditedContent;
  final ValueChanged<MessageModel>? onCancelledEditing;
  final ValueChanged<MessageModel>? onTapEditAtUsers;
  final void Function(MessageModel, ZIMMediaFileType)? onDownloadFile;

  /// 图文混排消息下载某一段图片，第三个参数是 messageInfoList 下标
  final void Function(MessageModel, ZIMMediaFileType, int)?
  onDownloadMultipleFile;

  /// 长按菜单里选择了「回复消息」
  final ValueChanged<MessageModel>? onReplyMsg;

  /// 点击了气泡上方的源消息概要条 / 气泡下方的「N 条回复」
  final ValueChanged<MessageModel>? onShowRepliedList;

  /// 长按菜单里选择了「置顶消息」/「取消置顶」
  final void Function(MessageModel msg, bool isPinned)? onPinMsg;

  /// 「回到原文」跳转过来时短暂高亮这条消息
  final bool isHighlighted;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
      onGetUsersInfoForCombineMsg;

  const MessageCellView({
    super.key,
    required this.messageKey,
    required this.availableWidth,
    this.userInfos,
    this.isMultiSelectMode = false,
    this.onSelectedChanged,
    this.onResend,
    this.onReEditText,
    this.onCancelSend,
    this.onRevoked,
    this.onDeleted,
    this.onReactMsg,
    this.onDeleteAllReactions,
    this.onQueryAllReactionsList,
    this.onClickedReaction,
    this.onClickedQueryMoreReaction,
    this.onEditMsg,
    this.onSaveEditedContent,
    this.onCancelledEditing,
    this.onTapEditAtUsers,
    this.onDownloadFile,
    this.onDownloadMultipleFile,
    this.onReplyMsg,
    this.onShowRepliedList,
    this.onPinMsg,
    this.isHighlighted = false,
    this.onGetUsersInfoForCombineMsg,
  });

  @override
  ConsumerState<MessageCellView> createState() => _MessageCellViewState();
}

class _MessageCellViewState extends ConsumerState<MessageCellView> {
  bool _hoveringCancel = false;
  bool _isSelected = false;
  bool _isEditMode = false;

  final double _kAvatarSize = 32; // 头像尺寸
  final double _kAvatarOuterPadding = 8; // 头像外边距
  final double _kStatusIconWidth = 18; // 状态图标列宽度（全局最左）
  final double _kStatusIconGap = 4; // 状态图标与气泡区域之间的间距

  bool _isHoveringBubble = false; // 是否 hover 在当前气泡上

  @override
  Widget build(BuildContext context) {
    final isMultiSelectMode = ref.watch(messageMultiSelectModeProvider);
    final currentEditMsgKey = ref.watch(messageEnableEditModeProvider);

    _isEditMode = currentEditMsgKey == widget.messageKey;

    final msg = ref.watch(messageVMProvider(widget.messageKey));

    final messageBody = msg.type == MessageType.revoke ||
            msg.type == MessageType.tips ||
            msg.type == MessageType.unknown
        ? _buildNotificationMessage(msg)
        : _buildNormalMessage(msg);

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      color: widget.isHighlighted
          ? const Color(0x332563EB)
          : Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [messageBody],
      ),
    );

    if (!isMultiSelectMode) {
      _isSelected = false;
    }

    final isSelected = _isSelected;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(left: isMultiSelectMode ? 28 : 0),
          child: GestureDetector(
            onLongPressStart:
                (details) => _showPopupMenu(context, msg, details.globalPosition),
            // 菜单已经改成按手指 / 鼠标位置锚定，桌面端顺手支持右键唤起
            onSecondaryTapDown:
                (details) => _showPopupMenu(context, msg, details.globalPosition),
            child: content,
          ),
        ),
        if (isMultiSelectMode)
          Positioned(
            left: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () {
                _handleCheckboxSelected(msg);
              },
              child: Padding(
                padding: const EdgeInsets.only(left: 6.0),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? Colors.blue : Colors.grey,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// 统一布局：
  /// - 接收方：avatar 在左，bubble 在右，reactions 左对齐
  /// - 发送方：布局为 [statusIcon][gap][bubble][avatar]，整体靠右
  ///   · statusIcon 独立一列、固定宽度、贴合 bubble 左侧且垂直贴底
  ///   · 是否展示 icon 都不改变 bubble 的位置/宽度
  Widget _buildNormalMessage(MessageModel msg) {
    final isSelf = msg.zimMessage.direction == ZIMMessageDirection.send;
    final senderUserName =
        widget.userInfos?[msg.zimMessage.senderUserID]?.userName ?? '';
    final senderUserAvatarUrl =
        widget.userInfos?[msg.zimMessage.senderUserID]?.userAvatarUrl ?? '';

    // 计算气泡最大宽度：
    //  从 availableWidth 中扣掉：头像宽度、头像外边距、statusIcon 宽度、gap 和一点安全边距
    double baseWidth = widget.availableWidth -
        _kAvatarSize -
        _kAvatarOuterPadding * 2 -
        _kStatusIconWidth -
        _kStatusIconGap -
        16; // safety

    if (baseWidth < 80) baseWidth = 80;

    final avatarWidget = SVGNetworkAvatar(
      avatarUrl: senderUserAvatarUrl,
      displayName: senderUserName,
      type: AvatarType.user,
    );

    final reactions = msg.zimMessage.reactions;
    final hasReactions = reactions.isNotEmpty;
    final destructTimeLabel = _buildDestructTimeLabel(msg);
    // 这条消息本身是一条回复 → 气泡上方压一条源消息概要
    final repliedSourceItem = _buildRepliedSourceItem(msg, baseWidth, isSelf);
    // 这条消息被别人回复过 → 气泡下方挂一个「N 条回复」入口
    final repliedCountItem = _buildRepliedCountItem(msg, isSelf);
    // 这条消息当前被置顶 → 气泡上方挂一个图钉标记
    final pinnedItem = _buildPinnedIndicator(msg);

    // 气泡本体（带 hover）
    final bubble = _buildBubbleWithHover(
      context: context,
      msg: msg,
      maxWidth: baseWidth,
      child: _buildMessageContent(msg, baseWidth),
    );

    // userName + time 行（hover 时显示时间）
    final usernameAndTimeRow = _buildUsernameAndTimeRow(
      isSelf: isSelf,
      msg: msg,
      userName: senderUserName,
    );

    /// ======================
    ///   👈 接收方（对端）
    /// ======================
    Widget _buildRecvCluster() {
      final messageColumn = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (usernameAndTimeRow != null)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 2),
              child: usernameAndTimeRow,
            ),
          if (repliedSourceItem != null) repliedSourceItem,
          // 对端消息气泡靠左，图钉挂在气泡外侧（右下）
          _buildBubbleWithPinned(bubble, pinnedItem, isSelf: false),
          if (destructTimeLabel != null)
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 3),
              child: destructTimeLabel,
            ),
          if (repliedCountItem != null) repliedCountItem,
          if (hasReactions) ...[
            const SizedBox(height: 4),
            MsgReactionView(
              reactions: reactions,
              userInfos: widget.userInfos,
              maxWidth: baseWidth,
              onEmojiTap: (reaction) {
                widget.onClickedReaction?.call(msg, reaction);
              },
              onViewMoreTap: (reaction) {
                widget.onClickedQueryMoreReaction?.call(msg, reaction);
              },
            ),
          ],
        ],
      );

      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _kAvatarOuterPadding),
            child: avatarWidget,
          ),
          Flexible(child: messageColumn),
        ],
      );
    }

    /// ======================
    ///   👉 发送方（自己）
    ///   布局： [statusIcon][gap][bubbleColumn][avatar]
    /// ======================
    Widget _buildSelfCluster(MessageModel msg) {
      final statusIcon = _buildStatusIconIfNeeded(msg);

      final reactions = msg.zimMessage.reactions;
      final hasReactions = reactions.isNotEmpty;

      final reactionView = hasReactions
          ? Align(
              alignment: Alignment.centerRight,
              child: MsgReactionView(
                reactions: reactions,
                userInfos: widget.userInfos,
                maxWidth: baseWidth,
                onEmojiTap: (reaction) {
                  widget.onClickedReaction?.call(msg, reaction);
                },
                onViewMoreTap: (reaction) {
                  widget.onClickedQueryMoreReaction?.call(msg, reaction);
                },
              ),
            )
          : const SizedBox.shrink();

      // ⭐ bubble + reaction 组合
      final bubbleColumn = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (usernameAndTimeRow != null)
            Padding(
              padding: const EdgeInsets.only(right: 4, bottom: 2),
              child: usernameAndTimeRow,
            ),
          if (repliedSourceItem != null) repliedSourceItem,
          // 自己发的消息气泡靠右，图钉挂在气泡外侧（左下）
          _buildBubbleWithPinned(bubble, pinnedItem, isSelf: true),
          if (destructTimeLabel != null)
            Padding(
              padding: const EdgeInsets.only(right: 4, top: 3),
              child: destructTimeLabel,
            ),
          if (repliedCountItem != null) repliedCountItem,
          if (hasReactions) ...[const SizedBox(height: 4), reactionView],
        ],
      );

      // ⭐ statusIcon 与 bubbleColumn 底对齐
      final bubbleAndStatus = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end, // ⭐ 仅这个小 row 底对齐
        children: [
          if (statusIcon != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: statusIcon,
            ),
          bubbleColumn,
        ],
      );

      return Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.end, // ⭐ 整体右对齐
        crossAxisAlignment: CrossAxisAlignment.start, // ⭐ 顶部对齐（头像不会下沉了）
        children: [
          // ⭐ 左侧是 bubble + statusIcon，不影响头像
          bubbleAndStatus,

          // ⭐ 右侧是头像，始终贴顶部
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _kAvatarOuterPadding),
            child: avatarWidget,
          ),
        ],
      );
    }

    // 根据是自己/对端选择不同 cluster
    final cluster = isSelf ? _buildSelfCluster(msg) : _buildRecvCluster();

    // 这里只返回 cluster 本身，不再在最左侧塞 statusColumn
    return cluster;
  }

  /// 把置顶标记挂到气泡的外侧下方：
  /// 自己发的消息气泡靠右，标记放左下；对端消息气泡靠左，标记放右下。
  /// 这样标记始终朝向聊天区中间的空白处，不会和头像、状态图标挤在一起。
  Widget _buildBubbleWithPinned(
    Widget bubble,
    Widget? pinnedItem, {
    required bool isSelf,
  }) {
    if (pinnedItem == null) return bubble;

    return Row(
      mainAxisSize: MainAxisSize.min,
      // 贴气泡底边，长气泡时标记也跟在下方，不会飘到顶部
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (isSelf) pinnedItem,
        // 气泡本身已经限了最大宽度，这里用 Flexible 兜住，
        // 免得加上标记之后超出可用宽度
        Flexible(child: bubble),
        if (!isSelf) pinnedItem,
      ],
    );
  }

  /// 气泡外侧的置顶标记：pinnedTime > 0 即表示这条消息当前处于置顶态。
  ///
  /// pinnedTime / pinnedUserID 都挂在 ZIMMessage 上，
  /// 无论是 queryHistoryMessage 拉回来的，还是 onMessagePinStatusChanged
  /// 推过来的，走的都是同一份字段，所以这里只认 pinnedTime。
  Widget? _buildPinnedIndicator(MessageModel msg) {
    if (msg.zimMessage.pinnedTime <= 0) return null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.rotate(
            angle: 0.7,
            child: const Icon(
              Icons.push_pin,
              size: 11,
              color: Color(0xFFD97706),
            ),
          ),
          const SizedBox(width: 2),
          const Text(
            '已置顶',
            style: TextStyle(fontSize: 11, color: Color(0xFFD97706)),
          ),
        ],
      ),
    );
  }

  /// 气泡上方的源消息概要条：仅当这条消息自身带有 repliedInfo（即它是一条回复）时出现。
  Widget? _buildRepliedSourceItem(
    MessageModel msg,
    double maxWidth,
    bool isSelf,
  ) {
    final repliedInfo = msg.zimMessage.repliedInfo;
    if (repliedInfo == null) return null;

    return RepliedSourceItem(
      repliedInfo: repliedInfo,
      maxWidth: maxWidth,
      isSelf: isSelf,
      senderDisplayName: widget.userInfos?[repliedInfo.senderUserID]?.userName,
      onTap: () => widget.onShowRepliedList?.call(msg),
    );
  }

  /// 气泡下方的「N 条回复」：依据源消息自身的 rootRepliedCount 展示。
  Widget? _buildRepliedCountItem(MessageModel msg, bool isSelf) {
    final count = msg.zimMessage.rootRepliedCount;
    if (count <= 0) return null;

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: RepliedCountItem(
        repliedCount: count,
        isSelf: isSelf,
        onTap: () => widget.onShowRepliedList?.call(msg),
      ),
    );
  }

  /// 包一层 hover 检测：PC 上 hover 显示时间；移动端忽略
  Widget _buildBubbleWithHover({
    required BuildContext context,
    required MessageModel msg,
    required double maxWidth,
    required Widget child,
  }) {
    final isSent = msg.zimMessage.direction == ZIMMessageDirection.send;

    return MouseRegion(
      onEnter: (_) {
        if (!isMobilePlatform) {
          setState(() {
            _isHoveringBubble = true;
          });
        }
      },
      onExit: (_) {
        if (!isMobilePlatform) {
          setState(() {
            _isHoveringBubble = false;
          });
        }
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: _bubbleWrapper(context, msg, child, isSent: isSent),
      ),
    );
  }

  /// userName + time 行：
  /// - 接收方：userName 左，time 右
  /// - 发送方：time 左，userName 右（贴头像）
  /// - 未 hover 时，只显示 userName（中性）
  Widget? _buildUsernameAndTimeRow({
    required bool isSelf,
    required MessageModel msg,
    required String userName,
  }) {
    if (userName.isEmpty && !_isHoveringBubble) {
      return null;
    }

    final timeStr = _formatMsgTime(msg);
    if (!_isHoveringBubble) {
      if (userName.isEmpty) return null;
      return Text(
        userName,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      );
    }

    final timeText = Text(
      timeStr,
      style: const TextStyle(fontSize: 11, color: Colors.grey),
    );
    final nameText = Text(
      userName,
      style: const TextStyle(fontSize: 12, color: Colors.grey),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment:
          isSelf ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: isSelf
          ? <Widget>[timeText, const SizedBox(width: 6), nameText]
          : <Widget>[nameText, const SizedBox(width: 6), timeText],
    );
  }

  String _formatMsgTime(MessageModel msg) {
    try {
      final ts = msg.zimMessage.timestamp; // ms
      final dt = DateTime.fromMillisecondsSinceEpoch(ts);
      return DateFormat('HH:mm').format(dt);
    } catch (_) {
      return '';
    }
  }

  Widget? _buildDestructTimeLabel(MessageModel msg) {
    final destructTime = msg.zimMessage.destructTime;
    if (destructTime <= 0) return null;

    // destructTime 是绝对时间戳。兼容部分平台/旧版本可能返回秒级值。
    final milliseconds =
        destructTime < 100000000000 ? destructTime * 1000 : destructTime;
    final expirationTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    final formattedTime = DateFormat(
      'yyyy-MM-dd HH:mm:ss',
    ).format(expirationTime);

    return Tooltip(
      message: 'destructTime: $destructTime',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 12, color: Color(0xFF64748B)),
          const SizedBox(width: 3),
          Text(
            '定时消息 · $formattedTime 到期',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  /// 状态列：
  /// - 只在发送方布局中使用
  /// - 固定宽度，不挤压 bubble
  /// - Column + mainAxisAlignment.end 实现垂直贴底
  Widget _buildStatusColumn(MessageModel msg) {
    final icon = _buildStatusIconIfNeeded(msg);

    return SizedBox(
      width: _kStatusIconWidth,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [icon ?? const SizedBox.shrink()],
      ),
    );
  }

  /// 气泡外观
  Widget _bubbleWrapper(
    BuildContext context,
    MessageModel msg,
    Widget child, {
    required bool isSent,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isSent ? const Color(0xFFE8F0FF) : Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: child,
    );
  }

  Widget _buildMessageContent(MessageModel msg, double maxContentWidth) {
    Widget content;
    switch (msg.type) {
      case MessageType.text:
        content = TextMsgItem(
          key: ValueKey(msg.zimMessage.localMessageID),
          msg: msg,
          isEditing: _isEditMode,
          onEditTextMsg: widget.onSaveEditedContent,
          onCancelEdit: widget.onCancelledEditing,
          onTapEditAtUsers: widget.onTapEditAtUsers,
        );
        break;
      case MessageType.custom:
        content = CustomMsgItem(
          msg: msg,
          isEditing: _isEditMode,
          onEditTextMsg: widget.onSaveEditedContent,
          onCancelEdit: widget.onCancelledEditing,
          onTapEditAtUsers: widget.onTapEditAtUsers,
        );
        break;
      case MessageType.image:
        content = ImageMsgItem(
          msg: msg,
          maxWidth: maxContentWidth,
          onNeedDownload: (msg, fileType) {
            widget.onDownloadFile?.call(msg, fileType);
          },
        );
        break;
      case MessageType.video:
        content = VideoMsgItem(msg: msg, maxWidth: maxContentWidth);
        break;
      case MessageType.audio:
        content = AudioMsgItem(msg: msg);
        break;
      case MessageType.file:
        content = FileMsgItem(
          msg: msg,
          maxWidth: maxContentWidth,
          onDownload: (msg) {
            widget.onDownloadFile?.call(msg, ZIMMediaFileType.originalFile);
          },
        );
        break;
      case MessageType.multiple:
        content = MultipleMsgItem(
          msg: msg,
          maxWidth: maxContentWidth,
          onNeedDownload: (msg, fileType, index) {
            widget.onDownloadMultipleFile?.call(msg, fileType, index);
          },
        );
        break;
      case MessageType.combine:
        content = CombineMsgItem(
          msg: msg,
          onGetUsersInfo: widget.onGetUsersInfoForCombineMsg,
        );
        break;
      default:
        content = const Text("不支持的消息类型");
    }
    return content;
  }

  Widget _buildNotificationMessage(MessageModel msg) {
    switch (msg.type) {
      case MessageType.revoke:
        final operatedUserName = widget
                .userInfos?[(msg.zimMessage as ZIMRevokeMessage).operatedUserID]
                ?.userName ??
            '';
        final senderUserName =
            widget.userInfos?[msg.zimMessage.senderUserID]?.userName ?? '';
        return RevokeMsgItem(
          msg: msg,
          operatedUserName: operatedUserName,
          senderUserName: senderUserName,
          onReEditText: widget.onReEditText,
        );
      case MessageType.tips:
        return TipsMsgItem(msg: msg);
      case MessageType.unknown:
      default:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              "暂不支持的消息类型",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        );
    }
  }

  Widget? _buildStatusIconIfNeeded(MessageModel msg) {
    final isSent = msg.zimMessage.direction == ZIMMessageDirection.send;
    if (!isSent) return null;

    Widget? statusIcon;
    final sentStatus = msg.zimMessage.sentStatus;
    final receiptStatus = msg.zimMessage.receiptStatus;

    if (sentStatus == ZIMMessageSentStatus.sending) {
      // Media sending progress and cancel
      if (_isMediaMessage(msg.zimMessage.type)) {
        final mediaMsg = msg.zimMessage as ZIMMediaMessage;
        final double progress = msg.currentUploadSize *
            1.0 /
            (mediaMsg.fileSize == 0 ? 1 : mediaMsg.fileSize);
        statusIcon = MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hoveringCancel = true),
          onExit: (_) => setState(() => _hoveringCancel = false),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 2,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              ),
              if (_hoveringCancel)
                GestureDetector(
                  onTap: () {
                    widget.onCancelSend?.call(msg);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
            ],
          ),
        );
      } else {
        statusIcon = const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
          ),
        );
      }
    } else if (sentStatus == ZIMMessageSentStatus.failed) {
      statusIcon = IconButton(
        icon: const Icon(Icons.error, color: Colors.red, size: 16),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        onPressed: () {
          widget.onResend?.call(msg);
        },
        tooltip: '重新发送',
      );
    } else if (receiptStatus != ZIMMessageReceiptStatus.none) {
      switch (receiptStatus) {
        case ZIMMessageReceiptStatus.delivered:
          statusIcon = const Tooltip(
            message: '消息已送达',
            child: Icon(Icons.done_all, color: Color(0xFF6B7280), size: 16),
          );
          break;
        case ZIMMessageReceiptStatus.done:
          statusIcon = const Tooltip(
            message: '消息已读',
            child: Icon(Icons.done_all, color: Color(0xFF2196F3), size: 16),
          );
          break;
        case ZIMMessageReceiptStatus.failed:
          statusIcon = const Tooltip(
            message: '消息回执失败',
            child: Icon(Icons.done, color: Color(0xFFEF4444), size: 16),
          );
          break;
        case ZIMMessageReceiptStatus.expired:
          statusIcon = const Tooltip(
            message: '消息回执已过期',
            child: Icon(Icons.done_all, color: Color(0xFFEF4444), size: 16),
          );
          break;
        case ZIMMessageReceiptStatus.unknown:
        case ZIMMessageReceiptStatus.processing:
          if (sentStatus == ZIMMessageSentStatus.success ||
              receiptStatus == ZIMMessageReceiptStatus.unknown) {
            statusIcon = const Tooltip(
              message: '消息已发送',
              child: Icon(Icons.done, color: Color(0xFF6B7280), size: 16),
            );
          }
          break;
        case ZIMMessageReceiptStatus.none:
          break;
      }
    }

    return statusIcon;
  }

  bool _isMediaMessage(ZIMMessageType type) {
    return type == ZIMMessageType.image ||
        type == ZIMMessageType.file ||
        type == ZIMMessageType.audio ||
        type == ZIMMessageType.video;
  }

  void _showPopupMenu(
    BuildContext context,
    MessageModel msg,
    Offset anchorPosition,
  ) async {
    final isPinned = msg.zimMessage.pinnedTime > 0;

    final result = await showMessageActionMenu(
      context: context,
      anchorPosition: anchorPosition,
      actions: [
        // 只有已经发送成功的普通消息才能被回复 / 置顶：撤回 / 提示类消息本身不是
        // 回复树的合法根节点，还在发送中的消息也还没有服务端 messageID
        if (_canOperateMessage(msg))
          const MessageAction(
            value: 'reply',
            icon: Icons.reply,
            label: '回复',
          ),
        if (_canOperateMessage(msg))
          MessageAction(
            value: 'pin',
            icon: isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            label: isPinned ? '取消置顶' : '置顶',
          ),
        const MessageAction(
          value: 'add_react',
          icon: Icons.add_reaction_outlined,
          label: '表态',
        ),
        const MessageAction(
          value: 'del_all_react',
          icon: Icons.mood_bad_outlined,
          label: '移除表态',
        ),
        const MessageAction(
          value: 'query_all_react_list',
          icon: Icons.groups_outlined,
          label: '表态列表',
        ),
        const MessageAction(
          value: 'edit',
          icon: Icons.edit_outlined,
          label: '编辑',
        ),
        const MessageAction(
          value: 'multi-select',
          icon: Icons.checklist_rtl,
          label: '多选',
        ),
        const MessageAction(
          value: 'revoke',
          icon: Icons.undo,
          label: '撤回',
        ),
        const MessageAction(
          value: 'delete',
          icon: Icons.delete_outline,
          label: '删除',
          isDestructive: true,
        ),
      ],
    );

    switch (result) {
      case 'reply':
        widget.onReplyMsg?.call(msg);
        break;
      case 'pin':
        widget.onPinMsg?.call(msg, !isPinned);
        break;
      case 'revoke':
        widget.onRevoked?.call(msg);
        break;
      case 'delete':
        widget.onDeleted?.call(msg);
        break;
      case 'add_react':
        widget.onReactMsg?.call(msg, anchorPosition);
        break;
      case 'del_all_react':
        widget.onDeleteAllReactions?.call(msg);
        break;
      case 'query_all_react_list':
        widget.onQueryAllReactionsList?.call(msg);
        break;
      case 'edit':
        widget.onEditMsg?.call(msg);
        break;
      case 'multi-select':
        ref.read(messageMultiSelectModeProvider.notifier).state = true;
        _handleCheckboxSelected(msg);
        break;
    }
  }

  /// 撤回 / 提示类消息不是回复和置顶的合法目标，
  /// 还在发送中的消息也还没拿到服务端 messageID，一律不给这两个入口
  bool _canOperateMessage(MessageModel msg) {
    if (msg.type == MessageType.revoke ||
        msg.type == MessageType.tips ||
        msg.type == MessageType.unknown) {
      return false;
    }
    return msg.zimMessage.sentStatus == ZIMMessageSentStatus.success;
  }

  void _handleCheckboxSelected(MessageModel msg) {
    final selectedMsgList = ref.read(messageSelectedMsgProvider.notifier);

    final oldSelected = _isSelected;
    setState(() {
      _isSelected = !_isSelected;
    });

    selectedMsgList.update((state) {
      final newSet = {...state};
      if (!oldSelected) {
        newSet.add(msg.zimMessage);
      } else {
        newSet.remove(msg.zimMessage);
      }
      return newSet;
    });
  }

  void _showEmojiReactionPopup(
    BuildContext context,
    Offset position,
    ValueChanged<String> onEmojiSelected,
  ) {
    // TODO: 实现 reaction 弹窗
  }

  bool get isMobilePlatform => Platform.isAndroid || Platform.isIOS;
}

ImageProvider<Object> _resolveImageProvider(String pathOrUrl) {
  if (pathOrUrl.startsWith('http')) {
    return NetworkImage(pathOrUrl);
  } else {
    return FileImage(File(pathOrUrl));
  }
}

/// Extracted image message widget builder with display path logic
Widget buildImageMessageWidget(
  BuildContext context,
  MessageModel msg,
  bool isSent,
) {
  final imageMsg = msg.zimMessage as ZIMImageMessage;

  String? displayPath;
  if ((imageMsg.fileLocalPath).isNotEmpty) {
    displayPath = imageMsg.fileLocalPath;
  } else if ((imageMsg.largeImageLocalPath).isNotEmpty) {
    displayPath = imageMsg.largeImageLocalPath;
  } else if ((imageMsg.thumbnailLocalPath).isNotEmpty) {
    displayPath = imageMsg.thumbnailLocalPath;
  }

  final imagePath = imageMsg.fileLocalPath.isNotEmpty
      ? imageMsg.fileLocalPath
      : imageMsg.largeImageLocalPath.isNotEmpty
          ? imageMsg.largeImageLocalPath
          : imageMsg.thumbnailLocalPath.isNotEmpty
              ? imageMsg.thumbnailLocalPath
              : imageMsg.thumbnailDownloadUrl;

  final imageProvider = _resolveImageProvider(imagePath);

  return ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 260),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image(image: imageProvider, fit: BoxFit.cover),
    ),
  );
}
