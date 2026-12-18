import 'package:flutter/cupertino.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/topics/items/msg_items/receive_items/receive_image_msg_cell.dart';
import 'package:zego_zim_example/topics/items/msg_items/receive_items/receive_text_msg_cell.dart';
import 'package:zego_zim_example/topics/items/msg_items/receive_items/receive_video_msg_cell.dart';
import 'package:zego_zim_example/topics/items/msg_items/send_items/send_image_msg_cell.dart';
import 'package:zego_zim_example/topics/items/msg_items/send_items/send_text_msg_cell.dart';
import 'package:zego_zim_example/topics/items/msg_items/send_items/send_video_msg_cell.dart';
import 'package:zego_zim_example/topics/items/msg_items/uploading_progress_model.dart';

import '../../login/user_model.dart';
import 'message_widget_wrapper.dart';
import 'msg_wrapper.dart';

class MsgConverter {
  /// 判断是否展示时间
  /// thresholdSeconds: 时间差阈值，默认 5 分钟
  static bool shouldShowTime(
    ZIMMessage? lastMessage,
    ZIMMessage currentMessage, {
    int thresholdSeconds = 300,
  }) {
    if (lastMessage == null) return true; // 第一条消息显示时间
    int diff = (currentMessage.timestamp - lastMessage.timestamp).abs() ~/ 1000;
    return diff > thresholdSeconds;
  }

  static List<Widget> cnvMessageToWidget(
    List<MsgWrapper> messageList, {
    void Function(ZIMMessage)? onDelete,
    void Function(ZIMMessage)? onRevoke,
    void Function(ZIMMessage)? onMutipleChoice,
  }) {
    List<Widget> widgetList = [];

    // 先按 orderKey 从小到大排序（最早消息在前）
    List<MsgWrapper> sortedList = List.from(messageList)
      ..sort((a, b) => a.message.orderKey.compareTo(b.message.orderKey));

    ZIMMessage? lastMessage;

    List<Widget> tempList = [];

    for (MsgWrapper wrapper in sortedList) {
      var cell;
      switch (wrapper.message.type) {
        case ZIMMessageType.text:
          cell = (wrapper.message.senderUserID ==
                  UserModel.shared().userInfo!.userID)
              ? SendTextMsgCell(wrapper: wrapper)
              : ReceiveTextMsgCell(wrapper: wrapper);
          break;
        case ZIMMessageType.image:
          // cell = (wrapper.message.senderUserID == UserModel.shared().userInfo!.userID)
          //     ? SendImageMsgCell(message: message as ZIMImageMessage, uploadingprogressModel: null)
          //     : ReceiveImageMsgCell(message: message as ZIMImageMessage, downloadingProgress: null, downloadingProgressModel: null);
          break;
        case ZIMMessageType.video:
          // final videoMsg = message as ZIMVideoMessage;
          // if (videoMsg.fileLocalPath.isEmpty) {
          //   ZIM.getInstance()!.downloadMediaFile(
          //       videoMsg,
          //       ZIMMediaFileType.originalFile,
          //       ZIMMediaDownloadConfig(),
          //           (msg, currentFileSize, totalFileSize) {});
          // }
          // cell = (videoMsg.senderUserID == UserModel.shared().userInfo!.userID)
          //     ? SendVideoMsgCell(message: videoMsg, uploadingprogressModel: null)
          //     : ReceiveVideoMsgCell(message: videoMsg, downloadingProgressModel: null);
          break;
        case ZIMMessageType.revoke:
          // ZIMTextMessage textMessage = ZIMTextMessage(message: "");
          // textMessage.sentStatus = ZIMMessageSentStatus.success;
          // cell = (message.senderUserID == UserModel.shared().userInfo!.userID)
          //     ? SendTextMsgCell(message: textMessage)
          //     : ReceiveTextMsgCell(message: textMessage);
          break;
        default:
      }

      // 判断是否展示时间
      bool showTime = false;
      if (lastMessage == null) {
        showTime = true; // 第一条消息显示时间
      } else {
        final diff = wrapper.message.timestamp - lastMessage.timestamp;
        if (diff.abs() > 5 * 60 * 1000) {
          // 超过 5 分钟显示时间
          showTime = true;
        }
      }
      lastMessage = wrapper.message;

      tempList.add(
        MessageWrapperWidget(
          userName: wrapper.name,
          avatarUrl: wrapper.avatar,
          message: wrapper.message,
          onDelete: onDelete,
          onRevoke: onRevoke,
          onMutipleChoice: onMutipleChoice,
          showTime: showTime,
          child: cell,
        ),
      );
    }

    // 反转列表，使返回顺序仍为从大到小
    widgetList = tempList.reversed.toList();

    return tempList;
  }

  static ZIMMediaMessage mediaMessageFactory(
    String path,
    ZIMMessageType messageType,
  ) {
    ZIMMediaMessage mediaMessage;

    switch (messageType) {
      case ZIMMessageType.image:
        mediaMessage = ZIMImageMessage(path);
        break;
      case ZIMMessageType.video:
        mediaMessage = ZIMVideoMessage(path);
        break;
      case ZIMMessageType.audio:
        mediaMessage = ZIMAudioMessage(path);

        break;
      case ZIMMessageType.file:
        mediaMessage = ZIMFileMessage(path);
        break;
      default:
        {
          throw UnimplementedError();
        }
    }
    return mediaMessage;
  }

  static Widget sendMediaMessageCellFactory(
    ZIMMediaMessage message,
    UploadingprogressModel? uploadingprogressModel,
  ) {
    Widget cell;
    switch (message.type) {
      case ZIMMessageType.image:
        cell = SendImageMsgCell(
          message: message as ZIMImageMessage,
          uploadingprogressModel: uploadingprogressModel,
        );
        break;
      case ZIMMessageType.video:
        cell = SendVideoMsgCell(
          message: message as ZIMVideoMessage,
          uploadingprogressModel: uploadingprogressModel,
        );
        break;
      default:
        {
          throw UnimplementedError();
        }
    }
    return cell;
  }

  // static Widget receiveMediaMessageCellFactory(ZIMMediaMessage message) {

  // }
}
