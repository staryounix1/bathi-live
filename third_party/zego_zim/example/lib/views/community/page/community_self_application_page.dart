import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/view_models/community/community_self_application_list_view_model.dart';

/// 我的入群申请页面：
/// 进入时先注册变更监听，再按页查询（申请时间从新到旧）；
/// 滚动到底部附近时自动加载下一页，事件增量与查询结果实时合并展示。
class CommunitySelfApplicationPage extends ConsumerStatefulWidget {
  const CommunitySelfApplicationPage({super.key});

  @override
  ConsumerState<CommunitySelfApplicationPage> createState() =>
      _CommunitySelfApplicationPageState();
}

class _CommunitySelfApplicationPageState
    extends ConsumerState<CommunitySelfApplicationPage> {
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
          .read(communitySelfApplicationListViewModelProvider.notifier)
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
        .read(communitySelfApplicationListViewModelProvider.notifier)
        .refresh();
    if (mounted) {
      setState(() => _hasMore = ref
          .read(communitySelfApplicationListViewModelProvider.notifier)
          .hasMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    final applicationsAsync = ref.watch(
      communitySelfApplicationListViewModelProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的入群申请'),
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
                '暂无申请记录\n通过「申请入群」发送的申请会展示在这里',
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
              return _buildApplicationItem(
                info,
                onCancel: info.state == ZIMCommunityApplicationState.waiting
                    ? () => _onCancel(context, ref, info)
                    : null,
              );
            },
          );
        },
      ),
    );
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

  Future<void> _onCancel(
    BuildContext context,
    WidgetRef ref,
    ZIMCommunityApplicationInfo info,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('撤销申请'),
        content: Text(
          '确定撤销对「${info.communityInfo.communityName.isNotEmpty ? info.communityInfo.communityName : info.communityInfo.communityID}」的入群申请吗？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('撤销'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    try {
      await ref
          .read(communitySelfApplicationListViewModelProvider.notifier)
          .cancel(info);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('撤销失败：$e')),
        );
      }
    }
  }

  Widget _buildApplicationItem(
    ZIMCommunityApplicationInfo info, {
    VoidCallback? onCancel,
  }) {
    return ListTile(
      leading: _buildAvatar(info),
      trailing: onCancel == null
          ? null
          : TextButton(onPressed: onCancel, child: const Text('撤销')),
      title: Row(
        children: [
          Expanded(
            child: Text(
              info.communityInfo.communityName.isNotEmpty
                  ? info.communityInfo.communityName
                  : info.communityInfo.communityID,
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
            '社群ID：${info.communityInfo.communityID} · ${_typeText(info.type)}',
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

  Widget _buildAvatar(ZIMCommunityApplicationInfo info) {
    return CircleAvatar(
      backgroundColor: Colors.blue.shade100,
      child: Text(
        (info.communityInfo.communityName.isNotEmpty ? info.communityInfo.communityName : info.communityInfo.communityID)
            .characters
            .first,
        style: const TextStyle(color: Colors.blue),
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
      default:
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
