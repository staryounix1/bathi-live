import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/modules/group_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';

/// 群申请列表查询页（功能测试用）。
///
/// 两个入口均「服务端优先」：SDK 先同步增量并合并入库，再从本地分页返回；
/// 服务端查询失败时降级返回本地数据（成功码），后台退避重试直到成功一次，
/// 数据补齐后经 onGroupApplicationListChanged / onGroupApplicationUpdated 事件通知。
///
/// - 个人申请表：本人入群申请（join）、收到的被邀请记录（beInvite）、
///   本人发出的邀请（invite）；
/// - 指定群审核表：仅该群的入群申请（join），管理员视角；
/// - nextFlag 为 0 表示已到末页；waiting 超过有效期的记录由 SDK 本地标为 expired。
class GroupApplyListPage extends ConsumerStatefulWidget {
  const GroupApplyListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<GroupApplyListPage> createState() => _GroupApplyListPageState();
}

class _GroupApplyListPageState extends ConsumerState<GroupApplyListPage> {
  IGroupService? _groupService;

  final TextEditingController _groupIDController = TextEditingController();
  final int _pageCount = 20;

  /// 当前查询模式：true = 个人申请表；false = 指定群审核表
  bool _querySelf = true;

  List<ZIMGroupApplicationInfo> _applications = [];
  int? _nextFlag;
  bool _loading = false;
  bool _hasQueried = false;
  String _lastActionDesc = '';

  @override
  void initState() {
    super.initState();
    _groupService = ref.read(ZIMSDKServiceProvider).getGroupService();
  }

  @override
  void dispose() {
    _groupIDController.dispose();
    super.dispose();
  }

  Future<void> _query({bool isRefresh = true}) async {
    if (_loading) {
      return;
    }
    if (!_querySelf && _groupIDController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先填写 groupID')),
      );
      return;
    }

    setState(() {
      _loading = true;
      _lastActionDesc = _querySelf ? '查询个人申请表' : '查询群 ${_groupIDController.text} 审核表';
    });

    try {
      final ret = _querySelf
          ? await _groupService!.querySelfGroupApplicationList(
              count: _pageCount, nextFlag: isRefresh ? null : _nextFlag)
          : await _groupService!.queryGroupApplicationListByGroupID(
              groupID: _groupIDController.text.trim(),
              count: _pageCount,
              nextFlag: isRefresh ? null : _nextFlag);

      setState(() {
        if (isRefresh) {
          _applications = ret.item1;
        } else {
          _applications.addAll(ret.item1);
        }
        _nextFlag = ret.item2;
        _hasQueried = true;
      });
      APIErrorDialog.handleAPICallSuccess();
    } catch (e) {
      APIErrorDialog.handleAPICallFailed(e);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('群申请列表（个人表 / 群审核表）'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ChoiceChip(
                  label: const Text('个人申请表'),
                  selected: _querySelf,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _querySelf = true;
                        _applications = [];
                        _nextFlag = null;
                        _hasQueried = false;
                      });
                    }
                  },
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: const Text('指定群审核表'),
                  selected: !_querySelf,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _querySelf = false;
                        _applications = [];
                        _nextFlag = null;
                        _hasQueried = false;
                      });
                    }
                  },
                ),
              ],
            ),
            if (!_querySelf)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(
                  controller: _groupIDController,
                  decoration: const InputDecoration(
                    labelText: 'groupID',
                    hintText: '输入要查询审核表的群 ID',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _loading ? null : () => _query(isRefresh: true),
                  child: const Text('查询'),
                ),
                const SizedBox(width: 12),
                if (_nextFlag != null)
                  OutlinedButton(
                    onPressed: _loading ? null : () => _query(isRefresh: false),
                    child: const Text('下一页'),
                  ),
                const Spacer(),
                if (_loading) const CircularProgressIndicator(strokeWidth: 2),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _hasQueried
                  ? '$_lastActionDesc：${_applications.length} 条，'
                      '${_nextFlag == null ? "已到末页" : "还有下一页（nextFlag=$_nextFlag）"}'
                  : '选择查询类型后点击「查询」',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 24),
            Expanded(
              child: _applications.isEmpty
                  ? Center(
                      child: Text(
                        _hasQueried ? '暂无数据' : '尚未查询',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _applications.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) =>
                          _buildItem(_applications[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(ZIMGroupApplicationInfo info) {
    final typeLabel = switch (info.type) {
      ZIMGroupApplicationType.join => '入群申请',
      ZIMGroupApplicationType.invite => '邀请',
      ZIMGroupApplicationType.beInvite => '被邀请',
      _ => info.type.name,
    };
    final (stateLabel, stateColor) = switch (info.state) {
      ZIMGroupApplicationState.waiting => ('等待处理', Colors.orange),
      ZIMGroupApplicationState.accepted => ('已同意', Colors.green),
      ZIMGroupApplicationState.rejected => ('已拒绝', Colors.red),
      ZIMGroupApplicationState.expired => ('已过期', Colors.grey),
      ZIMGroupApplicationState.disabled => ('已禁用', Colors.grey),
      _ => (info.state.name, Colors.grey),
    };
    final created = info.createTime > 0
        ? DateTime.fromMillisecondsSinceEpoch(info.createTime)
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(info.groupInfo.groupID,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Text(info.groupInfo.groupName,
                  style: TextStyle(color: Colors.grey.shade700)),
              const Spacer(),
              Text(typeLabel,
                  style: const TextStyle(color: Colors.blueAccent)),
              const SizedBox(width: 8),
              Text(stateLabel, style: TextStyle(color: stateColor)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '申请人：${info.applyUser.userID}'
            '${info.applyUser.userName.isEmpty ? '' : '（${info.applyUser.userName}）'}'
            '${created != null ? '　创建于 ${created.toLocal()}' : ''}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (info.wording.isNotEmpty)
            Text('留言：${info.wording}',
                style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
