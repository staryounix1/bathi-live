import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/views/peer/page/peer_user_chat_page.dart';

class CreatePeerConversationPage extends StatefulWidget {
  final ZIMUserInfo peerUserInfo;
  final String currentConversationID;

  const CreatePeerConversationPage({
    super.key,
    required this.peerUserInfo,
    required this.currentConversationID,
  });

  @override
  State<CreatePeerConversationPage> createState() =>
      _CreatePeerConversationPageState();
}

class _CreatePeerConversationPageState
    extends State<CreatePeerConversationPage> {
  final TextEditingController _conversationIDController =
      TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _conversationIDController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('创建新单聊')),
      backgroundColor: const Color(0xFFF5F6F8),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.peerUserInfo.userName.isNotEmpty
                        ? widget.peerUserInfo.userName
                        : widget.peerUserInfo.userID,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text('对端 userID：${widget.peerUserInfo.userID}'),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _conversationIDController,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _openConversation(),
                    onChanged: (_) {
                      if (_errorText != null) {
                        setState(() => _errorText = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Conversation ID',
                      hintText: '请输入一个新的会话 ID',
                      helperText: '该 ID 用于区分与同一用户建立的多个单聊',
                      errorText: _errorText,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '此能力需要在 ZEGO 控制台或通过技术支持为 App 开启。',
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _openConversation,
            child: const Text('进入新聊天'),
          ),
        ],
      ),
    );
  }

  void _openConversation() {
    final conversationID = _conversationIDController.text.trim();
    if (conversationID.isEmpty) {
      setState(() => _errorText = 'Conversation ID 不能为空');
      return;
    }
    if (conversationID == widget.currentConversationID) {
      setState(() => _errorText = '请输入一个不同于当前会话的 ID');
      return;
    }

    final conversation = ConversationModel.fromUserInfo(
      userInfo: widget.peerUserInfo,
    ).copyWith(
      conversationID: conversationID,
      relatedID: widget.peerUserInfo.userID,
    );
    final title = widget.peerUserInfo.userName.isNotEmpty
        ? widget.peerUserInfo.userName
        : widget.peerUserInfo.userID;

    AppNavigator.pushSmart(
      context,
      PeerUserChatPage(
        conversation: conversation,
        conversationKey: conversation.getConversationKey(),
        title: title,
      ),
      toRight: true,
    );
  }
}
