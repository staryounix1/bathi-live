import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';

import '../../chat/group/group_chat_page.dart';

class GroupListCell extends StatefulWidget {
  ZIMGroup zimGroup;
  GroupListCell({required this.zimGroup});
  @override
  State<StatefulWidget> createState() => _MyState();
}

class _MyState extends State<GroupListCell> {
  bool _isPressed = false;
  @override
  Widget build(BuildContext context) {
    // 选择显示文字：优先群名，否则显示群ID
    String displayText = widget.zimGroup.baseInfo!.groupName.isNotEmpty
        ? widget.zimGroup.baseInfo!.groupName
        : widget.zimGroup.baseInfo!.groupID;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: ((context) {
              return GroupChatPage(
                conversationID: widget.zimGroup.baseInfo!.groupID,
                conversationName: widget.zimGroup.baseInfo!.groupName,
              );
            }),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _isPressed ? Colors.grey[300] : Colors.white,
          border: Border(
            bottom: BorderSide(width: 0.5, color: Color(0xFFd9d9d9)),
          ),
        ),
        height: 64.0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center, // 垂直居中
          children: <Widget>[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 13.0),
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(width: 1, color: Colors.grey),
              ),
              child: Icon(Icons.group, size: 30),
            ),
            Expanded(
              child: Text(
                displayText,
                style: TextStyle(fontSize: 16.0, color: Color(0xFF353535)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
