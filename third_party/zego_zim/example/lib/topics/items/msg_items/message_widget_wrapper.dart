import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import '../avatar_items/user_avatar_item.dart';
import 'package:intl/intl.dart';

typedef MessageActionCallback = void Function(ZIMMessage message);

class MessageWrapperWidget extends StatelessWidget {
  final Widget child;
  final ZIMMessage message;
  final String? avatarUrl; // 外部传入头像
  final String? userName; // 外部传入用户名
  final void Function(ZIMMessage)? onDelete;
  final void Function(ZIMMessage)? onRevoke;
  final void Function(ZIMMessage)? onMutipleChoice;

  final bool isMultiSelectMode;
  final bool isSelected;
  final void Function(bool)? onSelectedChanged;

  final bool showTime; // 新增字段：是否展示时间

  MessageWrapperWidget({
    required this.child,
    required this.message,
    this.avatarUrl,
    this.userName,
    this.onDelete,
    this.onRevoke,
    this.onMutipleChoice,
    this.isMultiSelectMode = false,
    this.isSelected = false,
    this.onSelectedChanged,
    this.showTime = false, // 默认不显示
    Key? key,
  }) : super(key: key);

  String formatChatTime(int timestamp) {
    final msgTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();

    final msgDate = DateTime(msgTime.year, msgTime.month, msgTime.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(msgDate).inDays;

    if (diff == 0) {
      // 今天
      return DateFormat('HH:mm').format(msgTime);
    } else if (diff == 1) {
      // 昨天
      return '昨天 ${DateFormat('HH:mm').format(msgTime)}';
    } else if (diff < 365) {
      // 今年
      return DateFormat('MM-dd HH:mm').format(msgTime);
    } else {
      // 往年
      return DateFormat('yyyy-MM-dd HH:mm').format(msgTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSent = message.direction == ZIMMessageDirection.send;

    List<Widget> columnChildren = [];

    // 先添加时间文本，如果 showTime 为 true
    if (showTime) {
      columnChildren.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              formatChatTime(message.timestamp),
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ),
      );
    }

    // 消息行
    List<Widget> rowChildren = [
      Expanded(
        child: Column(
          crossAxisAlignment:
              isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment:
                  isSent ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: isSent
                  ? [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              userName ?? message.senderUserID,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            child,
                          ],
                        ),
                      ),
                      SizedBox(width: 8),
                      UserAvatarItem(seed: avatarUrl, size: 40),
                      SizedBox(width: 8),
                    ]
                  : [
                      SizedBox(width: 8),
                      UserAvatarItem(seed: avatarUrl, size: 40),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName ?? message.senderUserID,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            child,
                          ],
                        ),
                      ),
                    ],
            ),
          ],
        ),
      ),
    ];

    if (isSent) {
      rowChildren = rowChildren.reversed.toList();
    }

    columnChildren.add(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isMultiSelectMode)
            Checkbox(
              value: isSelected,
              onChanged: (value) {
                if (onSelectedChanged != null && value != null) {
                  onSelectedChanged!(value);
                }
              },
            ),
          ...rowChildren,
        ],
      ),
    );

    return Container(
      margin: EdgeInsets.fromLTRB(5, 10, 5, 25),
      child: GestureDetector(
        onLongPressStart: (details) =>
            _showMenu(context, details.globalPosition),
        child: Column(children: columnChildren),
      ),
    );
  }

  void _showMenu(BuildContext context, Offset position) async {
    final screenSize = MediaQuery.of(context).size;

    final result = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        screenSize.width - position.dx,
        0,
      ),
      items: const [
        PopupMenuItem(value: 'revoke', child: Text('撤回')),
        PopupMenuItem(value: 'delete', child: Text('删除')),
        PopupMenuItem(value: 'multiple choice', child: Text('多选')),
      ],
    );

    if (result == 'revoke' && onRevoke != null) {
      onRevoke!(message);
    } else if (result == 'delete' && onDelete != null) {
      onDelete!(message);
    } else if (result == 'multiple choice' && onMutipleChoice != null) {
      onMutipleChoice!(message);
    }
  }
}
