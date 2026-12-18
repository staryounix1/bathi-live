import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/view_models/community/community_application_list_view_model.dart';

/// 社群入群申请审核页面（群主/管理员视角）：
/// 按申请时间从新到旧分页展示；待审核的申请可同意/拒绝；
/// 通过 onCommunityApplicationListChanged 事件实时合并增量变更。
class CommunityApplicationPage extends ConsumerStatefulWidget {
  final String communityID;

  const CommunityApplicationPage({super.key, required this.communityID});

  @override
  ConsumerState<CommunityApplicationPage> createState() =>
      _CommunityApplicationPageState();
}

class _CommunityApplicationPageState
    extends ConsumerState<CommunityApplicationPage> {
  final ScrollController _scrollController = ScrollController();

  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isLoadingMore) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _tryLoadMore();
    }
  }

  Future<void> _tryLoadMore() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);
    try {
      final hasMore = await ref
          .read(communityApplicationListViewModelProvider(widget.communityID)
              .notifier)
          .loadMore();
      if (!mounted) return;
      setState(() => _hasMore = hasMore);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载更多失败：$e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  Future<void> _onRefresh() async {
    await ref
        .read(communityApplicationListViewModelProvider(widget.communityID)
            .notifier)
        .refresh();
    if (mounted) {
      setState(() => _hasMore = ref
          .read(communityApplicationListViewModelProvider(widget.communityID)
              .notifier)
          .hasMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    final applicationsAsync = ref.watch(
      communityApplicationListViewModelProvider(widget.communityID),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('入群申请审核'),
        actions: [
          IconButton(
            tooltip: '刷新',
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
          ),
        ],
      ),
      body: applicationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('加载失败：$err')),
        data: (applications) {
          if (applications.isEmpty) {
            return const Center(
              child: Text(
                '暂无申请记录\n收到的新申请会展示在这里',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
          return ListView.separated(
            controller: _scrollController,
            // 末尾多占一项作为加载更多 footer
            itemCount: applications.length + 1,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= applications.length) {
                return _buildLoadMoreFooter();
              }
              final info = applications[index];
              final isWaiting =
                  info.state == ZIMCommunityApplicationState.waiting;
              return _buildApplicationItem(
                info,
                actions: isWaiting
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () => _onReview(context, info, false),
                            child: const Text('拒绝'),
                          ),
                          TextButton(
                            onPressed: () => _onReview(context, info, true),
                            child: const Text('同意'),
                          ),
                        ],
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _onReview(
    BuildContext context,
    ZIMCommunityApplicationInfo info,
    bool isAccept,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isAccept ? '同意申请' : '拒绝申请'),
        content: Text(
          '确定${isAccept ? '同意' : '拒绝'}「${info.applyUser.userName.isNotEmpty ? info.applyUser.userName : info.applyUser.userID}」加入该社群吗？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isAccept ? '同意' : '拒绝'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    try {
      final vm = ref.read(
        communityApplicationListViewModelProvider(widget.communityID).notifier,
      );
      if (isAccept) {
        await vm.accept(info);
      } else {
        await vm.reject(info);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('审核操作失败：$e')));
      }
    }
  }

  Widget _buildLoadMoreFooter() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (!_hasMore) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(
          child: Text('没有更多数据了', style: TextStyle(color: Colors.grey)),
        ),
      );
    }
    return const SizedBox(height: 40);
  }

  Widget _buildApplicationItem(
    ZIMCommunityApplicationInfo info, {
    Widget? actions,
  }) {
    final applicant = info.applyUser.userName.isNotEmpty
        ? info.applyUser.userName
        : info.applyUser.userID;
    return ListTile(
      leading: _buildAvatar(applicant),
      trailing: actions,
      title: Row(
        children: [
          Expanded(
            child: Text(
              applicant,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          _buildStateBadge(info.state),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Text(
            '用户ID：${info.applyUser.userID} · ${_typeText(info.type)}',
            style: const TextStyle(fontSize: 12),
          ),
          if (info.wording.isNotEmpty)
            Text(
              '附言：${info.wording}',
              style: const TextStyle(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 2),
          Text(
            '申请时间：${_formatTime(info.createTime)}'
            '${info.state == ZIMCommunityApplicationState.waiting ? '' : ' · 更新：${_formatTime(info.updateTime)}'}'
            '${(info.operatedUserID ?? '').isNotEmpty ? ' · 操作者：${info.operatedUserID}' : ''}',
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String name) {
    return CircleAvatar(
      backgroundColor: Colors.green.shade100,
      child: Text(
        name.characters.first,
        style: const TextStyle(color: Colors.green),
      ),
    );
  }

  Widget _buildStateBadge(ZIMCommunityApplicationState state) {
    Color color;
    String text;
    switch (state) {
      case ZIMCommunityApplicationState.waiting:
        color = Colors.orange;
        text = '等待审核';
        break;
      case ZIMCommunityApplicationState.accepted:
        color = Colors.green;
        text = '已通过';
        break;
      case ZIMCommunityApplicationState.rejected:
        color = Colors.red;
        text = '已拒绝';
        break;
      case ZIMCommunityApplicationState.expired:
        color = Colors.grey;
        text = '已过期';
        break;
      case ZIMCommunityApplicationState.disabled:
        color = Colors.blueGrey;
        text = '已禁用';
        break;
      case ZIMCommunityApplicationState.cancelled:
        color = Colors.grey;
        text = '已取消';
        break;
      case ZIMCommunityApplicationState.joined:
        color = Colors.teal;
        text = '已入群';
        break;
      case ZIMCommunityApplicationState.unknown:
        color = Colors.grey;
        text = '未知';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12)),
    );
  }

  String _typeText(ZIMCommunityApplicationType type) {
    switch (type) {
      case ZIMCommunityApplicationType.join:
        return '主动申请';
      case ZIMCommunityApplicationType.invite:
        return '受邀加入';
      case ZIMCommunityApplicationType.beInvite:
        return '待确认邀请';
      default:
        return '未知类型';
    }
  }

  String _formatTime(int milliseconds) {
    final date = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)} ${two(date.hour)}:${two(date.minute)}';
  }
}
