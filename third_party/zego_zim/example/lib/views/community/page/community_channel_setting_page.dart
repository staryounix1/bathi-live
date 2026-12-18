import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/view_models/community/community_channel_full_info_view_model.dart';
import 'package:zego_zim_example/views/message/page/message_search_page.dart';
import 'package:zego_zim_example/views/message/page/message_searched_result_page.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';
import 'package:zego_zim_example/views/widget/svg_avatar_picker.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/views/widget/attribute_tag_editor_bar.dart';
import 'package:zego_zim_example/views/community/page/community_show_member_list_page.dart';

class CommunityChannelSettingPage extends ConsumerStatefulWidget {
  final ConversationModel conversation;
  final String communityID;

  const CommunityChannelSettingPage({
    Key? key,
    required this.conversation,
    required this.communityID,
  }) : super(key: key);

  @override
  ConsumerState createState() => _CommunityChannelSettingPageState();
}

class _CommunityChannelSettingPageState
    extends ConsumerState<CommunityChannelSettingPage> {
  bool isEditingName = false;
  bool isEditingNotice = false;
  bool? _isEnableSwitch;

  late TextEditingController _nameController;
  late TextEditingController _noticeController;
  // 🔊 新增：频道禁言本地状态
  //late TextEditingController _muteDurationController;
  //ZIMCommunityChannelMuteMode _selectedMuteMode = ZIMCommunityChannelMuteMode.none;
  //Set<int> _forbiddenRoles = <int>{};
  //bool _muteConfigInited = false;

  late ChannelFullInfoViewModel vm;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _noticeController = TextEditingController();
    //_muteDurationController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noticeController.dispose();
    //_muteDurationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final key = CommunityChannelKey(
      widget.communityID,
      widget.conversation.conversationID,
    );

    final asyncValue = ref.watch(channelFullInfoViewModelProvider(key));
    vm = ref.read(channelFullInfoViewModelProvider(key).notifier);

    return asyncValue.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text("加载失败: $e $s"))),
      data: (fullInfo) {
        final channel = fullInfo;

        if (!isEditingName) {
          _nameController.text = channel.channelName;
        }
        if (!isEditingNotice) {
          _noticeController.text = channel.channelNotice ?? "";
        }
        // 🔊 只在首次拿到 fullInfo 时初始化一次禁言配置
        /*if (!_muteConfigInited) {
          _selectedMuteMode = channel.muteMode;
          _forbiddenRoles = channel.mutedRoles.toSet();
          _muteConfigInited = true;
        }*/

        final channelTypeText = _getChannelTypeText(channel.channelType);
        return Scaffold(
          appBar: AppBar(
            title: Text('频道设置($channelTypeText)'),
            centerTitle: true,
          ),
          body: ListView(
            children: [
              const SizedBox(height: 12),

              _buildChannelIDRow(channel),

              /// 1️⃣ 头像编辑
              _buildAvatarEditor(key, channel),
              const Divider(height: 1),

              /// 2️⃣ 名称编辑
              _buildNameEditor(key, channel),
              const Divider(height: 1),

              /// 3️⃣ 公告编辑
              _buildNoticeEditor(key, channel),
              const Divider(height: 1),

              /// 属性编辑
              _buildAttributesEditor(key, channel),
              const Divider(height: 1),

              /// 4️⃣ 创建者 + 时间
              _buildCreatorInfo(channel),
              const Divider(height: 1),

              /// 5️⃣ 免打扰
              _buildNotificationStatusSwitch(key, channel),
              const Divider(height: 1),

              /// 6️⃣ 频道禁言
              _buildMuteConfigEditor(key, channel),
              const Divider(height: 1),

              /// 🔵 保留旧逻辑：搜索本地消息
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

              /// 🔵：频道成员
              _buildSettingItem(
                context,
                title: '频道成员',
                icon: Icons.people_alt_outlined,
                onTap: () {
                  AppNavigator.push(
                    context,
                    CommunityShowMemberListPage(
                      communityID: widget.communityID,
                      channelID: widget.conversation.conversationID,
                    ),
                    toRight: true,
                  );
                },
              ),
              const Divider(height: 1),

              /// 🟥 新增解散频道
              _buildSettingItem(
                context,
                title: '解散频道',
                icon: Icons.delete_forever,
                textColor: Colors.red,
                onTap: () {
                  _confirmDestroyChannel(context, key);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // UI 组件（头像 / 名称 / 公告 等）
  // ===========================================================================
  Widget _buildChannelIDRow(CommunityChannelFullInfoModel channel) {
    final channelID = channel.channelID;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.tag, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: channelID));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("已复制频道 ID")));
              },
              child: Text(
                "频道 ID：$channelID",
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

  Widget _buildAvatarEditor(
    CommunityChannelKey key,
    CommunityChannelFullInfoModel channel,
  ) {
    final avatarUrl = channel.channelAvatarUrl ?? "";

    return ListTile(
      title: const Text("频道头像", style: TextStyle(fontSize: 16)),
      trailing: SVGNetworkAvatar(
        avatarUrl: avatarUrl,
        type: AvatarType.identicon,
        size: 40,
        displayName: "",
      ),
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => SvgAvatarPicker(
            avatarType: AvatarType.identicon,
            avatarCount: 16,
            onConfirmed: (newUrl) async {
              vm
                  .updateCommunityChannelAvatarUrl(newUrl)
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

  Widget _buildNameEditor(
    CommunityChannelKey key,
    CommunityChannelFullInfoModel channel,
  ) {
    return isEditingName
        ? _buildEditableRow(
            label: "频道名称",
            controller: _nameController,
            onCancel: () => setState(() => isEditingName = false),
            onSave: () async {
              final newName = _nameController.text.trim();
              vm
                  .updateCommunityChannelName(newName)
                  .then((value) => APIErrorDialog.handleAPICallSuccess())
                  .catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );

              setState(() => isEditingName = false);
            },
          )
        : _buildSettingItem(
            context,
            title: "频道名称：${channel.channelName}",
            icon: Icons.edit,
            onTap: () => setState(() => isEditingName = true),
          );
  }

  Widget _buildNoticeEditor(
    CommunityChannelKey key,
    CommunityChannelFullInfoModel channel,
  ) {
    return isEditingNotice
        ? _buildEditableRow(
            label: "频道公告",
            controller: _noticeController,
            maxLines: 3,
            onCancel: () => setState(() => isEditingNotice = false),
            onSave: () async {
              final newNotice = _noticeController.text.trim();
              vm
                  .updateCommunityChannelNotice(newNotice)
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
                "频道公告：${channel.channelNotice.isNotEmpty == true ? channel.channelNotice : "暂无公告"}",
            icon: Icons.edit_note,
            onTap: () => setState(() => isEditingNotice = true),
          );
  }

  Widget _buildAttributesEditor(
    CommunityChannelKey key,
    CommunityChannelFullInfoModel channel,
  ) {
    return AttributeTagEditorBar(
      title: '频道扩展属性',
      fontSize: 16,
      attributes: channel.channelAttributes,
      onSubmit: (updatedMap, delKeys) {
        print('新增和修改: $updatedMap, 删除: $delKeys');
        if (updatedMap.isNotEmpty) {
          vm
              .setCommunityChannelAttributes(updatedMap)
              .then((value) => APIErrorDialog.handleAPICallSuccess())
              .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
        } else if (delKeys.isNotEmpty) {
          vm
              .deleteCommunityChannelAttributes(delKeys)
              .then((value) => APIErrorDialog.handleAPICallSuccess())
              .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
        }
      },
    );
  }

  Widget _buildCreatorInfo(CommunityChannelFullInfoModel channel) {
    final dt = DateTime.fromMillisecondsSinceEpoch(channel.createTime);
    final timeStr =
        "${dt.year}-${dt.month}-${dt.day} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";

    return ListTile(
      leading: const Icon(Icons.access_time, color: Colors.blueGrey),
      title: Text("创建时间：$timeStr"),
      subtitle: Text("创建者：${channel.creatorUserID}"),
    );
  }

  Widget _buildNotificationStatusSwitch(
    CommunityChannelKey key,
    CommunityChannelFullInfoModel channel,
  ) {
    // 只在第一次时，用 conversation 的值初始化一次
    _isEnableSwitch ??= widget.conversation.notificationStatus ==
        ZIMConversationNotificationStatus.doNotDisturb;

    final bool isOn = _isEnableSwitch!;

    return SwitchListTile(
      title: const Text("频道免打扰"),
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

  /// 展示当前禁言状态（时间戳 → 日期），并支持点“编辑”
  Widget _buildMuteConfigEditor(
    CommunityChannelKey key,
    CommunityChannelFullInfoModel channel,
  ) {
    String _modeLabel(ZIMCommunityChannelMuteMode mode) {
      switch (mode) {
        case ZIMCommunityChannelMuteMode.none:
          return '未禁言';
        case ZIMCommunityChannelMuteMode.normal:
          return '普通禁言（仅群主和管理员可发言）';
        case ZIMCommunityChannelMuteMode.all:
          return '全员禁言';
        case ZIMCommunityChannelMuteMode.custom:
          return '自定义禁言';
      }
    }

    // 1) 当前模式（用 fullInfo 里的值为准）
    final currentMode = channel.muteMode;

    // 2) 解析禁言到期时间
    final now = DateTime.now();
    final int ts = channel.mutedExpiredTime; // 你的字段名

    DateTime? expireTime;
    if (ts > 0) {
      // ⚠️ 如果是“秒”单位改成 *1000
      expireTime = DateTime.fromMillisecondsSinceEpoch(ts);
    }

    String timeText;
    if (currentMode == ZIMCommunityChannelMuteMode.none ||
        expireTime == null ||
        expireTime.isBefore(now)) {
      timeText = '当前未处于禁言状态';
    } else {
      final y = expireTime.year.toString().padLeft(4, '0');
      final m = expireTime.month.toString().padLeft(2, '0');
      final d = expireTime.day.toString().padLeft(2, '0');
      final hh = expireTime.hour.toString().padLeft(2, '0');
      final mm = expireTime.minute.toString().padLeft(2, '0');
      timeText = '禁言至：$y-$m-$d $hh:$mm';
    }

    // 3) 自定义禁言模式下，展示角色列表
    //    ⚠️ 这里假设字段为 channel.mutedRoles（List<int>），请按你的实际字段名替换
    String? roleText;
    if (currentMode == ZIMCommunityChannelMuteMode.custom) {
      final List<int> roles = channel.mutedRoles; // ← 换成你真实的字段

      if (roles.isNotEmpty) {
        String roleName(int v) {
          switch (v) {
            case 1:
              return '群主';
            case 2:
              return '管理员';
            case 3:
              return '普通成员';
            default:
              return '未知角色($v)';
          }
        }

        final roleNames = roles.map(roleName).toList();
        roleText = '禁言角色：${roleNames.join("、")}';
      }
    }

    return ListTile(
      leading: const Icon(Icons.volume_off, color: Colors.blueGrey),
      title: Text(
        '频道禁言：${_modeLabel(currentMode)}',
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
          _showMuteConfigDialog(channel);
        },
        icon: const Icon(Icons.edit, size: 18),
        label: const Text('编辑'),
      ),
    );
  }

  // ===========================================================================
  // 🔵 保留旧逻辑的 Setting Item
  // ===========================================================================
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
  // 🟥 新增：解散频道
  // ===========================================================================
  void _confirmDestroyChannel(BuildContext context, CommunityChannelKey key) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("确认解散频道？"),
        content: const Text("此操作不可恢复，将永久删除此频道的所有数据。"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("取消"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);

              vm.dismissCommunityChannel();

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

  String _getChannelTypeText(ZIMCommunityChannelType channelType) {
    switch (channelType) {
      case ZIMCommunityChannelType.general:
        return '默认频道';
      case ZIMCommunityChannelType.public:
        return '公开频道';
      case ZIMCommunityChannelType.private:
        return '私密频道';
      default:
        return '未知类型频道';
    }
  }

  void _showMuteConfigDialog(CommunityChannelFullInfoModel channel) {
    // 1) 当前模式 / 角色，用 state 里的（之前已经在 data: 时初始化过）
    ZIMCommunityChannelMuteMode tempMode = channel.muteMode;
    Set<int> tempRoles = Set<int>.from(channel.mutedRoles);

    // 2) 计算默认 duration（秒）：
    //    = max(0, (禁言到期时间戳 - 当前时间) / 1000)
    final now = DateTime.now();
    final ts = channel.mutedExpiredTime;
    int defaultDuration = 0;
    if (ts > 0) {
      DateTime expire;
      // 假设 ts 是毫秒
      expire = DateTime.fromMillisecondsSinceEpoch(ts);
      // 如果是秒 → DateTime.fromMillisecondsSinceEpoch(ts * 1000);

      if (expire.isAfter(now)) {
        defaultDuration =
            ((expire.millisecondsSinceEpoch - now.millisecondsSinceEpoch) /
                    1000)
                .round();
      }
    }

    final durationController = TextEditingController(
      text: defaultDuration.toString(),
    );

    // 角色选项，根据你那套角色定义来
    const roleOptions = [
      {'value': 1, 'label': '群主'},
      {'value': 2, 'label': '管理员'},
      {'value': 3, 'label': '普通成员'},
    ];

    String _modeLabel(ZIMCommunityChannelMuteMode mode) {
      switch (mode) {
        case ZIMCommunityChannelMuteMode.none:
          return '解除禁言';
        case ZIMCommunityChannelMuteMode.normal:
          return '普通禁言（仅群主和管理员可发言）';
        case ZIMCommunityChannelMuteMode.all:
          return '全员禁言';
        case ZIMCommunityChannelMuteMode.custom:
          return '自定义禁言';
      }
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: const Text('设置频道禁言'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 模式选择
                    const Text(
                      '禁言模式',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButton<ZIMCommunityChannelMuteMode>(
                      value: tempMode,
                      isExpanded: true,
                      onChanged: (mode) {
                        if (mode == null) return;
                        setStateDialog(() {
                          tempMode = mode;
                          if (mode != ZIMCommunityChannelMuteMode.custom) {
                            tempRoles.clear();
                          }
                        });
                      },
                      items: ZIMCommunityChannelMuteMode.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                _modeLabel(m),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          )
                          .toList(),
                    ),

                    const SizedBox(height: 12),

                    // duration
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
                        hintText: '例如 600 表示禁言 10 分钟，0 表示不设置到期',
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 自定义模式下，选择不可发言角色
                    if (tempMode == ZIMCommunityChannelMuteMode.custom) ...[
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
                        int.tryParse(durationController.text.trim()) ?? 0;

                    // 更新全局 state（用于展示）

                    // 组装配置，交给 VM 去转成 expireTime
                    final cfg = ZIMCommunityChannelMuteConfig(
                      mode: tempMode,
                      duration: duration,
                      roles: tempMode == ZIMCommunityChannelMuteMode.custom
                          ? tempRoles.toList()
                          : <int>[],
                    );

                    vm
                        .muteCommunityChannel(
                          !(tempMode == ZIMCommunityChannelMuteMode.none),
                          cfg,
                        )
                        .then((_) => APIErrorDialog.handleAPICallSuccess)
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
