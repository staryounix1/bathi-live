import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/view_models/message/combine_message_detail_view_model.dart';
import 'package:zego_zim_example/view_models/message/message_list_view_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';
import 'package:zego_zim_example/views/message/view/message_cell_view.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/simple_toast.dart';
import 'package:zego_zim_example/views/widget/emoji_popup.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

class CombineMessageDetailView extends ConsumerStatefulWidget {
  final MessageModel combineMessage;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
      onGetUsersInfo;

  const CombineMessageDetailView({
    required this.combineMessage,
    this.onGetUsersInfo,
    super.key,
  });

  @override
  ConsumerState<CombineMessageDetailView> createState() =>
      _CombineMessageDetailViewState();
}

class _CombineMessageDetailViewState
    extends ConsumerState<CombineMessageDetailView> {
  final ScrollController _scrollController = ScrollController();
  late CombineMessageDetailViewModel vm;

  Map<String, UserInfoModel> _cachedUserInfoMap = {};
  bool _isFetchingUserInfo = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messageKeyListAsync = ref.watch(
      combineMessageDetailViewModelProvider(widget.combineMessage),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return messageKeyListAsync.when(
          data: (list) {
            final currentSenderUserIDs =
                list.map((m) => m.senderUserID).toSet();

            final needFetch =
                widget.onGetUsersInfo != null && !_isFetchingUserInfo;
            if (needFetch) {
              _isFetchingUserInfo = true;

              widget.onGetUsersInfo!(currentSenderUserIDs).then((map) {
                if (mounted) {
                  setState(() {
                    _cachedUserInfoMap = map;
                    _isFetchingUserInfo = false;
                  });
                }
              }).catchError((e) {
                _isFetchingUserInfo = false;
              });
            }

            return NotificationListener<ScrollNotification>(
              onNotification: (scroll) {
                return false;
              },
              child: ListView.builder(
                key: const PageStorageKey('cb_message_list_view'),
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 10),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final msg = list[index];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MessageCellView(
                        availableWidth: constraints.maxWidth,
                        userInfos: _cachedUserInfoMap,
                        messageKey: MessageKey(
                          msg.cbInnerID,
                          msg.senderUserID,
                          msg.orderKey,
                        ),
                        //bubbleRightForSender: widget.bubbleRightForSender,
                      ),
                    ],
                  );
                },
              ),
            );
          },
          error: (error, _) => Center(child: Text('消息加载失败: $error')),
          loading: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildTimeLabel(int timestamp) {
    final time = DateFormat(
      'yyyy-MM-dd HH:mm:ss',
    ).format(DateTime.fromMillisecondsSinceEpoch(timestamp));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Text(
          time,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ),
    );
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
