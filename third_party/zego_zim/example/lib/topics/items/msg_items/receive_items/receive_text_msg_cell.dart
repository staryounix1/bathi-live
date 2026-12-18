import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/topics/items/msg_items/msg_wrapper.dart';

import '../bubble/text_bubble.dart';

class ReceiveTextMsgCell extends StatefulWidget {
  MsgWrapper wrapper;

  ReceiveTextMsgCell({required this.wrapper});

  @override
  State<StatefulWidget> createState() => _MyCellState();
}

class _MyCellState extends State<ReceiveTextMsgCell> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(0, 0, 5, 0),
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // SizedBox(
                //   height: 5,
                // ),
                TextBubble(
                  (widget.wrapper.message as ZIMTextMessage).message,
                  Colors.white,
                  Colors.black,
                  5,
                  5,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
