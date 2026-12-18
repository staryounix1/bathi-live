import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/input_dialog.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/simple_toast.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/multi_line_input_dialog.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/providers/community/selected_community_id_provider.dart';
import 'package:zego_zim_example/view_models/community/community_full_info_view_model.dart';
import 'package:zego_zim_example/view_models/community/visitor_community_list_view_model.dart';
import 'package:zego_zim_example/views/conversation/view/conversation_list_view.dart';
import 'package:zego_zim_example/views/widget/expandable_attrs_card.dart';
import 'package:zego_zim_example/views/widget/attribute_tag_editor_bar.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';
import 'package:zego_zim_example/views/widget/svg_avatar_picker.dart';
import 'package:zego_zim_example/views/widget/name_and_id_switcher.dart';

class CommunityShowFullInfoView extends ConsumerWidget {
  final void Function(ConversationModel conversation, String communityID)?
      onTapEnterChannel;
  final void Function(String communityID)? onTapShowMoreMember;
  final void Function()? onTapCreateChannel;
  final void Function(String communityID)? onTapReviewApplications;

  const CommunityShowFullInfoView({
    required this.onTapEnterChannel,
    required this.onTapShowMoreMember,
    this.onTapCreateChannel,
    this.onTapReviewApplications,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedID = ref.watch(selectedCommunityIDProvider);
    if (selectedID == '') {
      return const Center(child: Text('选择你要打开的社群...'));
    }
    final vm = ref.read(
      communityFullInfoViewModelProvider(selectedID).notifier,
    );
    final communityFullInfoAsync = ref.watch(
      communityFullInfoViewModelProvider(selectedID),
    );

    return communityFullInfoAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('加载失败：$err')),
      data: (CommunityFullInfoModel info) {
        return Column(
          children: [
            _buildCommunityInfoSection(info, ref), // 顶部不可滑动
            AttributeTagEditorBar(
              title: '社群扩展属性',
              attributes: info.communityAttributes,
              onSubmit: (updatedMap, delKeys) {
                print('新增和修改: $updatedMap, 删除: $delKeys');
                if (updatedMap.isNotEmpty) {
                  vm
                      .setCommunityAttributes(updatedMap)
                      .then((value) => _handleVMCallSuccess(ref.context))
                      .catchError(
                        (error) => _handleVMCallFailed(ref.context, error),
                      );
                } else if (delKeys.isNotEmpty) {
                  vm
                      .deleteCommunityAttributes(delKeys)
                      .then((value) => _handleVMCallSuccess(ref.context))
                      .catchError(
                        (error) => _handleVMCallFailed(ref.context, error),
                      );
                }
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              // 下方占满剩余区域，内部滑动
              child: ConversationListView(
                isDoNotDisturb: info.isDoNotDisturb,
                onTap: (conversation) {
                  print(
                    '点击的会话名：${conversation.conversationName}, 会话 ID：${conversation.conversationID}，社群 ID：$selectedID',
                  );
                  if (onTapEnterChannel != null) {
                    onTapEnterChannel!(conversation, selectedID);
                  }
                },
                communityID: selectedID,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCommunityInfoSection(
    CommunityFullInfoModel info,
    WidgetRef ref,
  ) {
    // 游客社群是 demo 自己在内存里记的，SDK 的已加入列表里没有它
    final isVisitor = ref
        .watch(visitorCommunityListProvider.notifier)
        .isVisitorCommunity(info.communityID);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade300,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SVGNetworkAvatar(
                avatarUrl: info.communityAvatarUrl,
                displayName: info.communityName,
                type: AvatarType.group,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NameAndIDSwitcher(
                  name: info.communityName,
                  id: info.communityID,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            info.communityNotice.isNotEmpty ? info.communityNotice : '暂无公告',
            style: const TextStyle(color: Colors.white),
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '社群创建者：${info.creatorUserID}, 创建时间：${formatTimestamp(info.createTime)}',
                  style: const TextStyle(color: Colors.white),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 16, color: Colors.white),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '加入模式：${_joinModeText(info.joinMode)}',
                    style: const TextStyle(color: Colors.white),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center, // 关键：垂直居中对齐
            children: [
              const Icon(Icons.people_alt, size: 16, color: Colors.white),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2), // 细调文本偏移
                  child: Text(
                    '当前社群人数：${_formatMemberCount(info.currentMemberCount)}',
                    style: const TextStyle(color: Colors.white),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _buildCommunityMemberEntryButton(ref.context, info.communityID),
              // 免打扰和社群管理都是成员 / 管理员的操作，游客不提供入口。
              // 游客仍然能看社群公共信息、频道列表和消息列表。
              if (!isVisitor) ...[
                _buildCommunityDNDButton(ref.context, info, ref),
                _buildCommunitySettingsButton(ref),
              ],
            ],
          ),
          const SizedBox(height: 4),
          _buildVisitorAccessRow(info, isVisitor),
        ],
      ),
    );
  }

  /// 游客可见范围：条数 / 时间区间。
  /// 游客自己看到的是「我能看到多少」，成员看到的是「游客能看到多少」。
  Widget _buildVisitorAccessRow(CommunityFullInfoModel info, bool isVisitor) {
    final count = info.visitorFetchMessageCount;
    final duration = info.visitorFetchMessageDuration;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          isVisitor ? Icons.visibility_outlined : Icons.groups_outlined,
          size: 16,
          color: Colors.white,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '${isVisitor ? '我' : '游客'}可见范围：'
              '${count > 0 ? '$count 条' : '条数未设置'}、'
              '${duration > 0 ? _durationText(duration) : '时间未设置'}',
              style: const TextStyle(color: Colors.white),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ),
      ],
    );
  }

  String _durationText(int seconds) {
    if (seconds % 86400 == 0) return '最近 ${seconds ~/ 86400} 天';
    if (seconds % 3600 == 0) return '最近 ${seconds ~/ 3600} 小时';
    if (seconds % 60 == 0) return '最近 ${seconds ~/ 60} 分钟';
    return '最近 $seconds 秒';
  }

  String _joinModeText(ZIMCommunityJoinMode mode) {
    switch (mode) {
      case ZIMCommunityJoinMode.any:
        return '自由加入';
      case ZIMCommunityJoinMode.auth:
        return '审核加入';
      case ZIMCommunityJoinMode.forbid:
        return '禁止加入';
    }
  }

  Widget _buildSimpleAttributeSummary(
    Map<String, String> attributes,
    BuildContext context,
  ) {
    final displayEntries = attributes.entries.take(3).toList();
    return InkWell(
      onTap: () {
        /*Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CommunityAttributesDetailPage(
              communityID: info.communityID,
              initialAttributes: attributes,
            ),
          ),
        );*/
      },
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('社群扩展信息', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...displayEntries.map((e) => Text('${e.key}: ${e.value}')),
            if (attributes.length > displayEntries.length)
              const Text('...查看更多', style: TextStyle(color: Colors.blue)),
          ],
        ),
      ),
    );
  }

  /*Widget _buildCommunityDNDButton(
      BuildContext context,
      CommunityFullInfoModel info,
      WidgetRef ref,
      ) {
    final vm = ref.read(communityFullInfoViewModelProvider(info.communityID).notifier);

    final isDoNotDisturb = info.isDoNotDisturb;

    return IconButton(
      tooltip: isDoNotDisturb ? '取消全局免打扰' : '开启全局免打扰',
      icon: Icon(
        isDoNotDisturb ? Icons.notifications_off : Icons.notifications_active,
        color: Colors.white,
      ),
      onPressed: () async {
        final newValue = !isDoNotDisturb;

        try {
          await vm.setCommunityNotificationStatus(newValue ? ZIMCommunityMessageNotificationStatus.doNotDisturb : ZIMCommunityMessageNotificationStatus.notify);
          _handleVMCallSuccess(context);
        } catch (e) {
          _handleVMCallFailed(context, e);
        }
      },
    );
  }*/
  Widget _buildCommunityDNDButton(
    BuildContext context,
    CommunityFullInfoModel info,
    WidgetRef ref,
  ) {
    final vm = ref.read(
      communityFullInfoViewModelProvider(info.communityID).notifier,
    );
    final isDoNotDisturb = info.isDoNotDisturb;

    return Tooltip(
      message: isDoNotDisturb ? '关闭社群全局免打扰' : '开启社群全局免打扰',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          hoverColor: Colors.white24,
          onTap: () async {
            final newValue = !isDoNotDisturb;
            try {
              await vm.setCommunityNotificationStatus(
                newValue
                    ? ZIMCommunityMessageNotificationStatus.doNotDisturb
                    : ZIMCommunityMessageNotificationStatus.notify,
              );
              _handleVMCallSuccess(context);
            } catch (e) {
              _handleVMCallFailed(context, e);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Icon(
              isDoNotDisturb
                  ? Icons.notifications_off
                  : Icons.notifications_active,
              size: 16,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /*Widget _buildCommunitySettingsButton(WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: '社群管理',
      icon: const Icon(Icons.settings, color: Colors.white),
      color: Colors.white,
      onSelected: (value) {
        _handleSelectPopupItem(ref, value);
      },
      itemBuilder: (BuildContext context) => [
        const PopupMenuItem<String>(
          value: 'updateCommunityName',
          child: Text('修改社群名'),
        ),
        const PopupMenuItem<String>(
          value: 'updateCommunityAvatarUrl',
          child: Text('修改社群头像'),
        ),
        const PopupMenuItem<String>(
          value: 'updateCommunityNotice',
          child: Text('修改社群公告'),
        ),
        const PopupMenuItem<String>(
          value: 'createCommunityChannel',
          child: Text('创建社群频道'),
        ),
      ],
    );
  }*/
  Widget _buildCommunitySettingsButton(WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: '社群管理',
      padding: EdgeInsets.zero, // 移除默认 padding
      icon: const Icon(Icons.settings, size: 16, color: Colors.white),
      color: Colors.white,
      onSelected: (value) => _handleSelectPopupItem(ref, value),
      itemBuilder: (BuildContext context) => const [
        PopupMenuItem(value: 'updateCommunityName', child: Text('修改社群名')),
        PopupMenuItem(
          value: 'updateCommunityAvatarUrl',
          child: Text('修改社群头像'),
        ),
        PopupMenuItem(
          value: 'updateCommunityNotice',
          child: Text('修改社群公告'),
        ),
        PopupMenuItem(
          value: 'updateCommunityJoinMode',
          child: Text('修改加入模式'),
        ),
        PopupMenuItem(
          value: 'updateVisitorFetchCount',
          child: Text('设置游客可见条数'),
        ),
        PopupMenuItem(
          value: 'updateVisitorFetchDuration',
          child: Text('设置游客可见时间区间'),
        ),
        PopupMenuItem(
          value: 'reviewApplications',
          child: Text('入群申请审核'),
        ),
        PopupMenuItem(
          value: 'createCommunityChannel',
          child: Text('创建社群频道'),
        ),
      ],
    );
  }

  /*Widget _buildCommunityMemberEntryButton(BuildContext context,
      String communityID) {
    return IconButton(
      tooltip: '查询社群成员详情',
      icon: const Icon(Icons.chevron_right, color: Colors.white),
      onPressed: () {
        onTapShowMoreMember?.call(communityID);
      },
    );
  }*/
  Widget _buildCommunityMemberEntryButton(
    BuildContext context,
    String communityID,
  ) {
    return Tooltip(
      message: '查看社群成员详情',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          hoverColor: Colors.white24,
          onTap: () => onTapShowMoreMember?.call(communityID),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Icon(Icons.chevron_right, size: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }

  void _handleSelectPopupItem(WidgetRef ref, String value) {
    final selectedID = ref.read(selectedCommunityIDProvider);
    final vm = ref.read(
      communityFullInfoViewModelProvider(selectedID).notifier,
    );
    switch (value) {
      case 'updateCommunityName':
        showDialog(
          context: ref.context,
          builder: (_) => InputDialog(
            title: '请输入新社群名',
            initialValue: '',
            onConfirm: (value) {
              vm
                  .updateCommunityName(value)
                  .then((value) => _handleVMCallSuccess(ref.context))
                  .catchError(
                    (error) => _handleVMCallFailed(ref.context, error),
                  );
            },
          ),
        );
        break;
      case 'updateCommunityAvatarUrl':
        showDialog(
          context: ref.context,
          barrierDismissible: true,
          builder: (_) => SvgAvatarPicker(
            avatarType: AvatarType.group,
            avatarCount: 16,
            onConfirmed: (seed) {
              vm
                  .updateCommunityAvatarUrl(seed)
                  .then((value) => _handleVMCallSuccess(ref.context))
                  .catchError(
                    (error) => _handleVMCallFailed(ref.context, error),
                  );
            },
          ),
        );
        break;
      case 'updateCommunityNotice':
        showMultiLineInputDialog(
          context: ref.context,
          title: '请输入新的社群公告',
          initialValue: '',
        ).then(
          (value) => {
            if (value != null && value.isNotEmpty)
              {
                vm
                    .updateCommunityNotice(value)
                    .then((value) => _handleVMCallSuccess(ref.context))
                    .catchError(
                      (error) => _handleVMCallFailed(ref.context, error),
                    ),
              },
          },
        );
        break;
      case 'updateCommunityJoinMode':
        showDialog<ZIMCommunityJoinMode>(
          context: ref.context,
          builder: (dialogContext) => SimpleDialog(
            title: const Text('请选择新的加入模式'),
            children: [
              for (final mode in ZIMCommunityJoinMode.values)
                SimpleDialogOption(
                  onPressed: () => Navigator.of(dialogContext).pop(mode),
                  child: Text(_joinModeText(mode)),
                ),
            ],
          ),
        ).then(
          (mode) => {
            if (mode != null)
              {
                vm
                    .updateCommunityJoinMode(mode)
                    .then((value) => _handleVMCallSuccess(ref.context))
                    .catchError(
                      (error) => _handleVMCallFailed(ref.context, error),
                    ),
              },
          },
        );
        break;
      case 'updateVisitorFetchCount':
        showDialog(
          context: ref.context,
          builder: (_) => InputDialog(
            title: '游客可拉取的消息条数（例如 50）',
            initialValue: '',
            onConfirm: (value) {
              final count = int.tryParse(value.trim());
              if (count == null) return;
              vm
                  .updateVisitorFetchMessageCount(count)
                  .then((_) => _handleVMCallSuccess(ref.context))
                  .catchError(
                    (error) => _handleVMCallFailed(ref.context, error),
                  );
            },
          ),
        );
        break;
      case 'updateVisitorFetchDuration':
        showDialog(
          context: ref.context,
          builder: (_) => InputDialog(
            title: '游客可拉取的消息时间区间（秒，例如 86400 为一天）',
            initialValue: '',
            onConfirm: (value) {
              final duration = int.tryParse(value.trim());
              if (duration == null) return;
              vm
                  .updateVisitorFetchMessageDuration(duration)
                  .then((_) => _handleVMCallSuccess(ref.context))
                  .catchError(
                    (error) => _handleVMCallFailed(ref.context, error),
                  );
            },
          ),
        );
        break;
      case 'reviewApplications':
        onTapReviewApplications?.call(selectedID);
        break;
      case 'createCommunityChannel':
        onTapCreateChannel?.call();
        break;
    }
  }

  String formatTimestamp(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final formatter = DateFormat('yy-MM-dd');
    return formatter.format(date);
  }

  String _formatMemberCount(int count) {
    if (count >= 10000) {
      final wCount = (count / 10000).floor();
      return '${wCount}W+';
    } else {
      return count.toString();
    }
  }

  void _handleVMCallSuccess(BuildContext context) {
    showSimpleToast(context, 'API 调用成功');
  }

  void _handleVMCallFailed(BuildContext context, Object error) {
    if (error is PlatformException) {
      showSimpleToast(context, 'API 调用失败，错误：${error.code}: ${error.message}');
    } else {
      print('未知错误: $error');
    }
  }
}
