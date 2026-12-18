import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';
import 'package:zego_zim_example/view_models/conversation/channel_conversation_list_view_model.dart';
import 'package:zego_zim_example/views/message/view/message_chat_view.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/views/user/page/user_info_list_page.dart';
import 'package:zego_zim_example/view_models/community/community_member_list_view_model.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/views/community/page/community_channel_setting_page.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';
import 'package:zego_zim_example/views/message/utils/chat_draft_mixin.dart';

import '../../../view_models/user/user_info_left_panel_view_model.dart';

class CommunityChannelChatPage extends ConsumerStatefulWidget {
  final ConversationModel conversation;
  final ConversationKey conversationKey;
  final String communityID;
  final String? title;

  const CommunityChannelChatPage({
    super.key,
    required this.conversation,
    required this.conversationKey,
    required this.communityID,
    this.title,
  });

  @override
  ConsumerState<CommunityChannelChatPage> createState() =>
      _CommunityChannelChatPageState();
}

class _CommunityChannelChatPageState
    extends ConsumerState<CommunityChannelChatPage>
    with WidgetsBindingObserver, ChatDraftMixin {
  @override
  String get draftConversationID => widget.conversationKey.item1;

  @override
  Future<void> writeDraft(String draft) {
    final vm = ref.read(
      channelConversationListViewModelProvider(widget.communityID).notifier,
    );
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
        title: Text(widget.title ?? '频道聊天'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              AppNavigator.push(
                context,
                // 修改后的 SettingPage 继续使用 conversation + communityID
                CommunityChannelSettingPage(
                  conversation: widget.conversation,
                  communityID: widget.communityID,
                ),
                toRight: true,
              );
            },
          ),
        ],
      ),
      body: MessageChatView(
        conversationKey: widget.conversationKey,
        communityID: widget.communityID,
        conversationType: ZIMConversationType.communityChannel,
        draft: widget.conversation.draft,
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

  @override
  void initState() {
    super.initState();

    initDraft(widget.conversation.draft);
  }

  /// =============================
  /// 业务逻辑（处理频道会话特殊的成员信息管理逻辑）
  /// =============================

  void _onShowNewMessage() {
    final vm = ref.read(
      channelConversationListViewModelProvider(widget.communityID).notifier,
    );
    vm.clearConversationUnreadMessageCount(
      conversationKey: widget.conversationKey,
    );
  }

  Future<Map<String, UserInfoModel>> _onQueryMembersInfo(
    Set<String> userIDs,
  ) async {
    final vm = ref.read(
      communityMemberListViewModelProvider(
        CommunityChannelKey(
          widget.communityID,
          widget.conversation.conversationID,
        ),
      ).notifier,
    );

    final list = await vm.queryCommunityMembers(userIDs: userIDs.toList());
    final userInfoMap = {for (final u in list) u.userID: u};

    final selfUserID = UserModel.shared().userInfo!.userID;
    if (userIDs.contains(selfUserID)) {
      final uvm = ref.read(userInfoLeftPanelProvider.notifier);
      final selfUserInfo = await uvm.querySelfUserInfo();
      userInfoMap[selfUserID] = selfUserInfo;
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

  void _onTapAtUsers([MessageKey? key]) async {
    final vm = ref.read(
      communityMemberListViewModelProvider(
        CommunityChannelKey(
          widget.communityID,
          widget.conversation.conversationID,
        ),
      ).notifier,
    );
    final userList = await vm.queryCommunityMemberList(count: 100);
    _showMemberListPage('选择要 @ 的成员', userList, true, vm.hasMoreList(), key);
  }

  void _onTapShowReactionUsers(List<String> userIDs) async {
    final vm = ref.read(
      communityMemberListViewModelProvider(
        CommunityChannelKey(
          widget.communityID,
          widget.conversation.conversationID,
        ),
      ).notifier,
    );
    final userList = await vm.queryCommunityMembers(userIDs: userIDs);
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
      communityMemberListViewModelProvider(
        CommunityChannelKey(
          widget.communityID,
          widget.conversation.conversationID,
        ),
      ).notifier,
    );
    final currentAtMap = ref.read(chatInputAtSomebodyProvider(key));
    final isWide = AppNavigator.isWideScreen(context);

    final page = UserInfoListPage(
      title: title,
      communityID: widget.communityID,
      userInfoList: users,
      enableMultiSelect: enableMultiSelect,
      hasMore: hasMore,
      onLoadMore: vm.loadMoreCommunityMemberList,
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
