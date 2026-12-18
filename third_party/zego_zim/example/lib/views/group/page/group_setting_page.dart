import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/group/group_full_info_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/view_models/group/group_full_info_view_model.dart';
import 'package:zego_zim_example/views/group/page/group_show_member_list_page.dart';
import 'package:zego_zim_example/views/message/page/message_search_page.dart';
import 'package:zego_zim_example/views/message/page/message_searched_result_page.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/attribute_tag_editor_bar.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';
import 'package:zego_zim_example/views/widget/svg_avatar_picker.dart';

/// 群设置页，展示内容对标频道设置页（CommunityChannelSettingPage）
class GroupSettingPage extends ConsumerStatefulWidget {
  final ConversationModel conversation;
  final String groupID;

  const GroupSettingPage({
    Key? key,
    required this.conversation,
    required this.groupID,
  }) : super(key: key);

  @override
  ConsumerState createState() => _GroupSettingPageState();
}

class _GroupSettingPageState extends ConsumerState<GroupSettingPage> {
  bool isEditingName = false;
  bool isEditingNotice = false;
  bool? _isEnableSwitch;

  late TextEditingController _nameController;
  late TextEditingController _noticeController;

  late GroupFullInfoViewModel vm;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _noticeController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noticeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncValue = ref.watch(groupFullInfoViewModelProvider(widget.groupID));
    vm = ref.read(groupFullInfoViewModelProvider(widget.groupID).notifier);

