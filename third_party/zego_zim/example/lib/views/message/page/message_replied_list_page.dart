import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/providers/message/message_reply_provider.dart';
import 'package:zego_zim_example/views/message/view/message_replied_list_view.dart';

/// 窄屏（手机竖屏）下的回复列表详情页。
///
/// 窄屏没有横向空间做右侧面板，所以这里做成一个真正的路由页，压在聊天页之上。
/// 之所以不用「盖一层 Stack」：那样点返回会把整个聊天页一起弹掉，
/// 直接退回会话列表，而不是预期的退回聊天页。
class MessageRepliedListPage extends ConsumerWidget {
  final ConversationKey conversationKey;
  final ZIMMessage anchorMessage;
  final Map<String, UserInfoModel>? userInfos;

  const MessageRepliedListPage({
    super.key,
    required this.conversationKey,
    required this.anchorMessage,
    this.userInfos,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('回复详情'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: '返回聊天',
          onPressed: () => AppNavigator.pop(context, fromRight: true),
        ),
      ),
      body: MessageRepliedListView(
        anchorMessage: anchorMessage,
        userInfos: userInfos,
        onRequestLocate: (target) {
          // 先退回聊天页，再发定位请求，这样滚动和高亮是可见的
          AppNavigator.pop(context, fromRight: true);
          ref
              .read(messageLocateRequestProvider(conversationKey).notifier)
              .state = MessageLocateRequest(
            messageID: target.messageID,
            messageSeq: target.messageSeq,
            nonce: nextLocateRequestNonce(),
          );
        },
      ),
    );
  }
}
