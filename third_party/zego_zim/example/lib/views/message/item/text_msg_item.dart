import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/utils/mention_highlight.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/views/message/view/chat_input_bar.dart';

class TextMsgItem extends StatefulWidget {
  final MessageModel msg;
  final bool isEditing;
  final void Function(MessageModel, String text)? onEditTextMsg;
  final ValueChanged<MessageModel>? onCancelEdit;
  final ValueChanged<MessageModel>? onTapEditAtUsers;

  const TextMsgItem({
    super.key,
    required this.msg,
    required this.isEditing,
    this.onEditTextMsg,
    this.onCancelEdit,
    this.onTapEditAtUsers,
  });

  @override
  State<TextMsgItem> createState() => _TextMsgItemState();
}

class _TextMsgItemState extends State<TextMsgItem> {
  late final TextEditingController _editController;

  @override
  void initState() {
    super.initState();
    final text = (widget.msg.zimMessage as ZIMTextMessage).message;
    _editController = TextEditingController(text: text);
  }

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditing) {
      return _buildEditInputBar(context, widget.msg);
    } else {
      return _buildTextBubble(context, widget.msg);
    }
  }

  /// ✅ 普通展示态气泡
  Widget _buildTextBubble(BuildContext context, MessageModel msg) {
    final isSend = msg.zimMessage.direction == ZIMMessageDirection.send;
    final bubbleColor = isSend ? Colors.blue[100] : Colors.grey[200];
    final textMsg = msg.zimMessage as ZIMTextMessage;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: _buildAtHighlightText(textMsg),
    );
  }

  /// ✅ 编辑态，复用 ChatInputBar
  Widget _buildEditInputBar(BuildContext context, MessageModel msg) {
    final conversationID = msg.zimMessage.conversationID;
    final conversationType = msg.zimMessage.conversationType;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChatInputBar(
          conversationKey: ConversationKey(conversationID, conversationType),
          controller: _editController,
          isEditMode: true,
          msg: msg,
          onEditTextMsg: widget.onEditTextMsg,
          onCancelEdit: (msg) {
            _editController.text = (msg.zimMessage as ZIMTextMessage).message;
            widget.onCancelEdit?.call(msg);
          },
          onTapAtUsers: () {
            widget.onTapEditAtUsers?.call(msg);
          },
        ),
      ],
    );
  }

  /// 富文本渲染带 @ 高亮文本，实现见 MentionHighlight —— 图文混排消息
  /// 里的文字 item 也用同一份，两边的高亮口径不会跑偏
  Widget _buildAtHighlightText(ZIMTextMessage message) {
    return MentionHighlight.buildText(
      text: message.message,
      isMentionAll: message.isMentionAll,
      extendedData: message.extendedData,
    );
  }
}