    return asyncValue.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text("加载失败: $e $s"))),
      data: (group) {
        if (!isEditingName) {
          _nameController.text = group.groupName;
        }
        if (!isEditingNotice) {
          _noticeController.text = group.groupNotice;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('群设置(${GroupMemberRole.label(group.selfMemberRole)})'),
            centerTitle: true,
          ),
          body: ListView(
            children: [
              const SizedBox(height: 12),

              /// 群 ID（可复制）
              _buildGroupIDRow(group),

              /// 1️⃣ 头像编辑
              _buildAvatarEditor(group),
              const Divider(height: 1),

              /// 2️⃣ 名称编辑
              _buildNameEditor(group),
              const Divider(height: 1),

              /// 3️⃣ 公告编辑
              _buildNoticeEditor(group),
              const Divider(height: 1),

              /// 4️⃣ 属性编辑
              _buildAttributesEditor(group),
              const Divider(height: 1),

              /// 5️⃣ 创建时间
              _buildCreateTimeInfo(group),
              const Divider(height: 1),

              /// 6️⃣ 免打扰
              _buildNotificationStatusSwitch(group),
              const Divider(height: 1),

              /// 7️⃣ 群禁言
              _buildMuteConfigEditor(group),
              const Divider(height: 1),

              /// 8️⃣ 搜索本地消息
              _buildSettingItem(
                context,
                title: '搜索本地消息',
                icon: Icons.search,
                onTap: () {
                  AppNavigator.push(
                    context,
                    MessageSearchPage(
                      onSearch: (config) {
                        AppNavigator.push(
                          context,
                          MessageSearchedResultPage(
                            conversationKey: ConversationKey(
                              widget.conversation.conversationID,
                              widget.conversation.conversationType,
                            ),
                            searchConfig: config,
                          ),
                          toRight: true,
                        );
                      },
                    ),
                    toRight: true,
                  );
                },
              ),
              const Divider(height: 1),

              /// 9️⃣ 群组成员
              _buildSettingItem(
                context,
                title: '群组成员',
                icon: Icons.people_alt_outlined,
                onTap: _onShowMemberList,
              ),
              const Divider(height: 1),

              /// 🔟 群主展示解散群组，其他成员展示离开群组
              _buildSettingItem(
                context,
                title: group.isOwner ? '解散群组' : '离开群组',
                icon: group.isOwner ? Icons.delete_forever : Icons.exit_to_app,
                textColor: Colors.red,
                onTap: () => _confirmQuitGroup(context, group),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // UI 组件（群 ID / 头像 / 名称 / 公告 等）
  // ===========================================================================
  Widget _buildGroupIDRow(GroupFullInfoModel group) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.tag, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: group.groupID));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("已复制群 ID")));
              },
              child: Text(
                "群 ID：${group.groupID}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarEditor(GroupFullInfoModel group) {
    return ListTile(
      title: const Text("群头像", style: TextStyle(fontSize: 16)),
      trailing: SVGNetworkAvatar(
        avatarUrl: group.groupAvatarUrl,
        type: AvatarType.group,
        size: 40,
        displayName: group.groupName,
      ),
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => SvgAvatarPicker(
            avatarType: AvatarType.group,
            avatarCount: 16,
            onConfirmed: (newUrl) async {
              vm
                  .updateGroupAvatarUrl(newUrl)
                  .then((value) => APIErrorDialog.handleAPICallSuccess())
                  .catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );
            },
          ),
        );
      },
    );
  }

  Widget _buildNameEditor(GroupFullInfoModel group) {
    return isEditingName
        ? _buildEditableRow(
            label: "群名称",
            controller: _nameController,
            onCancel: () => setState(() => isEditingName = false),
            onSave: () async {
              final newName = _nameController.text.trim();
              vm
                  .updateGroupName(newName)
                  .then((value) => APIErrorDialog.handleAPICallSuccess())
                  .catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );

              setState(() => isEditingName = false);
            },
          )
        : _buildSettingItem(
            context,
            title: "群名称：${group.groupName}",
            icon: Icons.edit,
            onTap: () => setState(() => isEditingName = true),
          );
  }

  Widget _buildNoticeEditor(GroupFullInfoModel group) {
    return isEditingNotice
        ? _buildEditableRow(
            label: "群公告",
            controller: _noticeController,
            maxLines: 3,
            onCancel: () => setState(() => isEditingNotice = false),
            onSave: () async {
              final newNotice = _noticeController.text.trim();
              vm
                  .updateGroupNotice(newNotice)
                  .then((value) => APIErrorDialog.handleAPICallSuccess())
                  .catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );
              setState(() => isEditingNotice = false);
            },
          )
        : _buildSettingItem(
            context,
            title:
                "群公告：${group.groupNotice.isNotEmpty ? group.groupNotice : "暂无公告"}",
            icon: Icons.edit_note,
            onTap: () => setState(() => isEditingNotice = true),
          );
  }

  Widget _buildAttributesEditor(GroupFullInfoModel group) {
    return AttributeTagEditorBar(
      title: '群扩展属性',
      fontSize: 16,
      attributes: group.groupAttributes,
      onSubmit: (updatedMap, delKeys) {
        print('新增和修改: $updatedMap, 删除: $delKeys');
        if (updatedMap.isNotEmpty) {
          vm
              .setGroupAttributes(updatedMap)
              .then((value) => APIErrorDialog.handleAPICallSuccess())
              .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
        } else if (delKeys.isNotEmpty) {
          vm
              .deleteGroupAttributes(delKeys)
              .then((value) => APIErrorDialog.handleAPICallSuccess())
              .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
        }
      },
    );
  }

  Widget _buildCreateTimeInfo(GroupFullInfoModel group) {
    final dt = DateTime.fromMillisecondsSinceEpoch(group.createTime);
    final timeStr =
        "${dt.year}-${dt.month}-${dt.day} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";

    return ListTile(
      leading: const Icon(Icons.access_time, color: Colors.blueGrey),
      title: Text("创建时间：$timeStr"),
      subtitle: Text("群成员上限：${group.maxMemberCount}"),
    );
  }

  Widget _buildNotificationStatusSwitch(GroupFullInfoModel group) {
    // 只在第一次时，用 conversation 的值初始化一次
    _isEnableSwitch ??= widget.conversation.notificationStatus ==
        ZIMConversationNotificationStatus.doNotDisturb;

    final bool isOn = _isEnableSwitch!;

    return SwitchListTile(
      title: const Text("群组免打扰"),
      secondary: const Icon(Icons.notifications_off_outlined),
      value: isOn,
      onChanged: (value) async {
        setState(() {
          _isEnableSwitch = value;
        });

        final newStatus = value
            ? ZIMConversationNotificationStatus.doNotDisturb
            : ZIMConversationNotificationStatus.notify;

        try {
          await vm.setConversationNotificationStatus(newStatus);
        } catch (error) {
          // 失败了把开关拨回去
          setState(() {
            _isEnableSwitch = !value;
          });
          APIErrorDialog.handleAPICallFailed(error);
        }
      },
    );
  }

  /// 展示当前群禁言状态，并支持点“编辑”
  Widget _buildMuteConfigEditor(GroupFullInfoModel group) {
    final currentMode = group.muteMode;
    // ⚠️ 群的禁言到期时间单位是「秒」（频道那边是毫秒），-1 表示永久禁言
    final int ts = group.mutedExpiredTime;

    String timeText;
    if (currentMode == ZIMGroupMuteMode.none) {
      timeText = '当前未处于禁言状态';
    } else if (ts == -1) {
      timeText = '永久禁言';
    } else if (ts > 0) {
      final expireTime = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
      if (expireTime.isBefore(DateTime.now())) {
        timeText = '当前未处于禁言状态';
      } else {
        final y = expireTime.year.toString().padLeft(4, '0');
        final m = expireTime.month.toString().padLeft(2, '0');
        final d = expireTime.day.toString().padLeft(2, '0');
        final hh = expireTime.hour.toString().padLeft(2, '0');
        final mm = expireTime.minute.toString().padLeft(2, '0');
        timeText = '禁言至：$y-$m-$d $hh:$mm';
      }
    } else {
      timeText = '当前未处于禁言状态';
    }

    String? roleText;
    if (currentMode == ZIMGroupMuteMode.custom && group.mutedRoles.isNotEmpty) {
      final roleNames = group.mutedRoles.map(GroupMemberRole.label).toList();
      roleText = '禁言角色：${roleNames.join("、")}';
    }

    return ListTile(
      leading: const Icon(Icons.volume_off, color: Colors.blueGrey),
      title: Text(
        '群组禁言：${_muteModeLabel(currentMode)}',
        style: const TextStyle(fontSize: 16),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            timeText,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          if (roleText != null) ...[
            const SizedBox(height: 2),
            Text(
              roleText,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ],
      ),
      trailing: TextButton.icon(
        onPressed: () {
          _showMuteConfigDialog(group);
        },
        icon: const Icon(Icons.edit, size: 18),
        label: const Text('编辑'),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueGrey),
      title: Text(
        title,
        style: TextStyle(fontSize: 16, color: textColor ?? Colors.black),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  // ===========================================================================
  // 群成员
  // ===========================================================================
  void _onShowMemberList() {
    AppNavigator.push(
      context,
      GroupShowMemberListPage(groupID: widget.groupID),
      toRight: true,
    );
  }

  // ===========================================================================
  // 解散 / 离开群组
  // ===========================================================================
  void _confirmQuitGroup(BuildContext context, GroupFullInfoModel group) {
    final isOwner = group.isOwner;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isOwner ? "确认解散群组？" : "确认离开群组？"),
        content: Text(
          isOwner ? "此操作不可恢复，将永久删除此群组的所有数据。" : "退出后将不再接收该群组的消息。",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("取消"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);

              final future = isOwner ? vm.dismissGroup() : vm.leaveGroup();
              future
                  .then((value) => APIErrorDialog.handleAPICallSuccess())
                  .catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );

              Navigator.pop(context); // 退出设置页
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("确认"),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 可复用编辑 UI
  // ===========================================================================
  Widget _buildEditableRow({
    required String label,
    required TextEditingController controller,
    required VoidCallback onSave,
    required VoidCallback onCancel,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: "请输入",
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton(onPressed: onSave, child: const Text("保存")),
              const SizedBox(width: 12),
              TextButton(onPressed: onCancel, child: const Text("取消")),
            ],
          ),
        ],
      ),
    );
  }

  String _muteModeLabel(ZIMGroupMuteMode mode) {
    switch (mode) {
      case ZIMGroupMuteMode.none:
        return '未禁言';
      case ZIMGroupMuteMode.normal:
        return '普通禁言（仅群主和管理员可发言）';
      case ZIMGroupMuteMode.all:
        return '全员禁言';
      case ZIMGroupMuteMode.custom:
        return '自定义禁言';
    }
  }

  void _showMuteConfigDialog(GroupFullInfoModel group) {
    ZIMGroupMuteMode tempMode = group.muteMode;
    Set<int> tempRoles = Set<int>.from(group.mutedRoles);

    // 默认时长（秒）：-1 保持永久禁言，其余按剩余时间回填
    int defaultDuration = 0;
    final ts = group.mutedExpiredTime;
    if (ts == -1) {
      defaultDuration = -1;
    } else if (ts > 0) {
      final expire = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
      final now = DateTime.now();
      if (expire.isAfter(now)) {
        defaultDuration =
            ((expire.millisecondsSinceEpoch - now.millisecondsSinceEpoch) / 1000)
                .round();
      }
    }

    final durationController = TextEditingController(
      text: defaultDuration.toString(),
    );

    const roleOptions = [
      {'value': GroupMemberRole.owner, 'label': '群主'},
      {'value': GroupMemberRole.admin, 'label': '管理员'},
      {'value': GroupMemberRole.member, 'label': '普通成员'},
    ];

    String modeLabel(ZIMGroupMuteMode mode) {
      return mode == ZIMGroupMuteMode.none ? '解除禁言' : _muteModeLabel(mode);
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: const Text('设置群组禁言'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '禁言模式',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButton<ZIMGroupMuteMode>(
                      value: tempMode,
                      isExpanded: true,
                      onChanged: (mode) {
                        if (mode == null) return;
                        setStateDialog(() {
                          tempMode = mode;
                          if (mode != ZIMGroupMuteMode.custom) {
                            tempRoles.clear();
                          }
                        });
                      },
                      items: ZIMGroupMuteMode.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                modeLabel(m),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          )
                          .toList(),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      '禁言时长（秒）',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(),
                        hintText: '-1 表示永久禁言，上限 604800（7 天）',
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (tempMode == ZIMGroupMuteMode.custom) ...[
                      const Text(
                        '不可发言的角色',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: roleOptions.map((role) {
                          final int value = role['value'] as int;
                          final String label = role['label'] as String;
                          final bool selected = tempRoles.contains(value);
                          return FilterChip(
                            label: Text(label),
                            selected: selected,
                            onSelected: (isSelected) {
                              setStateDialog(() {
                                if (isSelected) {
                                  tempRoles.add(value);
                                } else {
                                  tempRoles.remove(value);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final duration =
                        int.tryParse(durationController.text.trim()) ?? -1;

                    final cfg = ZIMGroupMuteConfig(
                      mode: tempMode,
                      duration: duration,
                      roles: tempMode == ZIMGroupMuteMode.custom
                          ? tempRoles.toList()
                          : <int>[],
                    );

                    vm
                        .muteGroup(tempMode != ZIMGroupMuteMode.none, cfg)
                        .then((_) => APIErrorDialog.handleAPICallSuccess())
                        .catchError(
                          (error) => APIErrorDialog.handleAPICallFailed(error),
                        )
                        .whenComplete(() {
                      Navigator.of(ctx).pop();
                    });
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
