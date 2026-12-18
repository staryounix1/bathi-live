import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/providers/app_config.dart';
import 'package:zego_zim_example/theme/app_theme.dart';
import 'package:zego_zim_example/view_models/user/user_info_left_panel_view_model.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';
import 'package:zego_zim_example/views/widget/svg_avatar_picker.dart';
import 'package:zego_zim_example/view_models/conversation/main_conversation_list_view_model.dart';
import 'package:zego_zim_example/views/group/page/group_apply_list_page.dart';
import 'package:zego_zim_example/views/user/page/user_offline_push_rule_page.dart';

class UserInfoLeftPanelPage extends ConsumerStatefulWidget {
  final bool isDrawer;
  final VoidCallback? onLogout;

  const UserInfoLeftPanelPage({Key? key, this.isDrawer = false, this.onLogout})
    : super(key: key);

  @override
  ConsumerState<UserInfoLeftPanelPage> createState() =>
      _UserInfoLeftPanelPageState();
}

class _UserInfoLeftPanelPageState extends ConsumerState<UserInfoLeftPanelPage> {
  /// 编辑模式控制
  bool _editingName = false;
  bool _editingDesc = false;
  bool _editingMessagePushID = false;
  bool _editingCallPushID = false;
  bool _editingOtherPushID = false;

  bool _showConversationActions = false;
  bool _showPushActions = false;
  bool _enableAutoConversationReceiptRead =
      AppConfig().enableAutoConversationReceiptRead;

