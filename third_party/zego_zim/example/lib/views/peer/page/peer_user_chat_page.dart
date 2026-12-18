import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';
import 'package:zego_zim_example/views/message/view/message_chat_view.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/providers/app_config.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/views/user/page/user_info_list_page.dart';
import 'package:zego_zim_example/views/call/call_invitation_ui.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/view_models/conversation/main_conversation_list_view_model.dart';
import 'package:zego_zim_example/views/peer/page/peer_user_setting_page.dart';
import 'package:zego_zim_example/views/message/utils/chat_draft_mixin.dart';

class PeerUserChatPage extends ConsumerStatefulWidget {
  final ConversationModel conversation;
  final ConversationKey conversationKey;
  final String? title;
  final bool? isPreferQueryFromServer;

  const PeerUserChatPage({
    Key? key,
    required this.conversation,
    required this.conversationKey,
    this.title,
    this.isPreferQueryFromServer,
  }) : super(key: key);

  @override
  ConsumerState<PeerUserChatPage> createState() => _PeerUserChatPageState();
}

class _PeerUserChatPageState extends ConsumerState<PeerUserChatPage>
    with WidgetsBindingObserver, ChatDraftMixin {
  @override
  void initState() {
    super.initState();

    initDraft(widget.conversation.draft);

    if (AppConfig().enableAutoConversationReceiptRead) {
      unawaited(_sendConversationReceiptRead());
    }
  }

  @override
  String get draftConversationID => widget.conversationKey.item1;

  @override
  Future<void> writeDraft(String draft) {
    final vm = ref.read(mainConversationListViewModelProvider.notifier);
    return vm.setConversationDraft(
      draft: draft,
      conversationKey: widget.conversationKey,
    );
  }

  Future<void> _sendConversationReceiptRead() async {
    try {
      final conversationService =
          ref.read(ZIMSDKServiceProvider).getConversationService();
      await conversationService.sendConversationMessageReceiptRead(
        conversationID: widget.conversationKey.item1,
        conversationType: ZIMConversationType.peer,
      );
    } catch (error) {
      debugPrint('[ConversationReceipt] send read failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: '返回会话列表',
          onPressed: () => AppNavigator.pop(context, fromRight: true),
        ),
        title: Text(widget.title ?? '单聊聊天'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_outlined),
            tooltip: '通话邀请（测离线推送）',
            onPressed: () => CallInvitationUI.startOutgoing(
              context,
              widget.conversation.peerUserID,
              widget.title ?? widget.conversationKey.item1,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert), // “...”
            tooltip: '详情',
            onPressed: () {
              AppNavigator.push(
                context,
                PeerUserSettingPage(conversation: widget.conversation),
                toRight: true,
              );
            },
          ),
        ],
      ),
      body: MessageChatView(
        conversationKey: widget.conversationKey,
        conversationType: ZIMConversationType.peer,
        peerUserID: widget.conversation.messageTargetPeerUserID,
        draft: widget.conversation.draft,
        isPreferQueryFromServer: widget.isPreferQueryFromServer,
        onTapAtBtn: _onTapAtUsers,
        onTapEditAtUsers: (m) => _onTapAtUsers(m.getKey()),
        onGetUsersInfo: _onQueryMembersInfo,
        onShowNewMessage: _onShowNewMessage,
        onTypingText: onDraftTextChanged,
        onSendText: (text) => clearDraft(),
      ),
    );
  }

  Future<List<UserInfoModel>> _getMeAndPeerUserInfo() async {
    // 单聊只有自己和别人两个 UserID，因此直接调用查询自己和对方的用户信息即可
    List<String> userIDs = [
      UserModel.shared().userInfo!.userID,
      widget.conversation.peerUserID,
    ];
    final userService = ref.read(ZIMSDKServiceProvider).getUserService();
    return await userService.queryUsersInfo(
      userIDs: userIDs,
      isQueryFromServer: false,
    );
  }

  void _onShowNewMessage() {
    final vm = ref.read(mainConversationListViewModelProvider.notifier);
    vm.clearConversationUnreadMessageCount(
      conversationKey: widget.conversationKey,
    );
  }

  void _onTapAtUsers([MessageKey? key]) async {
    final userList = await _getMeAndPeerUserInfo();
    _showMemberListPage('选择要 @ 的成员', userList, true, false, key);
  }

  Future<Map<String, UserInfoModel>> _onQueryMembersInfo(
    Set<String> userIDs,
  ) async {
    final list = await _getMeAndPeerUserInfo();
    return {for (final u in list) u.userID: u};
  }

  void _showMemberListPage(
    String title,
    List<UserInfoModel> users,
    bool enableMultiSelect,
    bool hasMore,
    MessageKey? key,
  ) {
    final currentAtSet = ref.read(chatInputAtSomebodyProvider(key));
    final isWide = AppNavigator.isWideScreen(context);

    final page = UserInfoListPage(
      title: title,
      userInfoList: users,
      enableMultiSelect: enableMultiSelect,
      hasMore: false,
      onConfirmSelected: (selected) {
        // 集合用于发送时填 mentionedUserIDs 和渲染标签栏
        final notifier = ref.read(chatInputAtSomebodyProvider(key).notifier);
        notifier.state = {...currentAtSet, ...selected};
        // 插入输入框是独立的一次性事件：同一个人被再次选中时集合不变，
        // 只有这个事件能让输入框知道「又选了一次」
        ref.read(chatInputAtInsertRequestProvider(key).notifier).state =
            ChatAtInsertRequest(users: selected, nonce: nextAtInsertNonce());
      },
    );

    if (isWide) {
      showDialog(
        context: context,
        builder:
            (_) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600,
                  maxHeight: 700,
                ),
                child: Material(
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(12),
                  child: page,
                ),
              ),
            ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => FractionallySizedBox(heightFactor: 0.8, child: page),
      );
    }
  }
}
