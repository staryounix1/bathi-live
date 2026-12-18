import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/view_models/message/message_list_view_model.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/common_alert_dialog.dart';

/// 删除消息弹窗，三种删除范围分别对应 ZIMMessageDeleteConfig 的不同组合。
/// 单条删除（消息气泡长按菜单）与批量删除（多选栏）共用该弹窗。
///
/// - [messageList] 待删除的消息，批量删除时按 orderKey 排好序传入即可
/// - [onDeleted] 删除成功后的回调，多选场景用于退出多选模式
void showDeleteMessagesDialog(
  BuildContext context,
  MessageListViewModel vm,
  List<ZIMMessage> messageList, {
  VoidCallback? onDeleted,
}) {
  if (messageList.isEmpty) return;

  void delete(ZIMMessageDeleteConfig config) {
    vm
        .deleteMessages(messageList, config)
        .then((_) => onDeleted?.call())
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  CommonAlert.show(
    context,
    title: '删除消息',
    message: '共 ${messageList.length} 条消息，请选择删除范围',
    actions: [
      CommonAlertAction(
        text: '仅本地删除该消息',
        onTap: () async {
          delete(
            ZIMMessageDeleteConfig(
              isAlsoDeleteServerMessage: false,
              isAlsoDeleteForEveryone: false,
            ),
          );
        },
      ),
      CommonAlertAction(
        text: '为自己删除该消息',
        onTap: () async {
          delete(
            ZIMMessageDeleteConfig(
              isAlsoDeleteServerMessage: true,
              isAlsoDeleteForEveryone: false,
            ),
          );
        },
      ),
      CommonAlertAction(
        text: '为所有人删除该消息',
        isDestructive: true,
        onTap: () async {
          delete(
            ZIMMessageDeleteConfig(
              isAlsoDeleteServerMessage: true,
              isAlsoDeleteForEveryone: true,
            ),
          );
        },
      ),
      const CommonAlertAction(text: '取消'),
    ],
  );
}
