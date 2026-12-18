import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

typedef OnConfirmSelected = void Function(
    Map<String, UserInfoModel> selectedUserInfos);
typedef OnDoubleClicked = void Function(UserInfoModel user);
typedef OnClearReactions = void Function(UserInfoModel user);

class UserInfoListView extends ConsumerStatefulWidget {
  final List<UserInfoModel> userInfoList;
  final bool hasMore;
  final bool enableMultiSelect;
  final String? showUserID;

  final Future<bool> Function()? onLoadMore;
  final OnConfirmSelected? onConfirmSelected;
  final OnDoubleClicked? onDoubleClicked;
  final OnClearReactions? onClearReactions;

  const UserInfoListView({
    super.key,
    required this.userInfoList,
    required this.hasMore,
    this.onLoadMore,
    this.onConfirmSelected,
    this.onDoubleClicked,
    this.enableMultiSelect = false,
    this.onClearReactions,
    this.showUserID,
  });

  @override
  ConsumerState<UserInfoListView> createState() => _UserInfoListViewState();
}

class _UserInfoListViewState extends ConsumerState<UserInfoListView> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, UserInfoModel> _selectedUsers = {};

  bool _hasMore = false;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();

    _hasMore = widget.hasMore;
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant UserInfoListView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.hasMore != widget.hasMore) {
      _hasMore = widget.hasMore;
    }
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
    if (widget.onLoadMore == null) return;

    setState(() => _isLoadingMore = true);

    final bool next = await widget.onLoadMore!();

    if (!mounted) return;

    setState(() {
      _isLoadingMore = false;
      _hasMore = next;
    });
  }

  Widget _buildTrailing(
    UserInfoModel user,
    bool isSelected,
    bool isHighlighted,
  ) {
    final hasReactions = user.reactions != null && user.reactions!.isNotEmpty;

    if (!hasReactions && !widget.enableMultiSelect) {
      return const SizedBox.shrink();
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasReactions)
            Flexible(
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.end,
                children: user.reactions!
                    .map((reaction) => _buildReactionTag(reaction))
                    .toList(),
              ),
            ),

          // 只有高亮项才显示垃圾桶
          if (hasReactions && isHighlighted)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  widget.onClearReactions?.call(user);
                },
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ),

          if (widget.enableMultiSelect)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.blue)
                  : const Icon(Icons.circle_outlined, color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildReactionTag(ZIMMessageReactionSimpleInfo reaction) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3E7EB), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(reaction.reactionType, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            '${reaction.sumCount}',
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(UserInfoModel user) {
    final isSelected = _selectedUsers.containsKey(user.userID);
    final isHighlighted =
        widget.showUserID != null && widget.showUserID == user.userID;

    String roleText;
    switch (user.memberRole) {
      case 1:
        roleText = '群主';
        break;
      case 2:
        roleText = '管理员';
        break;
      case 3:
        roleText = '普通成员';
        break;
      default:
        roleText = '未知角色';
    }

    final name =
        (user.memberNickname != null && user.memberNickname!.trim().isNotEmpty)
            ? '${user.memberNickname} (${user.userName})'
            : (user.userName.isNotEmpty ? user.userName : user.userID);

    // 展示禁言时间
    String? muteText;
    if (user.muteExpiredTime != null) {
      if (user.muteExpiredTime! > 0) {
        // 若是秒级时间戳，请改为 *1000
        final expire = DateTime.fromMillisecondsSinceEpoch(
          user.muteExpiredTime!,
        );

        if (expire.isAfter(DateTime.now())) {
          final y = expire.year.toString().padLeft(4, '0');
          final m = expire.month.toString().padLeft(2, '0');
          final d = expire.day.toString().padLeft(2, '0');
          final hh = expire.hour.toString().padLeft(2, '0');
          final mm = expire.minute.toString().padLeft(2, '0');
          final ss = expire.second.toString().padLeft(2, '0');

          muteText = '禁言至 $y-$m-$d $hh:$mm:$ss';
        }
      } else if (user.muteExpiredTime! == -1) {
        muteText = '永久禁言';
      } else if (user.muteExpiredTime! == 0) {
        muteText = null;
      } else {
        muteText = '错误禁言时间戳: ${user.muteExpiredTime!}';
      }
    }

    return InkWell(
      onTap: widget.enableMultiSelect
          ? () {
              setState(() {
                if (isSelected) {
                  _selectedUsers.remove(user.userID);
                } else {
                  _selectedUsers[user.userID] = user;
                }
              });
            }
          : null,
      onDoubleTap: widget.enableMultiSelect
          ? null
          : () {
              widget.onDoubleClicked?.call(user);
            },
      borderRadius: BorderRadius.circular(10),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        elevation: isHighlighted ? 2 : 1,
        color: widget.enableMultiSelect && isSelected
            ? Colors.blue.shade50
            : (isHighlighted ? const Color(0xFFEFF6FF) : Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isHighlighted ? const Color(0xFF60A5FA) : Colors.transparent,
            width: isHighlighted ? 1.5 : 1,
          ),
        ),
        child: ListTile(
          leading: SVGNetworkAvatar(
            type: AvatarType.user,
            displayName: user.userName,
            avatarUrl: user.userAvatarUrl,
          ),
          title: Text(
            name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isHighlighted ? const Color(0xFF1D4ED8) : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '用户ID: ${user.userID}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              Text(
                '角色: $roleText',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              if (muteText != null)
                Text(
                  muteText,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          trailing: _buildTrailing(user, isSelected, isHighlighted),
        ),
      ),
    );
  }

  Widget _buildLoadMore() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (!_hasMore) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: Text('没有更多数据了')),
      );
    }

    return const SizedBox(height: 40);
  }

  Widget _buildConfirmButton() {
    if (!widget.enableMultiSelect) return const SizedBox.shrink();

    final count = _selectedUsers.length;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(45),
            backgroundColor:
                count > 0 ? Colors.blueAccent : Colors.grey.shade400,
          ),
          onPressed: count > 0
              ? () {
                  widget.onConfirmSelected?.call(_selectedUsers);
                }
              : null,
          icon: const Icon(Icons.check, color: Colors.white),
          label: Text(
            count > 0 ? '确认选择 ($count)' : '请选择成员',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemCount: widget.userInfoList.length + 1,
            itemBuilder: (context, index) {
              if (index < widget.userInfoList.length) {
                return _buildItem(widget.userInfoList[index]);
              } else {
                return _buildLoadMore();
              }
            },
          ),
        ),
        _buildConfirmButton(),
      ],
    );
  }
}
