import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/views/user/view/user_info_list_view.dart';
import 'package:zego_zim_example/view_models/community/community_member_list_view_model.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/user_ids_tag_editor_bar.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';

/// 多选行为类型
enum CommunityMemberActionType { none, kick, mute }

/// Filter 回调 （让 VM 去 query 数据）
typedef OnFilterChanged = Future<void> Function(String filterType);

/// 成员管理回调
typedef OnNeedInviteUsers = void Function(List<String> userIDs);
typedef OnNeedKickMembers = void Function(List<String> userIDs);
typedef OnNeedMuteMembers = void Function(List<String> userIDs);

class CommunityShowMemberListPage extends ConsumerStatefulWidget {
  final String communityID;
  String? channelID;

  /// 当用户切换 filter 时，通知 VM 去 queryAll / queryMuted
  //final OnFilterChanged onFilterChanged;

  CommunityShowMemberListPage({
    super.key,
    required this.communityID,
    this.channelID,
    //required this.onFilterChanged,
  });

  @override
  ConsumerState<CommunityShowMemberListPage> createState() =>
      _CommunityShowMemberListPageState();
}

class _CommunityShowMemberListPageState
    extends ConsumerState<CommunityShowMemberListPage> {
  /// 当前过滤类型：all / muted
  String _filterType = "all";

  /// 多选模式
  bool _multiSelectMode = false;
  bool _inviteInputMode = false;

  /// 当前行为类型（踢出 / 禁言）
  CommunityMemberActionType _actionType = CommunityMemberActionType.none;

  late CommunityMemberListViewModel vm;

  // ----------------------------------------------------------------------
  // 主体：监听 VM + UserInfoListPage 渲染
  // ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final asyncMembers = ref.watch(
      communityMemberListViewModelProvider(
        CommunityChannelKey(widget.communityID, widget.channelID ?? ''),
      ),
    );

    vm = ref.read(
      communityMemberListViewModelProvider(
        CommunityChannelKey(widget.communityID, widget.channelID ?? ''),
      ).notifier,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.channelID == null ? "社群成员列表" : "频道成员列表"),
        centerTitle: true,
      ),
      body: asyncMembers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("加载失败：$e $s")),
        data: (memberList) {
          return Column(
            children: [
              _buildTopActions(),
              const SizedBox(height: 8),
              _buildFilterBar(),

              /// 使用 VM 返回的过滤后 memberList
              Expanded(
                child: UserInfoListView(
                  userInfoList: memberList,
                  hasMore: vm.hasMoreList(),
                  onLoadMore: vm.loadMoreCommunityMemberList,
                  enableMultiSelect: _multiSelectMode,
                  onDoubleClicked: (user) {
                    showMemberManageDialog(
                      context: context,
                      user: user,
                      channelID: widget.channelID,
                    );
                  },
                  onConfirmSelected:
                      _multiSelectMode ? _onConfirmSelected : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  // ----------------------------------------------------------------------
  // 多选确认回调
  // ----------------------------------------------------------------------

  void _onConfirmSelected(Map<String, UserInfoModel> userInfos) {
    final List<String> userIDs = userInfos.keys.toList();
    if (_actionType == CommunityMemberActionType.kick) {
      debugPrint("🔥 踢出成员: $userIDs");
      vm.kickCommunityMembers(userIDs: userIDs);
    } else if (_actionType == CommunityMemberActionType.mute) {
      debugPrint("🔇 禁言成员: $userIDs");
      // TODO: 调用 VM.muteCommunityMembers(userIDs)
      _showBatchMuteDialog(userIDs);
    }

    setState(() {
      _multiSelectMode = false;
      _actionType = CommunityMemberActionType.none;
    });
  }

  void _showBatchMuteDialog(List<String> userIDs) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return _BatchMuteDialog(
          userIDs: userIDs,
          onSubmit: (duration) {
            print('[DEMO] 当前设置的禁言 duration: ${duration}');
            vm
                .muteCommunityMembers(
                  isMute: duration != 0,
                  userIDs: userIDs,
                  communityID: widget.communityID,
                  channelID: widget.channelID,
                  duration: duration,
                )
                .then((value) => APIErrorDialog.handleAPICallSuccess())
                .catchError(
                  (error) => APIErrorDialog.handleAPICallFailed(error),
                );
          },
        );
      },
    );
  }

  void _exitMultiSelectMode() {
    setState(() {
      _multiSelectMode = false;
      _actionType = CommunityMemberActionType.none;
    });
  }

  // ----------------------------------------------------------------------
  // Filter UI
  // ----------------------------------------------------------------------
  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.grey.shade100,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSegmentButton("全部成员", "all"),
              if (widget.channelID != null)
                _buildSegmentButton("仅禁言成员", "muted"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentButton(String text, String value) {
    final bool selected = (_filterType == value);

    return GestureDetector(
      onTap: () async {
        if (_filterType == value) return;

        setState(() {
          _filterType = value;
          _multiSelectMode = false;
          _actionType = CommunityMemberActionType.none;
        });

        if (_filterType == "muted") {
          vm.loadFirstPageMutedChannelMemberList();
        } else {
          vm.loadFirstPageCommunityMemberList();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(6),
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

  Widget _buildFilterBtn(String text, String value) {
    final selected = _filterType == value;

    return GestureDetector(
      onTap: () async {
        if (_filterType == value) return;

        setState(() {
          _filterType = value;
          _multiSelectMode = false;
          _actionType = CommunityMemberActionType.none;
        });

        /// 🔥 改变 filter → 全权交给 VM 去查询
        //await widget.onFilterChanged(value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.blue.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey.shade300,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.blue : Colors.black87,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 顶部三个按钮栏
  // ----------------------------------------------------------------------
  Widget _flatButton({
    required String text,
    required VoidCallback onPressed,
    bool highlight = false,
  }) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(color: highlight ? Colors.blue : Colors.grey.shade300),
        backgroundColor: highlight ? Colors.blue.shade50 : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: TextStyle(
          color: highlight ? Colors.blue : Colors.black87,
          fontWeight: highlight ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildTopActions() {
    // 🔵 模式 1：邀请输入 userID 模式
    if (_inviteInputMode) {
      return UserIDsTagEditorBar(
        title: '邀请加入社群',
        onCancel: () {
          setState(() {
            _inviteInputMode = false;
          });
        },
        onSubmit: (userIDs) {
          debugPrint("📩 邀请这些 userID 加入社群: $userIDs");
          vm.inviteUsersIntoCommunity(userIDs: userIDs);

          setState(() {
            _inviteInputMode = false;
          });
        },
      );
    }

    // 🔴 模式 2：多选模式（踢人/禁言）
    if (_multiSelectMode) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: Colors.white,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            onPressed: () {
              setState(() {
                _multiSelectMode = false;
                _actionType = CommunityMemberActionType.none;
              });
            },
            child: const Text(
              "取消选择成员",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      );
    }

    // ⚪ 模式 3：默认顶部按钮（邀请 / 踢出 / 禁言）
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          if (widget.channelID == null)
            Expanded(
              child: _flatButton(
                text: "邀请加入社群",
                onPressed: () {
                  setState(() {
                    _inviteInputMode = true;
                  });
                },
              ),
            ),
          const SizedBox(width: 8),
          if (widget.channelID == null)
            Expanded(
              child: _flatButton(
                text: "踢出成员",
                onPressed: () {
                  setState(() {
                    _multiSelectMode = true;
                    _actionType = CommunityMemberActionType.kick;
                  });
                },
              ),
            ),
          const SizedBox(width: 8),
          if (widget.channelID != null)
            Expanded(
              child: _flatButton(
                text: "批量禁言成员",
                onPressed: () {
                  setState(() {
                    _multiSelectMode = true;
                    _actionType = CommunityMemberActionType.mute;
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<void> showMemberManageDialog({
    required BuildContext context,
    required UserInfoModel user,
    String? channelID,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return _MemberManageDialog(
          user: user,
          showTransferOwner: channelID == null,

          /// 社群级别支持设置
          showSetRole: channelID == null,

          /// 社群级别支持设置
          showSetNickname: false,

          /// 一期暂不支持
          showMute: channelID != null,

          /// 频道级别支持设置
          onTransferredOwner: (toUserID) {
            vm.transferCommunityOwner(toUserID: toUserID);
          },
          onRoleSet: (newRole, forUserID) {
            vm.updateCommunityMemberRole(
              forUserID: forUserID,
              memberRole: newRole,
            );
          },
          onNicknameSet: (nickname, forUserID) {
            // TODO: 二期
          },
          onMuted: (duration, forUserID) {
            vm
                .muteCommunityMembers(
                  isMute: true,
                  userIDs: [forUserID],
                  duration: duration,
                  communityID: widget.communityID,
                  channelID: channelID,
                )
                .then((value) => APIErrorDialog.handleAPICallSuccess())
                .catchError(
                  (error) => APIErrorDialog.handleAPICallFailed(error),
                );
          },
          onUnmuted: (forUserID) {
            vm
                .muteCommunityMembers(
                  isMute: false,
                  userIDs: [forUserID],
                  communityID: widget.communityID,
                  channelID: channelID,
                )
                .then((value) => APIErrorDialog.handleAPICallSuccess())
                .catchError(
                  (error) => APIErrorDialog.handleAPICallFailed(error),
                );
          },
        );
      },
    );
  }
}

enum ManageActionType {
  menu, // 主菜单列表
  setRole, // 设置成员角色
  setNickname, // 设置成员昵称
  mute, // 禁言成员
}

class _MemberManageDialog extends StatefulWidget {
  final UserInfoModel user;

  final bool showTransferOwner;
  final bool showSetRole;
  final bool showSetNickname;
  final bool showMute;

  final void Function(String toUserID)? onTransferredOwner;
  final void Function(int newRole, String toUserID)? onRoleSet;
  final void Function(String nickname, String toUserID)? onNicknameSet;
  final void Function(int duration, String toUserID)? onMuted;
  final void Function(String toUserID)? onUnmuted;

  const _MemberManageDialog({
    required this.user,
    this.showTransferOwner = true,
    this.showSetRole = true,
    this.showSetNickname = true,
    this.showMute = true,
    this.onTransferredOwner,
    this.onRoleSet,
    this.onNicknameSet,
    this.onMuted,
    this.onUnmuted,
  });

  @override
  State<_MemberManageDialog> createState() => _MemberManageDialogState();
}

class _MemberManageDialogState extends State<_MemberManageDialog> {
  ManageActionType _current = ManageActionType.menu;

  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _muteDurationController = TextEditingController();

  int _selectedRole = 0; // 角色 0~100

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('管理成员：${widget.user.userName}'),
      content: SizedBox(width: 320, child: _buildContent()),
      actions: _buildActions(),
    );
  }

  Widget _buildMenu() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showTransferOwner)
          _buildMenuButton("转让群主", () {
            widget.onTransferredOwner?.call(widget.user.userID);
            Navigator.pop(context);
          }),
        if (widget.showSetRole)
          _buildMenuButton("设置群成员角色", () {
            setState(() => _current = ManageActionType.setRole);
          }),
        if (widget.showSetNickname)
          _buildMenuButton("设置群成员昵称", () {
            setState(() => _current = ManageActionType.setNickname);
          }),
        if (widget.showMute)
          _buildMenuButton("禁言成员", () {
            setState(() => _current = ManageActionType.mute);
          }),
        _buildMenuButton("解除禁言", () {
          widget.onUnmuted?.call(widget.user.userID);
          Navigator.pop(context);
        }),
      ],
    );
  }

  Widget _buildMenuButton(String text, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      width: double.infinity,
      child: ElevatedButton(onPressed: onTap, child: Text(text)),
    );
  }

  Widget _buildContent() {
    switch (_current) {
      case ManageActionType.menu:
        return _buildMenu();
      case ManageActionType.setRole:
        return buildSetRoleWidget(
          value: _selectedRole,
          onChanged: (v) {
            setState(() => _selectedRole = v);
          },
        );
      case ManageActionType.setNickname:
        return buildSetNicknameWidget(controller: _nicknameController);
      case ManageActionType.mute:
        return buildMuteWidget(controller: _muteDurationController);
    }
  }

  List<Widget> _buildActions() {
    if (_current == ManageActionType.menu) {
      return [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("关闭"),
        ),
      ];
    }

    // 设置模式：显示提交/取消
    return [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text("取消"),
      ),
      TextButton(
        onPressed: () {
          _submitCurrentAction();
        },
        child: const Text("提交"),
      ),
    ];
  }

  void _submitCurrentAction() {
    switch (_current) {
      case ManageActionType.setRole:
        widget.onRoleSet?.call(_selectedRole, widget.user.userID);
        Navigator.pop(context);
        break;

      case ManageActionType.setNickname:
        widget.onNicknameSet?.call(
          _nicknameController.text.trim(),
          widget.user.userID,
        );
        Navigator.pop(context);
        break;

      case ManageActionType.mute:
        widget.onMuted?.call(
          int.tryParse(_muteDurationController.text.trim()) ?? 0,
          widget.user.userID,
        );
        Navigator.pop(context);
        break;

      default:
        Navigator.pop(context);
    }
  }

  Widget buildSetRoleWidget({
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text("设置群成员角色"),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListWheelScrollView.useDelegate(
            itemExtent: 40,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: onChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              builder: (context, index) =>
                  Center(child: Text(index.toString())),
              childCount: 101,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSetNicknameWidget({required TextEditingController controller}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text("设置群成员昵称"),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: "请输入昵称",
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget buildMuteWidget({required TextEditingController controller}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text("禁言成员"),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "禁言时长（秒）",
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class _BatchMuteDialog extends StatefulWidget {
  final List<String> userIDs;
  final void Function(int duration) onSubmit;

  const _BatchMuteDialog({required this.userIDs, required this.onSubmit});

  @override
  State<_BatchMuteDialog> createState() => _BatchMuteDialogState();
}

class _BatchMuteDialogState extends State<_BatchMuteDialog> {
  final TextEditingController _durationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("批量禁言成员 (${widget.userIDs.length} 人)"),
      content: SizedBox(
        width: 280,
        child: buildMuteWidget(controller: _durationController),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("取消"),
        ),
        TextButton(
          onPressed: () {
            final duration = int.tryParse(_durationController.text.trim()) ?? 0;
            widget.onSubmit(duration);
            Navigator.pop(context);
          },
          child: const Text("提交"),
        ),
      ],
    );
  }

  Widget buildMuteWidget({required TextEditingController controller}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text("禁言成员"),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "禁言时长（秒）",
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
