import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/view_models/group/group_member_list_view_model.dart';
import 'package:zego_zim_example/views/user/view/user_info_list_view.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/user_ids_tag_editor_bar.dart';

/// 多选行为类型
enum GroupMemberActionType { none, kick }

/// 群组成员列表页。
///
/// 交互参照社群成员列表页（CommunityShowMemberListPage）：
/// 顶部提供「邀请新成员」（输入 userID 标签栏）和「踢出成员」（多选模式），
/// 底层走群组 API（inviteUsersIntoGroup / kickGroupMembers）。
class GroupShowMemberListPage extends ConsumerStatefulWidget {
  final String groupID;

  const GroupShowMemberListPage({super.key, required this.groupID});

  @override
  ConsumerState<GroupShowMemberListPage> createState() =>
      _GroupShowMemberListPageState();
}

class _GroupShowMemberListPageState
    extends ConsumerState<GroupShowMemberListPage> {
  /// 多选模式
  bool _multiSelectMode = false;
  bool _inviteInputMode = false;

  /// 当前行为类型（踢出）
  GroupMemberActionType _actionType = GroupMemberActionType.none;

  late GroupMemberListViewModel vm;

  // ----------------------------------------------------------------------
  // 主体：监听 VM + UserInfoListView 渲染
  // ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final asyncMembers = ref.watch(
      groupMemberListViewModelProvider(widget.groupID),
    );

    vm = ref.read(groupMemberListViewModelProvider(widget.groupID).notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("群组成员"), centerTitle: true),
      body: asyncMembers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("加载失败：$e $s")),
        data: (memberList) {
          return Column(
            children: [
              _buildTopActions(),
              const SizedBox(height: 8),

              /// 使用 VM 返回的 memberList
              Expanded(
                child: UserInfoListView(
                  userInfoList: memberList,
                  hasMore: vm.hasMoreList(),
                  onLoadMore: vm.loadMoreGroupMemberList,
                  enableMultiSelect: _multiSelectMode,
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
    if (_actionType == GroupMemberActionType.kick) {
      debugPrint("🔥 踢出群组成员: $userIDs");
      vm
          .kickGroupMembers(userIDs: userIDs)
          .then((_) => APIErrorDialog.handleAPICallSuccess())
          .catchError((e) => APIErrorDialog.handleAPICallFailed(e));
    }

    setState(() {
      _multiSelectMode = false;
      _actionType = GroupMemberActionType.none;
    });
  }

  // ----------------------------------------------------------------------
  // 顶部按钮栏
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
        title: '邀请新成员',
        onCancel: () {
          setState(() {
            _inviteInputMode = false;
          });
        },
        onSubmit: (userIDs) {
          debugPrint("📩 邀请这些 userID 加入群组: $userIDs");
          vm
              .inviteUsersIntoGroup(userIDs: userIDs)
              .then((_) => APIErrorDialog.handleAPICallSuccess())
              .catchError((e) => APIErrorDialog.handleAPICallFailed(e));

          setState(() {
            _inviteInputMode = false;
          });
        },
      );
    }

    // 🔴 模式 2：多选模式（踢人）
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
                _actionType = GroupMemberActionType.none;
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

    // ⚪ 模式 3：默认顶部按钮（邀请 / 踢出）
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: _flatButton(
              text: "邀请新成员",
              onPressed: () {
                setState(() {
                  _inviteInputMode = true;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _flatButton(
              text: "踢出成员",
              onPressed: () {
                setState(() {
                  _multiSelectMode = true;
                  _actionType = GroupMemberActionType.kick;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
