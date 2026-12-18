import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';
import 'package:zego_zim_example/view_models/message/message_reactions_user_list_view_model.dart';
import 'package:zego_zim_example/views/user/view/user_info_list_view.dart';

import '../../../view_models/message/message_view_model.dart';

class MessageReactionsUserListPage extends ConsumerStatefulWidget {
  final MessageModel message;
  final String initReaction;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
      onGetUsersInfo;

  const MessageReactionsUserListPage({
    super.key,
    required this.message,
    required this.initReaction,
    this.onGetUsersInfo,
  });

  @override
  ConsumerState<MessageReactionsUserListPage> createState() =>
      _MessageReactionsUserListPageState();
}

class _MessageReactionsUserListPageState
    extends ConsumerState<MessageReactionsUserListPage> {
  /// 当前选中的 tag
  /// 空字符串代表 all
  String _selectedReaction = '';
  late MessageReactionsUserListViewModel vm;

  Map<String, UserInfoModel> _extraUsersInfo = {};
  bool _isLoadingExtraInfo = false;

  @override
  void initState() {
    super.initState();

    _selectedReaction = widget.initReaction;
  }

  Future<void> _fetchExtraUsersInfo(List<UserInfoModel> list) async {
    if (widget.onGetUsersInfo == null) return;

    final Set<String> needQuery = {};

    for (final u in list) {
      if (!_extraUsersInfo.containsKey(u.userID)) {
        needQuery.add(u.userID);
      }
    }

    if (needQuery.isEmpty) return;

    _isLoadingExtraInfo = true;

    try {
      final result = await widget.onGetUsersInfo!(needQuery);

      if (!mounted) return;

      setState(() {
        _extraUsersInfo.addAll(result);
      });
    } finally {
      _isLoadingExtraInfo = false;
    }
  }

  List<UserInfoModel> _mergeUserInfos(List<UserInfoModel> baseList) {
    return baseList.map((u) {
      final ext = _extraUsersInfo[u.userID];
      if (ext == null) return u;

      return u.copyWith(
        userName: ext.userName,
        userAvatarUrl: ext.userAvatarUrl,
        userExtendedData: ext.userExtendedData,
        memberRole: ext.memberRole,
        memberNickname: ext.memberNickname,
        muteExpiredTime: ext.muteExpiredTime,
      );
    }).toList();
  }

  Widget _buildReactionFilterBarWrapper() {
    return Consumer(
      builder: (context, ref, _) {
        final currentMessage = ref.watch(
          messageVMProvider(
            MessageKey(
              widget.message.zimMessage.localMessageID,
              widget.message.zimMessage.senderUserID,
              widget.message.zimMessage.orderKey,
            ),
          ),
        );
        final reactions = currentMessage.zimMessage.reactions;

        return _buildReactionFilterBar(reactions);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncUsers = ref.watch(
      messageReactionsUserListViewModelProvider(
        MessageSelectedReaction(widget.message, _selectedReaction),
      ),
    );

    vm = ref.read(
      messageReactionsUserListViewModelProvider(
        MessageSelectedReaction(widget.message, _selectedReaction),
      ).notifier,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('表态用户列表'), centerTitle: true),
      body: Column(
        children: [
          _buildReactionFilterBarWrapper(),
          const SizedBox(height: 8),
          Expanded(
            child: asyncUsers.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('加载失败：$e')),
              data: (userList) {
                _fetchExtraUsersInfo(userList);
                final mergedList = _mergeUserInfos(userList);

                return UserInfoListView(
                  userInfoList: mergedList,
                  showUserID: UserModel.shared().userInfo?.userID,
                  hasMore: vm.hasMoreList(),
                  onLoadMore: vm.loadMoreReactionUserList,
                  enableMultiSelect: false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReactionFilterBar(List<ZIMMessageReaction> reactions) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.grey.shade100,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildReactionTag(
              text: 'All',
              selected: _selectedReaction.isEmpty,
              onTap: () async {
                if (_selectedReaction.isEmpty) return;
                setState(() {
                  _selectedReaction = '';
                });
                await vm.loadFirstPageAllReactionsUserList();
              },
            ),
            const SizedBox(width: 8),
            ...reactions.map((reaction) {
              final reactionType = reaction.reactionType;
              final sumCount = reaction.sumCount;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildReactionTag(
                  text: '$reactionType $sumCount',
                  selected: _selectedReaction == reactionType,
                  onTap: () async {
                    if (_selectedReaction == reactionType) return;
                    setState(() {
                      _selectedReaction = reactionType;
                    });
                    await vm.loadFirstPageReactionUserList(
                      reaction: reactionType,
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildReactionTag({
    required String text,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey.shade300,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
