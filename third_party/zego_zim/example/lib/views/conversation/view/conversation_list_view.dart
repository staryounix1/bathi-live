import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_mark.dart';
import 'package:zego_zim_example/view_models/conversation/channel_conversation_list_view_model.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_list_view_model_interface.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_view_model.dart';
import 'package:zego_zim_example/view_models/conversation/main_conversation_list_view_model.dart';
import 'package:zego_zim_example/views/conversation/view/conversation_list_cell.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/simple_toast.dart';

class ConversationListView extends ConsumerStatefulWidget {
  final void Function(ConversationModel conversation) onTap;
  final String? communityID;
  final bool? isDoNotDisturb;

  const ConversationListView({
    required this.onTap,
    this.communityID,
    this.isDoNotDisturb,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<ConversationListView> createState() =>
      _ConversationListViewState();
}

class _ConversationListViewState extends ConsumerState<ConversationListView> {
  final RefreshController _refreshController = RefreshController();
  late ConversationListViewModel _vm;
  @override
  Widget build(BuildContext context) {
    bool isCommunityChannelConversation =
        widget.communityID != null && widget.communityID!.isNotEmpty;
    final conversationSortListAsync =
        isCommunityChannelConversation
            ? ref.watch(
              channelConversationListViewModelProvider(widget.communityID!),
            )
            : ref.watch(mainConversationListViewModelProvider);
    _vm =
        isCommunityChannelConversation
            ? ref.read(
              channelConversationListViewModelProvider(
                widget.communityID!,
              ).notifier,
            )
            : ref.read(mainConversationListViewModelProvider.notifier);

    return conversationSortListAsync.when(
      data: (list) {
        return SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          enablePullUp: true,
          header: const WaterDropHeader(), // or ClassicHeader
          footer: const ClassicFooter(),
          onRefresh: () async {
            try {
              await _vm.refreshConversationList();
              _refreshController.refreshCompleted();
              _handleVMCallSuccess(ref.context);
            } catch (error) {
              _refreshController.refreshFailed();
              _handleVMCallFailed(ref.context, error);
            }
          },
          onLoading: () async {
            try {
              await _vm.loadNextPageConversation();
              _refreshController.loadComplete();
              _handleVMCallSuccess(ref.context);
            } catch (error) {
              _refreshController.loadFailed();
              _handleVMCallFailed(ref.context, error);
            }
          },
          child: ListView.builder(
            //key: ValueKey(list.map((e) => e.orderKey).join(',')),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final convSortInfo = list[index];
              return ConversationListCell(
                isDoNotDisturb: widget.isDoNotDisturb,
                vmScope:
                    isCommunityChannelConversation
                        ? widget.communityID!
                        : mainConversationVMScope,
                key: ValueKey(convSortInfo.conversationKey),
                conversationKey: convSortInfo.conversationKey,
                onToggleSlidableButton: _handleSlidableButtonClicked,
                onDeleteConversation: _handleDeleteConversation,
                onMarkConversation: _showConversationMarkPicker,
                onTap: _handleConversationTapped,
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (Object error, StackTrace stackTrace) =>
              Center(child: Text('加载失败: $error, $stackTrace')),
    );
  }

  void _handleConversationTapped(ConversationModel conversation) {
    final conversationKey = conversation.getConversationKey();

    // 先记录当前会话并发起清未读，再立即执行页面跳转；不等待接口返回，避免阻塞点击跳转。
    _vm.selectedConversation(conversationKey: conversationKey).catchError((
      error,
    ) {
      if (mounted) {
        _handleVMCallFailed(context, error);
      }
    });
    _vm
        .clearConversationUnreadMessageCount(conversationKey: conversationKey)
        .catchError((error) {
          if (mounted) {
            _handleVMCallFailed(context, error);
          }
        });

    widget.onTap(conversation);
  }

  void _handleSlidableButtonClicked(
    ConversationKey conversationKey,
    String action,
    bool isCurrentEnable,
  ) {
    switch (action) {
      case 'notify':
        _vm
            .notifyConversation(
              isNotify: !isCurrentEnable,
              conversationKey: conversationKey,
            )
            .then((value) => _handleVMCallSuccess(ref.context))
            .catchError((error) => _handleVMCallFailed(ref.context, error));
        break;
      case 'pin':
        _vm
            .pinConversation(
              isPinned: !isCurrentEnable,
              conversationKey: conversationKey,
            )
            .then((value) => _handleVMCallSuccess(ref.context))
            .catchError((error) => _handleVMCallFailed(ref.context, error));
        break;
      default:
        break;
    }
  }

  Future<void> _handleDeleteConversation(
    ConversationKey conversationKey,
  ) async {
    try {
      await _vm.deleteConversation(conversationKey: conversationKey);
      if (mounted) {
        _handleVMCallSuccess(context);
      }
    } catch (error) {
      if (mounted) {
        _handleVMCallFailed(context, error);
      }
    }
  }

  Future<void> _showConversationMarkPicker(
    ConversationModel conversation,
  ) async {
    final selectedMark = await showDialog<int>(
      context: context,
      builder:
          (dialogContext) => SimpleDialog(
            title: const Text('选择会话标记'),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  '再次选择已有标记可将其取消',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
              for (final entry in conversationMarkEmojiByType.entries)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(dialogContext, entry.key),
                  child: Row(
                    children: [
                      Text(entry.value, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          conversationMarkLabelByType[entry.key] ?? '',
                        ),
                      ),
                      if (conversation.marks.contains(entry.key))
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    ],
                  ),
                ),
            ],
          ),
    );
    if (selectedMark == null) return;

    final enable = !conversation.marks.contains(selectedMark);
    try {
      await _vm.setConversationMark(
        markType: selectedMark,
        enable: enable,
        conversationKey: conversation.getConversationKey(),
      );
      if (mounted) {
        _handleVMCallSuccess(
          context,
          message:
              enable
                  ? '已添加 ${conversationMarkEmojiByType[selectedMark]} 标记'
                  : '已取消 ${conversationMarkEmojiByType[selectedMark]} 标记',
        );
      }
    } catch (error) {
      if (mounted) _handleVMCallFailed(context, error);
    }
  }

  void _handleVMCallSuccess(BuildContext context, {String? message}) {
    showSimpleToast(context, message ?? 'API 调用成功');
  }

  void _handleVMCallFailed(BuildContext context, Object error) {
    if (error is PlatformException) {
      showSimpleToast(context, 'API 调用失败，错误：${error.code}: ${error.message}');
    } else {
      showSimpleToast(context, 'API 调用失败：$error');
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }
}