  /// 输入控制器
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _messagePushIDController =
      TextEditingController();
  final TextEditingController _callPushIDController = TextEditingController();
  final TextEditingController _otherPushIDController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userInfoLeftPanelProvider);
    final bgColor = widget.isDrawer ? AppPalette.surface : AppPalette.sidebar;

    return Material(
      color: bgColor,
      child: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text("加载失败：$err $st")),
        data: (userInfo) {
          if (!_editingName) _nameController.text = userInfo.userName;
          if (!_editingDesc) _descController.text = userInfo.userExtendedData;
          if (!_editingMessagePushID) {
            _messagePushIDController.text = AppConfig().messagePushResourceID;
          }
          if (!_editingCallPushID) {
            _callPushIDController.text = AppConfig().callPushResourceID;
          }
          if (!_editingOtherPushID) {
            _otherPushIDController.text = AppConfig().otherPushResourceID;
          }

          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 35),

              /// ============================
              /// 头像 + 名称（可编辑） + ID
              /// ============================
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: SVGNetworkAvatar(
                      avatarUrl: userInfo.userAvatarUrl,
                      displayName: userInfo.userName,
                      type: AvatarType.user,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder:
                              (_) => SvgAvatarPicker(
                                avatarType: AvatarType.user,
                                avatarCount: 16,
                                onConfirmed: (seed) {
                                  ref
                                      .read(userInfoLeftPanelProvider.notifier)
                                      .updateUserAvatarUrl(seed)
                                      .then(
                                        (_) =>
                                            APIErrorDialog.handleAPICallSuccess(),
                                      )
                                      .catchError(
                                        (e) =>
                                            APIErrorDialog.handleAPICallFailed(
                                              e,
                                            ),
                                      );
                                },
                              ),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _editingName
                            ? _buildEditingField(
                              controller: _nameController,
                              onCancel:
                                  () => setState(() => _editingName = false),
                              onSubmit: () {
                                ref
                                    .read(userInfoLeftPanelProvider.notifier)
                                    .updateUserName(_nameController.text)
                                    .then((_) {
                                      APIErrorDialog.handleAPICallSuccess();
                                      setState(() => _editingName = false);
                                    })
                                    .catchError((e) {
                                      APIErrorDialog.handleAPICallFailed(e);
                                    });
                              },
                            )
                            : Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    userInfo.userName,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap:
                                      () => setState(() => _editingName = true),
                                  child: const Padding(
                                    padding: EdgeInsets.all(2),
                                    child: Icon(
                                      Icons.edit,
                                      size: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        const SizedBox(height: 2),
                        Text(
                          userInfo.userID,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// ============================
              /// 个人描述（可编辑）
              /// ============================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "个人描述详情",
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    _editingDesc
                        ? _buildEditingField(
                          controller: _descController,
                          maxLines: 3,
                          onCancel: () => setState(() => _editingDesc = false),
                          onSubmit: () {
                            ref
                                .read(userInfoLeftPanelProvider.notifier)
                                .updateUserExtendedData(_descController.text)
                                .then((_) {
                                  APIErrorDialog.handleAPICallSuccess();
                                  setState(() => _editingDesc = false);
                                })
                                .catchError((e) {
                                  APIErrorDialog.handleAPICallFailed(e);
                                });
                          },
                        )
                        : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                userInfo.userExtendedData.isEmpty
                                    ? "（暂无个人描述）"
                                    : userInfo.userExtendedData,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(() => _editingDesc = true),
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              /// ============================
              /// 会话管理（扁平折叠面板）
              /// ============================
              Column(
                children: [
                  /// 顶部入口（像设置项）
                  InkWell(
                    onTap: () {
                      setState(() {
                        _showConversationActions = !_showConversationActions;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "会话管理",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: _showConversationActions ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// 分割线（轻）
                  Divider(height: 1, color: Colors.grey.shade300),

                  /// 展开内容
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 180),
                    crossFadeState:
                        _showConversationActions
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                    firstChild: const SizedBox.shrink(),
                    secondChild: Column(
                      children: [
                        _buildFlatSwitchItem(
                          icon: Icons.mark_chat_read_outlined,
                          text: '一键会话已读',
                          value: _enableAutoConversationReceiptRead,
                          onChanged: _setAutoConversationReceiptRead,
                        ),
                        _buildFlatActionItem(
                          icon: Icons.delete_sweep_outlined,
                          text: "删除所有会话",
                          color: Colors.redAccent,
                          onTap: _showDeleteAllConversationsAlert,
                        ),
                        _buildFlatActionItem(
                          icon: Icons.mark_email_read_outlined,
                          text: "清空所有会话未读数",
                          color: Colors.blueAccent,
                          onTap: _clearAllConversationUnreadCount,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              /// ============================
              /// 推送管理（扁平折叠面板）
              /// ============================
              Column(
                children: [
                  /// 顶部入口（像设置项）
                  InkWell(
                    onTap: () {
                      setState(() {
                        _showPushActions = !_showPushActions;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "推送管理",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: _showPushActions ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// 分割线（轻）
                  Divider(height: 1, color: Colors.grey.shade300),

                  /// 展开内容
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 180),
                    crossFadeState:
                        _showPushActions
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                    firstChild: const SizedBox.shrink(),
                    secondChild: Column(
                      children: [
                        _buildFlatEditableItem(
                          icon: Icons.notifications_outlined,
                          text: "消息推送策略 ID",
                          value: AppConfig().messagePushResourceID,
                          editing: _editingMessagePushID,
                          controller: _messagePushIDController,
                          onEdit:
                              () =>
                                  setState(() => _editingMessagePushID = true),
                          onCancel:
                              () => setState(
                                () => _editingMessagePushID = false,
                              ),
                          onSubmit: () {
                            AppConfig()
                                .setMessagePushResourceID(
                                  _messagePushIDController.text,
                                )
                                .then((_) {
                                  APIErrorDialog.handleAPICallSuccess();
                                  setState(
                                    () => _editingMessagePushID = false,
                                  );
                                })
                                .catchError((e) {
                                  APIErrorDialog.handleAPICallFailed(e);
                                });
                          },
                        ),
                        _buildFlatEditableItem(
                          icon: Icons.call_outlined,
                          text: "呼叫推送策略 ID",
                          value: AppConfig().callPushResourceID,
                          editing: _editingCallPushID,
                          controller: _callPushIDController,
                          onEdit:
                              () => setState(() => _editingCallPushID = true),
                          onCancel:
                              () => setState(() => _editingCallPushID = false),
                          onSubmit: () {
                            AppConfig()
                                .setCallPushResourceID(
                                  _callPushIDController.text,
                                )
                                .then((_) {
                                  APIErrorDialog.handleAPICallSuccess();
                                  setState(() => _editingCallPushID = false);
                                })
                                .catchError((e) {
                                  APIErrorDialog.handleAPICallFailed(e);
                                });
                          },
                        ),
                        _buildFlatEditableItem(
                          icon: Icons.campaign_outlined,
                          text: "其他通知类的策略 ID",
                          value: AppConfig().otherPushResourceID,
                          editing: _editingOtherPushID,
                          controller: _otherPushIDController,
                          onEdit:
                              () => setState(() => _editingOtherPushID = true),
                          onCancel:
                              () =>
                                  setState(() => _editingOtherPushID = false),
                          onSubmit: () {
                            AppConfig()
                                .setOtherPushResourceID(
                                  _otherPushIDController.text,
                                )
                                .then((_) {
                                  APIErrorDialog.handleAPICallSuccess();
                                  setState(() => _editingOtherPushID = false);
                                })
                                .catchError((e) {
                                  APIErrorDialog.handleAPICallFailed(e);
                                });
                          },
                        ),

                        /// 来自 feature/offline_rule_add_something 的入口，
                        /// 合并进推送管理面板统一展示
                        _buildFlatActionItem(
                          icon: Icons.notifications_paused_outlined,
                          text: "推送规则设置（开关与免打扰）",
                          color: Colors.blueAccent,
                          onTap:
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => const UserOfflinePushRulePage(),
                                ),
                              ),
                        ),
                        _buildFlatActionItem(
                          icon: Icons.pending_actions_outlined,
                          text: "群申请列表（个人表 / 群审核表）",
                          color: Colors.teal,
                          onTap:
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const GroupApplyListPage(),
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),

                  /// 分割线（轻）
                  Divider(height: 1, color: Colors.grey.shade300),
                ],
              ),

              /// ============================
              /// 将内容全部往上压
              /// ============================
              const Spacer(),

              /// ============================
              /// 底部 Logout（固定在底部）
              /// ============================
              Padding(
                padding: const EdgeInsets.only(bottom: 20, left: 8, right: 8),
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.logout, size: 18),
                  title: const Text('Logout', style: TextStyle(fontSize: 14)),
                  onTap: () {
                    ref.read(userInfoLeftPanelProvider.notifier).logout();
                    widget.onLogout?.call();
                  },
                ),
              ),
            ],
          );

          return widget.isDrawer
              ? Drawer(child: SafeArea(child: content))
              : SizedBox(width: 220, child: content);
        },
      ),
    );
  }

  Widget _buildFlatActionItem({
    required IconData icon,
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
            const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildFlatSwitchItem({
    required IconData icon,
    required String text,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.blueAccent),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
            SizedBox(
              width: 40,
              height: 24,
              child: FittedBox(
                fit: BoxFit.contain,
                child: Switch.adaptive(
                  value: value,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 展示文本 label + 编辑按钮，点击后转为输入框（样式对齐 username/个人描述）
  Widget _buildFlatEditableItem({
    required IconData icon,
    required String text,
    required String value,
    required bool editing,
    required TextEditingController controller,
    required VoidCallback onEdit,
    required VoidCallback onCancel,
    required VoidCallback onSubmit,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.blueAccent),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
            ],
          ),
          const SizedBox(height: 4),
          editing
              ? Padding(
                padding: const EdgeInsets.only(left: 28),
                child: _buildEditingField(
                  controller: controller,
                  onCancel: onCancel,
                  onSubmit: onSubmit,
                ),
              )
              : Padding(
                padding: const EdgeInsets.only(left: 28),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        value.isEmpty ? "（未设置）" : value,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: value.isEmpty ? Colors.grey : Colors.black87,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onEdit,
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(Icons.edit, size: 14, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _setAutoConversationReceiptRead(bool enabled) async {
    final previousValue = _enableAutoConversationReceiptRead;
    setState(() => _enableAutoConversationReceiptRead = enabled);
    try {
      await AppConfig().setAutoConversationReceiptRead(enabled);
    } catch (error) {
      if (mounted) {
        setState(() => _enableAutoConversationReceiptRead = previousValue);
      }
      APIErrorDialog.handleAPICallFailed(error);
    }
  }

  /// ================================================================
  /// 通用可复用的编辑输入框 + 提交/取消
  /// ================================================================
  Widget _buildEditingField({
    required TextEditingController controller,
    required VoidCallback onCancel,
    required VoidCallback onSubmit,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13),
          decoration: const InputDecoration(
            isDense: true,
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            TextButton(
              onPressed: onCancel,
              child: const Text("取消", style: TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onSubmit,
              child: const Text(
                "提交",
                style: TextStyle(fontSize: 12, color: Colors.blue),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showDeleteAllConversationsAlert() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('删除所有会话'),
          content: const Text('是否同时删除服务端会话？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAllConversations(false);
              },
              child: const Text('仅删本地'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAllConversations(true);
              },
              child: const Text(
                '本地+服务端',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  void _deleteAllConversations(bool alsoDeleteServer) {
    ref
        .read(mainConversationListViewModelProvider.notifier)
        .deleteAllConversations(
          isAlsoDeleteServerConversation: alsoDeleteServer,
        )
        .then((_) => APIErrorDialog.handleAPICallSuccess())
        .catchError((e) => APIErrorDialog.handleAPICallFailed(e));
  }

  void _clearAllConversationUnreadCount() {
    ref
        .read(mainConversationListViewModelProvider.notifier)
        .clearTotalConversationUnreadMessageCount()
        .then((_) => APIErrorDialog.handleAPICallSuccess())
        .catchError((e) => APIErrorDialog.handleAPICallFailed(e));
  }
}
