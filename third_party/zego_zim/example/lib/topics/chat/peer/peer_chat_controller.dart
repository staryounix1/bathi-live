import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/topics/items/msg_items/msg_converter.dart';
import 'package:zego_zim_example/topics/items/msg_items/msg_wrapper.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';

import '../../items/msg_items/send_items/send_text_msg_cell.dart';

class PeerChatController {
  final String conversationID;
  final String conversationName;
  final String conversationAvatar;
  final String selfUserID;

  List<ZIMMessage> messageList = [];
  List<Widget> messageWidgetList = [];
  bool queryHistoryComplete = false;

  PeerChatController({
    required this.conversationID,
    required this.selfUserID,
    required this.conversationName,
    required this.conversationAvatar,
  });

  /// 发送文本消息
  Future<void> sendTextMessage(String text, VoidCallback refreshUI) async {
    ZIMTextMessage textMessage = ZIMTextMessage(message: text);
    textMessage.senderUserID = selfUserID;

    messageList.add(textMessage);
    messageWidgetList.add(
      MsgConverter.cnvMessageToWidget([
        MsgWrapper(
          message: textMessage,
          avatar: UserModel.shared().userInfo!.userAvatarUrl,
          name: UserModel.shared().userInfo!.userName,
        ),
      ]).first,
    );
    refreshUI();

    try {
      ZIMMessageSentResult result = await ZIM.getInstance()!.sendMessage(
            textMessage,
            conversationID,
            ZIMConversationType.peer,
            ZIMMessageSendConfig(),
            ZIMMessageSendNotification(onMessageAttached: (_) {}),
          );

      int index = messageList.lastIndexWhere((m) => m == textMessage);
      messageList[index] = result.message;
      messageWidgetList[index] = MsgConverter.cnvMessageToWidget([
        MsgWrapper(
          message: result.message,
          avatar: UserModel.shared().userInfo!.userAvatarUrl,
          name: UserModel.shared().userInfo!.userName,
        ),
      ]).first;
      refreshUI();
    } on PlatformException catch (e) {
      log('send error, code: ${e.code}, msg: ${e.message}');
      int index = messageList.lastIndexWhere((m) => m == textMessage);
      messageList[index].sentStatus = ZIMMessageSentStatus.failed;
      messageWidgetList[index] = MsgConverter.cnvMessageToWidget([
        MsgWrapper(
          message: messageList[index],
          avatar: UserModel.shared().userInfo!.userAvatarUrl,
          name: UserModel.shared().userInfo!.userName,
        ),
      ]).first;
      refreshUI();
    }
  }

  /// 查询历史消息
  Future<void> queryMoreHistoryMessage(VoidCallback refreshUI) async {
    if (queryHistoryComplete) return;

    ZIMMessageQueryConfig queryConfig = ZIMMessageQueryConfig()
      ..count = 20
      ..reverse = true
      ..nextMessage = messageList.isNotEmpty ? messageList.first : null;

    try {
      ZIMMessageQueriedResult result =
          await ZIM.getInstance()!.queryHistoryMessage(
                conversationID,
                ZIMConversationType.peer,
                queryConfig,
              );

      if (result.messageList.length < 20) {
        queryHistoryComplete = true;
      }
      List<MsgWrapper> wrappers = [];
      for (ZIMMessage message in result.messageList) {
        if (message.direction == ZIMMessageDirection.send) {
          wrappers.add(
            MsgWrapper(
              name: UserModel.shared().userInfo!.userName,
              avatar: UserModel.shared().userInfo!.userAvatarUrl,
              message: message,
            ),
          );
        } else {
          wrappers.add(
            MsgWrapper(
              name: conversationName,
              avatar: conversationAvatar,
              message: message,
            ),
          );
        }
      }
      // 转 Widget
      List<Widget> oldWidgets = MsgConverter.cnvMessageToWidget(wrappers);

      messageList = [...result.messageList, ...messageList];
      messageWidgetList = [...oldWidgets, ...messageWidgetList];
      refreshUI();
    } on PlatformException catch (_) {}
  }

  /// 注册 ZIM 事件
  void registerZIMEvent(VoidCallback refreshUI) {
    /*ZIMEventHandler.onReceivePeerMessage = (zim, msgs, fromUserID) {
      if (fromUserID != conversationID) return;

      messageList.addAll(msgs);
      List<MsgWrapper> wrappers = [];
      for (ZIMMessage message in msgs) {
        if (message.direction == ZIMMessageDirection.send) {
          wrappers.add(
            MsgWrapper(
              name: UserModel.shared().userInfo!.userName,
              avatar: UserModel.shared().userInfo!.userAvatarUrl,
              message: message,
            ),
          );
        } else {
          wrappers.add(
            MsgWrapper(
              name: conversationName,
              avatar: conversationAvatar,
              message: message,
            ),
          );
        }
      }
      List<Widget> newWidgets = MsgConverter.cnvMessageToWidget(wrappers);
      messageWidgetList.addAll(newWidgets);

      refreshUI();
    };*/
  }

  void unregisterZIMEvent() {
    //ZIMEventHandler.onReceivePeerMessage = null;
  }

  /// 清空未读消息
  void clearUnread() {
    ZIM.getInstance()!.clearConversationUnreadMessageCount(
          conversationID,
          ZIMConversationType.peer,
        );
  }
}
