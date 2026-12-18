import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:badges/badges.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/topics/items/avatar_items/user_avatar_item.dart';

import '../../chat/group/group_chat_page.dart';
import '../../chat/peer/peer_chat_page.dart';

class ConverListCell extends StatefulWidget {
  final ZIMConversation conversation;
  final Function(String conversationID)? onDelete;
  final Function(String conversationID, bool isPinned)? onTogglePin;
  final Function(String conversationID, bool isMarked)? onToggleMark;
  final Function(ZIMConversation conversation) onTap;

  ConverListCell(
    this.conversation, {
    this.onDelete,
    this.onTogglePin,
    this.onToggleMark,
    required this.onTap,
  });

  String getTitleValue() {
    return conversation.conversationName.isNotEmpty
        ? conversation.conversationName
        : conversation.conversationID;
  }

  String getLastMessageValue() {
    if (conversation.lastMessage == null) return '';
    switch (conversation.lastMessage!.type) {
      case ZIMMessageType.text:
        return (conversation.lastMessage as ZIMTextMessage).message;
      case ZIMMessageType.image:
        return "[图片]";
      case ZIMMessageType.video:
        return "[视频]";
      case ZIMMessageType.audio:
        return "[语音]";
      case ZIMMessageType.file:
        return "[文件]";
      default:
        return "[未知消息]";
    }
  }

  String getTime() {
    if (conversation.lastMessage == null) return '';
    final int timestamp = (conversation.lastMessage!.timestamp / 1000).round();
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

  Widget getAvatar() {
    if (conversation.conversationAvatarUrl != "") {
      return UserAvatarItem(seed: conversation.conversationAvatarUrl, size: 45);
    } else {
      switch (conversation.type) {
        case ZIMConversationType.peer:
          return Icon(Icons.person, size: 45);
        case ZIMConversationType.group:
          return Icon(Icons.people, size: 45);
        case ZIMConversationType.room:
          return Icon(Icons.home, size: 45);
        default:
          return Icon(Icons.person, size: 45);
      }
    }
  }

  bool get isShowBadge => conversation.unreadMessageCount > 0;

  @override
  State<StatefulWidget> createState() => _MyState();
}

class _MyState extends State<ConverListCell> {
  bool _isHovered = false;
  bool _isPressed = false;
  bool _isPinned = false;
  bool _isMuted = false;
  bool get _isDesktop =>
      kIsWeb || Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    if (_isPressed) {
      bgColor = Colors.grey[400]!; // 点击深灰
    } else if (_isHovered) {
      bgColor = Colors.grey[200]!; // 悬停浅灰
    } else {
      bgColor = Colors.white; // 默认
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Slidable(
          key: Key(widget.conversation.conversationID),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            children: [
              SlidableAction(
                onPressed: (_) {
                  setState(() => _isPinned = !_isPinned);
                  widget.onTogglePin?.call(
                    widget.conversation.conversationID,
                    _isPinned,
                  );
                },
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                icon: _isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                label: _isPinned ? '取消置顶' : '置顶',
              ),
              SlidableAction(
                onPressed: (_) {
                  setState(() => _isMuted = !_isMuted); // 切换免打扰
                },
                backgroundColor: Colors.grey,
                foregroundColor: Colors.white,
                icon: _isMuted ? Icons.notifications_off : Icons.notifications,
                label: _isMuted ? '取消免打扰' : '免打扰',
              ),
              SlidableAction(
                onPressed: (_) {
                  widget.onDelete?.call(widget.conversation.conversationID);
                  ZIMConversationDeleteConfig deleteConversationConfig =
                      ZIMConversationDeleteConfig();
                  deleteConversationConfig.isAlsoDeleteServerConversation =
                      true;
                  ZIM.getInstance()!.deleteConversation(
                        widget.conversation.conversationID,
                        widget.conversation.type,
                        deleteConversationConfig,
                      );
                },
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                icon: Icons.delete,
                label: '删除',
              ),
            ],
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
                widget.onTap(widget.conversation);
              },
              child: Container(
                color: _isPressed
                    ? Colors.grey[400] // 点击深灰
                    : _isHovered
                        ? Colors.grey[200] // 悬停浅灰
                        : Colors.white, // 默认白色
                height: 64.0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 13.0),
                      child: Badge(
                        showBadge: widget.isShowBadge,
                        toAnimate: false,
                        badgeContent: Text(
                          widget.conversation.unreadMessageCount.toString(),
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                              // borderRadius: BorderRadius.circular(10.0),
                              // border: Border.all(width: 1, color: Colors.grey),
                              ),
                          child: widget.getAvatar(),
                        ),
                      ),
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
                                child: Text(
                                  widget.getTitleValue(),
                                  style: TextStyle(
                                    fontSize: 16.0,
                                    color: Color(0xFF353535),
                                    fontWeight: FontWeight.normal,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 12.0),
                                child: Text(
                                  widget.getTime(),
                                  style: const TextStyle(
                                    fontSize: 12.0,
                                    color: Color(0xFFa9a9a9),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.getLastMessageValue(),
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    color: Color(0xFFa9a9a9),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 4),
                              SizedBox(
                                width: 14,
                                child: _isMuted
                                    ? Icon(
                                        Icons.notifications_off,
                                        size: 14,
                                        color: Colors.grey,
                                      )
                                    : SizedBox.shrink(),
                              ),
                              SizedBox(width: 12),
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
      ],
    );
  }
}
