import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/group/page/group_setting_page.dart';
import 'package:zego_zim_example/views/message/view/message_chat_view.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/view_models/conversation/main_conversation_list_view_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';
import 'package:zego_zim_example/view_models/user/user_info_left_panel_view_model.dart';
import 'package:zego_zim_example/views/message/utils/chat_draft_mixin.dart';

import '../../../providers/app_navigator.dart';
import '../../../providers/message/message_select_provider.dart';
import '../../../view_models/group/group_member_list_view_model.dart';
import '../../user/page/user_info_list_page.dart';

class GroupChatPage extends ConsumerStatefulWidget {
  final ConversationModel conversation;
  final ConversationKey conversationKey;
  final String groupID;
  final String? title;
  final bool? isPreferQueryFromServer;

  const GroupChatPage({
    Key? key,
    required this.conversation,
    required this.conversationKey,
    required this.groupID,
    this.title,
    this.isPreferQueryFromServer,
  }) : super(key: key);

  @override
  ConsumerState<GroupChatPage> createState() => _GroupChatPageState();
}

class _GroupChatPageState extends ConsumerState<GroupChatPage>
    with WidgetsBindingObserver, ChatDraftMixin {
  @override
  void initState() {
    super.initState();

    initDraft(widget.conversation.draft);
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
        title: Text(widget.title ?? '群聊聊天'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert), // “...”
            tooltip: '详情',
            onPressed: () {
              AppNavigator.push(
                context,
                GroupSettingPage(
                  conversation: widget.conversation,
                  groupID: widget.groupID,
                ),
                toRight: true,
              );
            },
          ),
        ],
      ),
      body: MessageChatView(
        conversationKey: widget.conversationKey,
        conversationType: ZIMConversationType.group,
        draft: widget.conversation.draft,
        isPreferQueryFromServer: widget.isPreferQueryFromServer,
        onTapAtBtn: _onTapAtUsers,
        onTapEditAtUsers: (m) => _onTapAtUsers(m.getKey()),
        onGetUsersInfo: _onQueryMembersInfo,
        onGetUsersInfoForCombineMsg: _onQueryUsersInfo,
        onShowReactionUsers: _onTapShowReactionUsers,
        onShowNewMessage: _onShowNewMessage,
        onTypingText: onDraftTextChanged,
        onSendText: (text) => clearDraft(),
      ),
    );
  }

  /// =============================
  /// 业务逻辑（处理群会话特殊的成员信息管理逻辑）
  /// =============================

  void _onShowNewMessage() {
    final vm = ref.read(mainConversationListViewModelProvider.notifier);
    vm.clearConversationUnreadMessageCount(
      conversationKey: widget.conversationKey,
    );
  }

  void _onTapAtUsers([MessageKey? key]) async {
    final vm = ref.read(
      groupMemberListViewModelProvider(widget.groupID).notifier,
    );
    final userList = await vm.queryGroupMemberList(count: 100);
    _showMemberListPage('选择要 @ 的成员', userList, true, vm.hasMoreList(), key);
  }

  Future<Map<String, UserInfoModel>> _onQueryMembersInfo(
    Set<String> userIDs,
  ) async {
    final vm = ref.read(
      groupMemberListViewModelProvider(widget.groupID).notifier,
    );

    final list = await vm.queryGroupMembers(userIDs: userIDs.toList());
    final userInfoMap = {for (final u in list) u.userID: u};

    final selfUserID = UserModel.shared().userInfo!.userID;
    if (userIDs.contains(selfUserID)) {
      final uvm = ref.read(userInfoLeftPanelProvider.notifier);
      final selfUserInfo = await uvm.querySelfUserInfo();
      userInfoMap[selfUserID]?.updateUserFullInfo(selfUserInfo);
    }

    return userInfoMap;
  }

  Future<Map<String, UserInfoModel>> _onQueryUsersInfo(
    Set<String> userIDs,
  ) async {
    final vm = ref.read(userInfoLeftPanelProvider.notifier);
    final list = await vm.queryUsersInfo(
      userIDs: userIDs.toList(),
      isQueryFromServer: false,
    );

    return {for (final u in list) u.userID: u};
  }

  void _onTapShowReactionUsers(List<String> userIDs) async {
    final vm = ref.read(
      groupMemberListViewModelProvider(widget.groupID).notifier,
    );
    final userList = await vm.queryGroupMembers(userIDs: userIDs);
    for (final user in userList) {
      final simpleReactions = [
        ZIMMessageReactionSimpleInfo(reactionType: '😄', sumCount: 10),
        ZIMMessageReactionSimpleInfo(reactionType: '👌🏻', sumCount: 15),
      ];
      user.updateSimpleReactions(simpleReactions);
    }
    _showMemberListPage('表态用户详情', userList, false, false, null);
  }

  void _showMemberListPage(
    String title,
    List<UserInfoModel> users,
    bool enableMultiSelect,
    bool hasMore,
    MessageKey? key,
  ) {
    final vm = ref.read(
      groupMemberListViewModelProvider(widget.groupID).notifier,
    );
    final currentAtMap = ref.read(chatInputAtSomebodyProvider(key));
    final isWide = AppNavigator.isWideScreen(context);

    final page = UserInfoListPage(
      title: title,
      userInfoList: users,
      showUserID: UserModel.shared().userInfo?.userID,
      enableMultiSelect: enableMultiSelect,
      hasMore: hasMore,
      onLoadMore: vm.loadMoreGroupMemberList,
      onConfirmSelected: (selected) {
        // 集合用于发送时填 mentionedUserIDs 和渲染标签栏
        final notifier = ref.read(chatInputAtSomebodyProvider(key).notifier);
        notifier.state = {...currentAtMap, ...selected};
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
