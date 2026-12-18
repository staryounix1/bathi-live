import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';

class RevokeMsgItem extends StatelessWidget {
  final MessageModel msg;

  /// 撤回者名称
  final String? operatedUserName;

  /// 被撤回者名称
  final String? senderUserName;

  /// 点击撤回者
  final ValueChanged<String>? onTapUser;

  /// 点击被撤回者
  final ValueChanged<String>? onTapTargetUser;

  /// 点击重新编辑（仅文本消息）
  final ValueChanged<String>? onReEditText;

  const RevokeMsgItem({
    super.key,
    required this.msg,
    this.operatedUserName,
    this.senderUserName,
    this.onTapUser,
    this.onTapTargetUser,
    this.onReEditText,
  });

  @override
  Widget build(BuildContext context) {
    final revokeMsg = msg.zimMessage as ZIMRevokeMessage;

    final isSelfRevoke = (revokeMsg.operatedUserID == revokeMsg.senderUserID);
    final isTextMsg = revokeMsg.originalMessageType == ZIMMessageType.text;
    final isMe =
        revokeMsg.operatedUserID == UserModel.shared().userInfo?.userID;

    /// 富文本内容
    final InlineSpan tipsSpan = isSelfRevoke
        ? _buildSelfRevoke(revokeMsg, isTextMsg)
        : _buildOtherRevoke(revokeMsg);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              tipsSpan,
              if (isMe && isTextMsg) ...[
                const TextSpan(text: "  "),
                _buildReEditButton(revokeMsg.originalTextMessageContent),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // =======================================================
  // 自己撤回自己的消息：“我 撤回了一条消息”
  // =======================================================
  InlineSpan _buildSelfRevoke(ZIMRevokeMessage revokeMsg, bool isTextMsg) {
    final msgTypeName = _getMessageTypeName(revokeMsg.originalMessageType);
    return TextSpan(
      children: [
        _buildUserNameSpan(
          operatedUserName ?? revokeMsg.operatedUserID,
          onTapUser,
        ),
        TextSpan(
          text: " 撤回了一条$msgTypeName",
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
      ],
    );
  }

  // =================================================================
  // 管理员撤回他人消息：“管理员 撤回了 小明 的一条消息”
  // =================================================================
  InlineSpan _buildOtherRevoke(ZIMRevokeMessage revokeMsg) {
    final msgTypeName = _getMessageTypeName(revokeMsg.originalMessageType);
    return TextSpan(
      children: [
        _buildUserNameSpan(
          operatedUserName ?? revokeMsg.operatedUserID,
          onTapUser,
        ),
        const TextSpan(
          text: " 撤回了 ",
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        _buildUserNameSpan(
          senderUserName ?? revokeMsg.senderUserID,
          onTapTargetUser,
        ),
        TextSpan(
          text: " 的一条$msgTypeName",
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
      ],
    );
  }

  // =============================
  // 用户名富文本（蓝色 + 可点击）
  // =============================
  TextSpan _buildUserNameSpan(String name, ValueChanged<String>? callback) {
    return TextSpan(
      text: name,
      style: const TextStyle(
        fontSize: 13,
        color: Colors.blue,
        fontWeight: FontWeight.w600,
      ),
      recognizer: TapGestureRecognizer()
        ..onTap = () {
          if (callback != null) callback(name);
        },
    );
  }

  // =============================
  // “重新编辑”按钮（蓝色文字）
  // =============================
  TextSpan _buildReEditButton(String originalContent) {
    return TextSpan(
      text: "重新编辑",
      style: const TextStyle(
        fontSize: 13,
        color: Colors.blue,
        fontWeight: FontWeight.w500,
        decoration: TextDecoration.underline,
        decorationColor: Colors.blue,
      ),
      recognizer: TapGestureRecognizer()
        ..onTap = () {
          onReEditText?.call(originalContent);
        },
    );
  }

  String _getMessageTypeName(ZIMMessageType type) {
    switch (type) {
      case ZIMMessageType.text:
        return "文本消息";
      case ZIMMessageType.image:
        return "图片消息";
      case ZIMMessageType.video:
        return "视频消息";
      case ZIMMessageType.audio:
        return "音频消息";
      case ZIMMessageType.file:
        return "文件消息";
      case ZIMMessageType.custom:
        return "自定义消息";
      case ZIMMessageType.multiple:
        return "组合消息";
      case ZIMMessageType.combine:
        return "合并消息";
      default:
        return "未知消息";
    }
  }
}
