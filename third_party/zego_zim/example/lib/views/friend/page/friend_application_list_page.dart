import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/view_models/friend/friend_view_models.dart';
import 'package:zego_zim_example/views/peer/page/peer_user_detail_page.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class FriendApplicationListPage extends ConsumerStatefulWidget {
  const FriendApplicationListPage({super.key});

  @override
  ConsumerState<FriendApplicationListPage> createState() =>
      _FriendApplicationListPageState();
}

class _FriendApplicationListPageState
    extends ConsumerState<FriendApplicationListPage> {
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
      ref.read(friendApplicationListViewModelProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final applicationListAsync = ref.watch(
      friendApplicationListViewModelProvider,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('好友申请'),
        centerTitle: true,
      ),
      body: applicationListAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (error, _) => _ApplicationLoadError(
              error: error,
              onRetry:
                  () => ref.refresh(
                    friendApplicationListViewModelProvider.future,
                  ),
            ),
        data:
            (applicationListState) => RefreshIndicator(
              onRefresh:
                  ref
                      .read(friendApplicationListViewModelProvider.notifier)
                      .refresh,
              child: ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: applicationListState.applications.length + 1,
                itemBuilder: (context, index) {
                  if (index == applicationListState.applications.length) {
                    return _ApplicationFooter(
                      isEmpty: applicationListState.applications.isEmpty,
                      hasMore: applicationListState.hasMore,
                      isLoadingMore: applicationListState.isLoadingMore,
                      loadMoreError: applicationListState.loadMoreError,
                      onRetry:
                          ref
                              .read(
                                friendApplicationListViewModelProvider.notifier,
                              )
                              .loadMore,
                    );
                  }

                  final application = applicationListState.applications[index];
                  return _ApplicationCard(
                    application: application,
                    isProcessing: applicationListState.processingUserIDs
                        .contains(application.applyUser.userID),
                    onTap:
                        () => AppNavigator.push(
                          context,
                          PeerUserDetailPage(
                            initialUserInfo: application.applyUser,
                          ),
                        ),
                    onAccept: () => _accept(application),
                    onReject: () => _reject(application),
                  );
                },
              ),
            ),
      ),
    );
  }

  Future<void> _accept(ZIMFriendApplicationInfo application) async {
    try {
      await ref
          .read(friendApplicationListViewModelProvider.notifier)
          .accept(application.applyUser.userID);
      if (mounted) _showMessage('已接受好友申请');
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error), isError: true);
    }
  }

  Future<void> _reject(ZIMFriendApplicationInfo application) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('拒绝好友申请'),
            content: Text('确定拒绝 ${_displayName(application.applyUser)} 的申请吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('拒绝'),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(friendApplicationListViewModelProvider.notifier)
          .reject(application.applyUser.userID);
      if (mounted) _showMessage('已拒绝好友申请');
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error), isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final ZIMFriendApplicationInfo application;
  final bool isProcessing;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _ApplicationCard({
    required this.application,
    required this.isProcessing,
    required this.onTap,
    required this.onAccept,
    required this.onReject,
  });

  bool get _canRespond {
    final isReceived =
        application.type == ZIMFriendApplicationType.received ||
        application.type == ZIMFriendApplicationType.both;
    return isReceived && application.state == ZIMFriendApplicationState.waiting;
  }

  @override
  Widget build(BuildContext context) {
    final user = application.applyUser;
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE6E8EE)),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SVGNetworkAvatar(
                    avatarUrl: user.userAvatarUrl,
                    displayName: _displayName(user),
                    type: AvatarType.user,
                    size: 40,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName(user),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.userID,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                        if (user.userExtendedData.isNotEmpty)
                          Text(
                            user.userExtendedData,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black45,
                              fontSize: 11,
                            ),
                          ),
                        const SizedBox(height: 3),
                        Text(
                          _applicationDirectionLabel(application.type),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                        if (application.wording.isNotEmpty)
                          Text(
                            application.wording,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 88,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _StatusBadge(
                          type: application.type,
                          state: application.state,
                        ),
                        const Spacer(),
                        if (application.updateTime > 0)
                          Text(
                            '更新 ${_formatCompactTimestamp(application.updateTime)}',
                            style: const TextStyle(
                              color: Colors.black38,
                              fontSize: 10,
                            ),
                          ),
                        Text(
                          '创建 ${_formatCompactTimestamp(application.createTime)}',
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_canRespond)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: isProcessing ? null : onReject,
                    child: const Text('拒绝'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: isProcessing ? null : onAccept,
                    child:
                        isProcessing
                            ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Text('接受'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ZIMFriendApplicationType type;
  final ZIMFriendApplicationState state;

  const _StatusBadge({required this.type, required this.state});

  @override
  Widget build(BuildContext context) {
    final isSent = type == ZIMFriendApplicationType.sent;
    final (label, color) = switch (state) {
      ZIMFriendApplicationState.waiting => (
        isSent ? '等待对方处理' : '待我处理',
        Colors.orange,
      ),
      ZIMFriendApplicationState.accepted => (
        isSent ? '对方已接受' : '我已接受',
        Colors.green,
      ),
      ZIMFriendApplicationState.rejected => (
        isSent ? '对方已拒绝' : '我已拒绝',
        Colors.redAccent,
      ),
      ZIMFriendApplicationState.expired => ('已过期', Colors.grey),
      ZIMFriendApplicationState.disabled => ('已失效', Colors.grey),
      ZIMFriendApplicationState.unknown => ('未知', Colors.blueGrey),
    };
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11)),
    );
  }
}

class _ApplicationFooter extends StatelessWidget {
  final bool isEmpty;
  final bool hasMore;
  final bool isLoadingMore;
  final String loadMoreError;
  final VoidCallback onRetry;

  const _ApplicationFooter({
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
        padding: EdgeInsets.symmetric(vertical: 72),
        child: Column(
          children: [
            Icon(Icons.person_add_disabled, size: 54, color: Colors.black26),
            SizedBox(height: 12),
            Text('暂无好友申请', style: TextStyle(color: Colors.black45)),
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
          hasMore ? '继续上滑加载更多' : '已展示全部申请',
          style: const TextStyle(color: Colors.black38, fontSize: 12),
        ),
      ),
    );
  }
}

class _ApplicationLoadError extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ApplicationLoadError({required this.error, required this.onRetry});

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

String _displayName(ZIMUserInfo user) {
  return user.userName.isNotEmpty ? user.userName : user.userID;
}

String _applicationDirectionLabel(ZIMFriendApplicationType type) {
  return switch (type) {
    ZIMFriendApplicationType.received => '对方向我发送了好友申请',
    ZIMFriendApplicationType.sent => '我向对方发送了好友申请',
    ZIMFriendApplicationType.both => '我与对方互相发送了好友申请',
    ZIMFriendApplicationType.none => '无申请方向',
    ZIMFriendApplicationType.unknown => '未知申请方向',
  };
}

String _formatCompactTimestamp(int timestamp) {
  if (timestamp <= 0) return '—';
  final milliseconds = timestamp < 100000000000 ? timestamp * 1000 : timestamp;
  return DateFormat(
    'MM-dd HH:mm',
  ).format(DateTime.fromMillisecondsSinceEpoch(milliseconds));
}

String _errorMessage(Object error) {
  if (error is PlatformException) {
    return '${error.code}: ${error.message ?? 'SDK 调用失败'}';
  }
  return error.toString();
}
