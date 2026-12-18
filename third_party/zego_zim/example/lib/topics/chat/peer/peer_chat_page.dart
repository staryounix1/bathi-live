import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/topics/chat/peer/peer_chat_controller.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';

import '../../items/msg_items/msg_bottom_box/msg_normal_bottom_box.dart';
import '../../items/msg_items/msg_list.dart';

class PeerChatPage extends StatefulWidget {
  PeerChatPage({
    required this.conversationID,
    required this.conversationName,
    required this.conversationAvatar,
  }) {
    ZIM.getInstance()!.clearConversationUnreadMessageCount(
          conversationID,
          ZIMConversationType.peer,
        );
    clearUnReadMessage();
  }
  String conversationID;
  String conversationName;
  String conversationAvatar;
  double sendTextFieldBottomMargin = 40;
  bool emojiShowing = false;
  double progress = 0.0;

  bool queryHistoryMsgComplete = false;

  clearUnReadMessage() {
    ZIM.getInstance()!.clearConversationUnreadMessageCount(
          conversationID,
          ZIMConversationType.peer,
        );
  }

  @override
  State<StatefulWidget> createState() => _PeerChatPageState();
}

class _PeerChatPageState extends State<PeerChatPage> {
  late PeerChatController controller;
  late final MsgNormalBottomBoxController bottomBoxcontroller;
  @override
  void initState() {
    super.initState();
    bottomBoxcontroller = MsgNormalBottomBoxController();
    // 外部收起键盘或面板的统一回调
    controller = PeerChatController(
      conversationID: widget.conversationID,
      selfUserID: UserModel.shared().userInfo!.userID,
      conversationName: widget.conversationName,
      conversationAvatar: widget.conversationAvatar,
    );

    controller.registerZIMEvent(() => setState(() {}));

    if (controller.messageList.isEmpty) {
      controller.queryMoreHistoryMessage(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    controller.unregisterZIMEvent();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.conversationName == ""
              ? widget.conversationID
              : widget.conversationName,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: (() {
                setState(() {
                  FocusScope.of(context).unfocus();
                  bottomBoxcontroller.collapseAll();
                });
              }),
              child: Container(
                color: Colors.grey[100],
                alignment: Alignment.topCenter,
                child: MsgList(
                  controller.messageWidgetList,
                  loadMoreHistoryMsg: () {
                    controller.queryMoreHistoryMessage(() => setState(() {}));
                  },
                ),
              ),
            ),
          ),
          MsgNormalBottomBox(
            controller: bottomBoxcontroller,
            onSendText: (msg) {
              controller.sendTextMessage(msg, () => setState(() {}));
            },
            onCameraPressed: (msg) {},
            onImagePressed: (msg) {},
            onVideoPressed: (msg) {},
          ),
        ],
      ),
    );
  }
}
