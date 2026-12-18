import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/view_models/friend/friend_view_models.dart';
import 'package:zego_zim_example/views/friend/page/friend_application_list_page.dart';
import 'package:zego_zim_example/views/peer/view/peer_user_profile_card.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class FriendListPage extends ConsumerStatefulWidget {
  final ValueChanged<ZIMFriendInfo> onChat;

  const FriendListPage({super.key, required this.onChat});

  @override
  ConsumerState<FriendListPage> createState() => _FriendListPageState();
}

class _FriendListPageState extends ConsumerState<FriendListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreIfNeeded);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreIfNeeded)
      ..dispose();
    super.dispose();
  }

  void _loadMoreIfNeeded() {
    if (_scrollController.position.extentAfter < 240) {
      ref.read(friendListViewModelProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final friendListAsync = ref.watch(friendListViewModelProvider);
    final applicationListAsync = ref.watch(
      friendApplicationListViewModelProvider,
    );
    final waitingCount =
        applicationListAsync.asData?.value.waitingReceivedCount;

    return friendListAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, _) => _LoadErrorView(
            error: error,
            onRetry: () => ref.refresh(friendListViewModelProvider.future),
          ),
      data: (friendListState) {
        return RefreshIndicator(
          onRefresh: ref.read(friendListViewModelProvider.notifier).refresh,
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            itemCount: friendListState.friends.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _ApplicationEntry(
                  waitingCount: waitingCount,
                  onTap:
                      () => AppNavigator.push(
                        context,
                        const FriendApplicationListPage(),
                      ),
                );
              }
              if (index == friendListState.friends.length + 1) {
                return _ListFooter(
                  isEmpty: friendListState.friends.isEmpty,
                  hasMore: friendListState.hasMore,
                  isLoadingMore: friendListState.isLoadingMore,
                  loadMoreError: friendListState.loadMoreError,
                  onRetry:
                      ref.read(friendListViewModelProvider.notifier).loadMore,
                );
              }

              final friend = friendListState.friends[index - 1];
              return _FriendCard(
                friend: friend,
                onChat: () => widget.onChat(friend),
              );
            },
          ),
        );
      },
    );
  }
}

class _ApplicationEntry extends StatelessWidget {
  final int? waitingCount;
  final VoidCallback onTap;

  const _ApplicationEntry({required this.waitingCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          child: const Icon(Icons.person_add_alt_1),
        ),
        title: const Text(
          '好友申请',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text('查看收到和发出的申请'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (waitingCount != null && waitingCount! > 0)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$waitingCount',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _FriendCard extends StatefulWidget {
  final ZIMFriendInfo friend;
  final VoidCallback onChat;

  const _FriendCard({required this.friend, required this.onChat});

  @override
  State<_FriendCard> createState() => _FriendCardState();
}

class _FriendCardState extends State<_FriendCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final friend = widget.friend;
    final displayName = formatPeerUserName(
      friend,
      friendAlias: friend.friendAlias,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE6E8EE)),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
              child: Row(
                children: [
                  SVGNetworkAvatar(
                    avatarUrl: friend.userAvatarUrl,
                    displayName: displayName,
                    type: AvatarType.user,
                    size: 40,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          friend.userID,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                        if (friend.userExtendedData.isNotEmpty)
                          Text(
                            friend.userExtendedData,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black45,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: '进入聊天',
                    onPressed: widget.onChat,
                    icon: const Icon(Icons.chat_bubble_outline, size: 20),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: _isExpanded ? '收起好友属性' : '展开好友属性',
                    onPressed: () => setState(() => _isExpanded = !_isExpanded),
                    icon: AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(Icons.keyboard_arrow_down),
                    ),
                  ),
                ],
              ),
            ),
            if (_isExpanded)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(60, 5, 12, 6),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFFF0F1F4))),
                ),
                child: _FriendAttributesView(
                  attributes: friend.friendAttributes,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FriendAttributesView extends StatelessWidget {
  final Map<String, String> attributes;

  const _FriendAttributesView({required this.attributes});

  @override
  Widget build(BuildContext context) {
    if (attributes.isEmpty) {
      return const Text(
        '暂无好友属性',
        style: TextStyle(color: Colors.black38, fontSize: 11),
      );
    }
    final entries =
        attributes.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return Wrap(
      spacing: 4,
      runSpacing: 3,
      children: [
        for (final entry in entries)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F2F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${entry.key}: ${entry.value}',
              style: const TextStyle(fontSize: 11, height: 1.25),
            ),
          ),
      ],
    );
  }
}

class _ListFooter extends StatelessWidget {
  final bool isEmpty;
  final bool hasMore;
  final bool isLoadingMore;
  final String loadMoreError;
  final VoidCallback onRetry;

  const _ListFooter({
    required this.isEmpty,
    required this.hasMore,
    required this.isLoadingMore,
    required this.loadMoreError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 56),
        child: Column(
          children: [
            Icon(Icons.people_outline, size: 54, color: Colors.black26),
            SizedBox(height: 12),
            Text('暂无好友', style: TextStyle(color: Colors.black45)),
          ],
        ),
      );
    }
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (loadMoreError.isNotEmpty) {
      return TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('加载更多失败，点击重试'),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Center(
        child: Text(
          hasMore ? '继续上滑加载更多' : '已展示全部好友',
          style: const TextStyle(color: Colors.black38, fontSize: 12),
        ),
      ),
    );
  }
}

class _LoadErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _LoadErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text('$error', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}
