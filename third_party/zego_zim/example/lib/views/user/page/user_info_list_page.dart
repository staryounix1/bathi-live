import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/views/user/view/user_info_list_view.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

class UserInfoListPage extends ConsumerWidget {
  final String? title;
  final String? communityID;
  final List<UserInfoModel> userInfoList;
  final bool hasMore;
  final bool enableMultiSelect;
  final String? showUserID;
  final Future<bool> Function()? onLoadMore;
  final void Function(Map<String, UserInfoModel>)? onConfirmSelected;

  const UserInfoListPage({
    super.key,
    this.title,
    this.communityID,
    required this.userInfoList,
    required this.hasMore,
    this.showUserID,
    this.onLoadMore,
    this.enableMultiSelect = false,
    this.onConfirmSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(title ?? "选择成员"), centerTitle: true),
      body: UserInfoListView(
        userInfoList: userInfoList,
        hasMore: hasMore,
        showUserID: showUserID,
        onLoadMore: onLoadMore,
        enableMultiSelect: enableMultiSelect,
        onConfirmSelected: (userInfos) {
          onConfirmSelected?.call(userInfos);
          Navigator.pop(context);
        },
      ),
    );
  }
}
