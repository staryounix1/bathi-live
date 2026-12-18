import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/views/message/view/chat_input_bar.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

/// 🎨 通用自定义消息组件
/// 展示或编辑自定义类型消息（如礼物、红包、投票、游戏邀请等）
class CustomMsgItem extends StatefulWidget {
  final MessageModel msg;
  final bool isEditing;
  final void Function(MessageModel, String text)? onEditTextMsg;
  final ValueChanged<MessageModel>? onCancelEdit;
  final ValueChanged<MessageModel>? onTapEditAtUsers;

  const CustomMsgItem({
    super.key,
    required this.msg,
    required this.isEditing,
    this.onEditTextMsg,
    this.onCancelEdit,
    this.onTapEditAtUsers,
  });

  @override
  State<CustomMsgItem> createState() => _CustomMsgItemState();
}

class _CustomMsgItemState extends State<CustomMsgItem> {
  late final TextEditingController _editController;
  late final TextEditingController _editSubTypeController;
  late final TextEditingController _editSearchedContentController;

  @override
  void initState() {
    super.initState();
    final text = (widget.msg.zimMessage as ZIMCustomMessage).message;
    final subType = (widget.msg.zimMessage as ZIMCustomMessage).subType;
    final searchedContent =
        (widget.msg.zimMessage as ZIMCustomMessage).searchedContent;
    _editController = TextEditingController(text: text);
    _editSubTypeController = TextEditingController(text: subType.toString());
    _editSearchedContentController = TextEditingController(
      text: searchedContent,
    );
  }

  @override
  void dispose() {
    _editController.dispose();
    _editSubTypeController.dispose();
    _editSearchedContentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditing) {
      return _buildEditInputBar(context, widget.msg);
    } else {
      return _buildCustomMsgCard(context, widget.msg);
    }
  }

  /// ✅ 展示态：解析 JSON 并展示自定义消息卡片
  Widget _buildCustomMsgCard(BuildContext context, MessageModel msg) {
    final isSend = msg.zimMessage.direction == ZIMMessageDirection.send;
    final bubbleColor = isSend ? Colors.blue[50]! : Colors.grey[100]!;
    final customMsg = msg.zimMessage as ZIMCustomMessage;

    Map<String, dynamic>? data;
    try {
      data = jsonDecode(customMsg.message);
    } catch (e) {
      data = null;
    }

    if (data == null) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 18),
            const SizedBox(width: 6),
            const Text(
              "无法解析自定义消息",
              style: TextStyle(color: Colors.red, fontSize: 13),
            ),
          ],
        ),
      );
    }

    final type = data['type'] ?? 'unknown';
    final title = data['title'] ?? '自定义消息';
    final desc = data['desc'] ?? '';
    final icon = data['icon'];
    final button = data['button'];

    final color = _resolveCardColor(type);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.shade200, width: 0.8),
      ),
      constraints: const BoxConstraints(maxWidth: 220),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                icon,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported, size: 40),
              ),
            ),
          if (icon != null) const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                if (desc.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      desc,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ),
                if (button != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.shade400,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        button,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ 编辑态：复用 ChatInputBar（subType、searchedContent 已内置）
  Widget _buildEditInputBar(BuildContext context, MessageModel msg) {
    final conversationID = msg.zimMessage.conversationID;
    final conversationType = msg.zimMessage.conversationType;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChatInputBar(
          conversationKey: ConversationKey(conversationID, conversationType),
          controller: _editController,
          subTypeController: _editSubTypeController,
          searchedContentController: _editSearchedContentController,
          isEditMode: true,
          msg: msg,
          onEditTextMsg: widget.onEditTextMsg,
          onCancelEdit: (msg) {
            _editController.text = (msg.zimMessage as ZIMCustomMessage).message;
            _editSubTypeController.text =
                (msg.zimMessage as ZIMCustomMessage).subType.toString();
            _editSearchedContentController.text =
                (msg.zimMessage as ZIMCustomMessage).searchedContent;
            widget.onCancelEdit?.call(msg);
          },
          onTapAtUsers: () {
            widget.onTapEditAtUsers?.call(msg);
          },
        ),
      ],
    );
  }

  /// 🎨 不同 type 的主题色
  MaterialColor _resolveCardColor(String type) {
    switch (type) {
      case 'gift':
        return Colors.pink;
      case 'red_packet':
        return Colors.orange;
      case 'game_invite':
        return Colors.blue;
      case 'vote':
        return Colors.green;
      case 'cp_invite':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
