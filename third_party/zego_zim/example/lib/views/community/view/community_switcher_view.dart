import 'package:flutter/material.dart' hide Badge;
import 'package:badges/badges.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/view_models/community/community_switcher_view_model.dart';
import 'package:zego_zim_example/view_models/community/visitor_community_list_view_model.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/providers/community/selected_community_id_provider.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class CommunitySwitcherView extends ConsumerWidget {
  final List<Map<String, String>> menuAddItems;
  final void Function(String action)? onAddButtonSelected;
  final void Function(String communityID)? onCommunitySelected;

  const CommunitySwitcherView({
    required this.menuAddItems,
    this.onAddButtonSelected,
    this.onCommunitySelected,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedID = ref.watch(selectedCommunityIDProvider);
    final communityListAsync = ref.watch(communitySwitcherViewModelProvider);
    final vm = ref.read(communitySwitcherViewModelProvider.notifier);

    onCommunitySelected?.call(selectedID);

    return Container(
      width: 60,
      color: Colors.grey.shade100,
      child: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: ScrollConfiguration(
                    behavior: const ScrollBehavior().copyWith(
                      overscroll: false,
                      scrollbars: false,
                    ),
                    child: communityListAsync.when(
                      data: (communityList) => ListView(
                        children: [
                          for (final community in communityList)
                            _buildCommunityButton(
                              ref: ref,
                              id: community.communityID,
                              name: community.communityName,
                              avatarUrl: community.communityAvatarUrl,
                              totalUnreadCount:
                                  community.totalUnreadMessageCount,
                              selected: community.communityID == selectedID,
                              onTap: () {
                                vm.selectedCommunity(
                                  community.communityID,
                                  true,
                                );
                              },
                            ),
                          // 游客社群单独分一段：它们不在 SDK 的已加入列表里，
                          // 是 demo 自己在内存里维护的（见 VisitorCommunityListViewModel）
                          ..._buildVisitorSection(ref, selectedID),
                        ],
                      ),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (Object error, StackTrace stackTrace) =>
                          Center(child: Text('加载失败: $error')),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildCreateOrJoinCommunityButton(ref),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 游客社群分区：一条分隔线 + 「游客」标签 + 各个游客社群
  List<Widget> _buildVisitorSection(WidgetRef ref, String selectedID) {
    final visitorList = ref.watch(visitorCommunityListProvider);
    if (visitorList.isEmpty) return const [];

    return [
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          children: [
            Divider(height: 1),
            SizedBox(height: 4),
            Text(
              '游客',
              style: TextStyle(fontSize: 9, color: Color(0xFF9CA3AF)),
            ),
          ],
        ),
      ),
      for (final community in visitorList)
        _buildCommunityButton(
          ref: ref,
          id: community.communityID,
          name: community.communityName,
          avatarUrl: community.communityAvatarUrl,
          // 游客身份没有未读数概念，SDK 也不会推给我们
          totalUnreadCount: 0,
          selected: community.communityID == selectedID,
          isVisitor: true,
          onTap: () {
            ref
                .read(communitySwitcherViewModelProvider.notifier)
                .selectedCommunity(community.communityID, true);
          },
        ),
    ];
  }

  Widget _buildCommunityButton({
    required WidgetRef ref,
    required String id,
    required String name,
    required String avatarUrl,
    required bool selected,
    required int totalUnreadCount,
    required VoidCallback onTap,
    bool isVisitor = false,
  }) {
    final GlobalKey itemKey = GlobalKey(); // 每个按钮一个 key
    return StatefulBuilder(
      builder: (context, setState) {
        bool isHovering = false;

        return MouseRegion(
          onEnter: (_) => setState(() => isHovering = true),
          onExit: (_) => setState(() => isHovering = false),
          child: GestureDetector(
            key: itemKey,
            onTap: onTap,
            onLongPressStart: (details) async {
              _showCommunityLongPressMenu(
                context,
                ref,
                details,
                itemKey,
                id,
                isVisitor: isVisitor,
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.blue.shade100
                    : isHovering
                        ? Colors.grey.shade200
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SVGNetworkAvatar(
                        avatarUrl: avatarUrl,
                        displayName: name,
                        type: AvatarType.group,
                      ),
                      Positioned(
                        right: -2,
                        top: -2,
                        child: _buildBadge(totalUnreadCount), // 替换为真实 count
                      ), // 将这里的 2 替换为实际数据
                      // 游客社群加个角标，和正式加入的区分开
                      if (isVisitor)
                        const Positioned(
                          left: -2,
                          bottom: -2,
                          child: Icon(
                            Icons.visibility_outlined,
                            size: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showCommunityLongPressMenu(
    BuildContext context,
    WidgetRef ref,
    LongPressStartDetails details,
    GlobalKey key,
    String communityID, {
    bool isVisitor = false,
  }) async {
    final RenderBox renderBox =
        key.currentContext!.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    final Size size = renderBox.size;

    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height,
        offset.dx + size.width,
        offset.dy,
      ),
      // 游客不是社群成员，退出 / 解散这些成员操作对它无意义，
      // 只给「以游客方式退出社群」这一项
      items: isVisitor
          ? const [
              PopupMenuItem<String>(
                value: 'quitVisitor',
                child: Text('以游客方式退出社群'),
              ),
            ]
          : const [
              PopupMenuItem<String>(value: 'leave', child: Text('退出社群')),
              PopupMenuItem<String>(value: 'dismiss', child: Text('解散社群')),
            ],
    );

    if (selected == null) return;

    final vm = ref.read(communitySwitcherViewModelProvider.notifier);
    switch (selected) {
      case 'leave':
        vm.leaveCommunity(communityID);
        break;
      case 'dismiss':
        vm.dismissCommunity(communityID);
        break;
      case 'quitVisitor':
        ref
            .read(visitorCommunityListProvider.notifier)
            .quitAsVisitor(communityID)
            .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
        break;
    }
  }

  Widget _buildCreateOrJoinCommunityButton(WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.add, color: Colors.black),
      color: Colors.white,
      onSelected: (value) {
        if (onAddButtonSelected != null) {
          onAddButtonSelected!(value);
        }
      },
      itemBuilder: (BuildContext context) => menuAddItems
          .map((item) => PopupMenuItem<String>(
                value: item['value'],
                child: Text(item['label'] ?? ''),
              ))
          .toList(),
    );
  }

  Widget _buildBadge(int count) {
    return Badge(
      showBadge: count > 0,
      toAnimate: false,
      position: BadgePosition.topEnd(top: -4, end: -4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      shape: BadgeShape.square,
      borderRadius: BorderRadius.circular(999),
      badgeColor: const Color(0xFFFF4D4F),
      badgeContent: Text(
        count > 999 ? '999+' : count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
