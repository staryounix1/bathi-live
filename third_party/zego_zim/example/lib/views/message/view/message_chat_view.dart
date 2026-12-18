import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';

import 'package:zego_zim_example/views/message/view/message_list_view.dart';
import 'package:zego_zim_example/views/message/view/chat_input_bar.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/providers/message/message_reply_provider.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/views/message/view/message_replied_list_view.dart';
import 'package:zego_zim_example/views/message/view/pinned_message_bar.dart';
import 'package:zego_zim_example/views/message/utils/chat_composer_controller.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';

/// ===============================================================
/// ✅ 组合视图：CommunityChatView
/// 聊天消息列表 + 输入框 + 键盘/表情栏点击空白自动收起
/// ===============================================================

class MessageChatView extends ConsumerStatefulWidget {
  final ConversationKey conversationKey;
  final String? communityID;
  final String? peerUserID;
  final ZIMConversationType conversationType;
  final String? draft;
  final bool? isPreferQueryFromServer;

  /// 全部交由上层处理的回调
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
  onGetUsersInfo;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
  onGetUsersInfoForCombineMsg;
  final void Function(MessageModel)? onTapEditAtUsers;
  final void Function(List<String>)? onShowReactionUsers;
  final VoidCallback? onTapAtBtn;
  final VoidCallback? onShowNewMessage;
  final ValueChanged<String>? onTypingText;
  final ValueChanged<String>? onSendText;

  const MessageChatView({
    super.key,
    required this.conversationKey,
    required this.conversationType,
    this.communityID,
    this.peerUserID,
    this.draft,
    this.isPreferQueryFromServer,
    this.onGetUsersInfo,
    this.onGetUsersInfoForCombineMsg,
    this.onTapEditAtUsers,
    this.onShowReactionUsers,
    this.onTapAtBtn,
    this.onShowNewMessage,
    this.onTypingText,
    this.onSendText,
  });

  @override
  ConsumerState<MessageChatView> createState() => _MessageChatViewState();
}

/// 只负责 UI，不负责业务逻辑
class _MessageChatViewState extends ConsumerState<MessageChatView> {
  /// 会话主输入框用复合编辑器控制器：截图、图片、视频、文件都能插到
  /// 光标处，和文字一起排在同一个输入框里，发送时组成 ZIMMultipleMessage
  late ChatComposerController _controller;

  /// 消息列表拉到的用户信息，输入栏的回复展示条和回复详情面板都要用它换展示名
  Map<String, UserInfoModel> _userInfos = {};

  /// 回复详情浮层的宽度（宽屏时从聊天区右侧盖上来）
  static const double _kRepliedPanelWidth = 380;

  /// 浮层展开时聊天区的遮罩深度
  static const double _kRepliedScrimOpacity = 0.18;

  @override
  void initState() {
    super.initState();

    _controller = ChatComposerController(text: widget.draft ?? '');
  }

  @override
  void dispose() {
    super.dispose();

    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent, // 允许点击空白区域
      onTap: () {
        // 点击空白区域关闭键盘和表情栏
        FocusScope.of(context).unfocus();
        ref.read(chatInputVisibleProvider.notifier).state = const Tuple2(
          "",
          false,
        );
      },
      child: _buildChatBody(context),
    );
  }

  Widget _buildChatBody(BuildContext context) {
    // 当前展开的回复详情面板所属的消息，为空表示面板关闭
    final repliedPanelMessage = ref.watch(
      repliedListPanelMessageProvider(widget.conversationKey),
    );
    final isWide = AppNavigator.isWideScreen(context);

    final chatColumn = Column(
      children: [
        // 置顶消息栏紧贴在导航栏下方，三种会话类型共用
        PinnedMessageBar(
          conversationKey: widget.conversationKey,
          userInfos: _userInfos,
        ),
        Expanded(
          child: MessageListView(
            conversationKey: widget.conversationKey,
            communityID: widget.communityID,
            peerUserID: widget.peerUserID,
            isPreferQueryFromServer: widget.isPreferQueryFromServer,
            onGetUsersInfo: widget.onGetUsersInfo,
            onGetUsersInfoForCombineMsg: widget.onGetUsersInfoForCombineMsg,
            onTapEditAtUsers: widget.onTapEditAtUsers,
            onShowReactionUsers: widget.onShowReactionUsers,
            onShowNewMessage: widget.onShowNewMessage,
            onReEditTextAfterRevoked: _onReEditTextAfterRevoked,
            onUserInfosUpdated: _onUserInfosUpdated,
          ),
        ),
        ChatInputBar(
          composerController: _controller,
          conversationKey: widget.conversationKey,
          communityID: widget.communityID,
          peerUserID: widget.peerUserID,
          userInfos: _userInfos,
          onTapAtUsers: widget.onTapAtBtn,
          onTypingText: widget.onTypingText,
          onSendText: widget.onSendText,
        ),
      ],
    );

    // 窄屏下回复详情是一个独立的路由页（见 MessageRepliedListPage），不在这里叠
    final showRepliedPanel = isWide && repliedPanelMessage != null;

    // ⚠️ 聊天区必须始终是这个 Stack 的第 0 个孩子，开关面板只增删后面的浮层。
    // 早期写成「关：直接返回 Column / 开：返回 Stack」，根节点类型一变，
    // Flutter 会把整棵聊天区子树卸载重建 —— 滚动位置会丢，更要命的是
    // MessageListView 里 ref.listen 的注册跟着重来，导致「回到原文」刚写进
    // Provider 的定位请求还没被消费就被丢掉（ref.listen 只认注册之后的变更）。
    return Stack(
      fit: StackFit.expand,
      children: [
        chatColumn,
        // 宽屏：面板从右侧滑出，盖在聊天区之上而不是挤占它的宽度 ——
        // 消息气泡的排版不会因为开关面板而重新折行、跳动
        if (showRepliedPanel) _buildRepliedPanelOverlay(repliedPanelMessage),
      ],
    );
  }

  /// 宽屏下的回复详情浮层：半透明遮罩 + 右侧滑入的面板。
  ///
  /// 遮罩有两个作用：一是表明这是个临时态，二是点空白处即可关掉，
  /// 省得非要去够面板右上角那个叉。
  Widget _buildRepliedPanelOverlay(ZIMMessage anchorMessage) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Stack(
          children: [
            // 遮罩跟着面板一起淡入；opaque 让它同时挡住底下聊天区的点击
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeRepliedPanel,
                child: ColoredBox(
                  color: Color.fromRGBO(0, 0, 0, _kRepliedScrimOpacity * value),
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: _kRepliedPanelWidth,
              child: FractionalTranslation(
                translation: Offset(1 - value, 0),
                child: child,
              ),
            ),
          ],
        );
      },
      child: Material(
        color: Colors.white,
        elevation: 8,
        shadowColor: Colors.black26,
        child: MessageRepliedListPanel(
          conversationKey: widget.conversationKey,
          anchorMessage: anchorMessage,
          userInfos: _userInfos,
        ),
      ),
    );
  }

  void _closeRepliedPanel() {
    ref
        .read(repliedListPanelMessageProvider(widget.conversationKey).notifier)
        .state = null;
  }

  void _onUserInfosUpdated(Map<String, UserInfoModel> userInfos) {
    setState(() {
      _userInfos = userInfos;
    });
  }

  void _onReEditTextAfterRevoked(String text) {
    print('[DEMO] 重新编辑撤回后内容：${text}');
    setState(() {
      // setText 会把媒体一起清掉，避免上一条里残留的图片被带进重编内容
      _controller.setText(text);
    });
  }
}
