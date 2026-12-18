import 'package:date_format/date_format.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/providers/message/message_reply_provider.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/view_models/message/message_list_view_model.dart';
import 'package:zego_zim_example/view_models/message/pinned_message_list_view_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';
import 'package:zego_zim_example/views/message/page/message_reactions_user_list_show_page.dart';
import 'package:zego_zim_example/views/message/page/message_replied_list_page.dart';
import 'package:zego_zim_example/views/message/view/delete_messages_dialog.dart';
import 'package:zego_zim_example/views/message/view/message_cell_view.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/simple_toast.dart';
import 'package:zego_zim_example/views/widget/emoji_popup.dart';
import 'package:zego_zim_example/view_models/message/command_message_list_view_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/views/message/utils/measure_size.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/views/widget/common_alert_dialog.dart';

class MessageListView extends ConsumerStatefulWidget {
  final ConversationKey conversationKey;
  final bool reverse;
  final bool bubbleRightForSender;
  String? communityID;
  String? peerUserID;
  bool? isPreferQueryFromServer;

  final void Function(List<String>)? onShowReactionUsers;
  final void Function(MessageModel)? onTapEditAtUsers;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
      onGetUsersInfo;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
      onGetUsersInfoForCombineMsg;
  final void Function()? onShowNewMessage;
  final ValueChanged<String>? onReEditTextAfterRevoked;

  /// 拉到的用户信息同步给上层，供输入栏的回复展示条、回复详情面板换取展示名
  final ValueChanged<Map<String, UserInfoModel>>? onUserInfosUpdated;

  MessageListView({
    required this.conversationKey,
    this.reverse = true,
    this.bubbleRightForSender = true,
    this.communityID,
    this.peerUserID,
    this.isPreferQueryFromServer,
    this.onShowReactionUsers,
    this.onTapEditAtUsers,
    this.onGetUsersInfo,
    this.onGetUsersInfoForCombineMsg,
    this.onShowNewMessage,
    this.onReEditTextAfterRevoked,
    this.onUserInfosUpdated,
    super.key,
  });

  @override
  ConsumerState<MessageListView> createState() => _MessageListViewState();
}

class _MessageListViewState extends ConsumerState<MessageListView> {
  final ScrollController _scrollController = ScrollController();

  bool _isLoadingMore = false;
  bool _hasTriggeredLoadMore = false;
  int _lastMessageCount = 0;
  int _lastMaxOrderKeyWhenScrollChecked = 0;

  final Map<String, ZIMMessage> _pendingVisibleReceiptMessages = {};
  final Set<String> _inFlightReceiptMessageKeys = {};
  final Set<String> _reportedReceiptMessageKeys = {};
  Timer? _receiptFlushTimer;

  Map<String, UserInfoModel> _cachedUserInfoMap = {};
  Set<String> _lastRequestedUserIDs = {};
  bool _isFetchingUserInfo = false;

  // 「回到原文」用：每条消息一个 GlobalKey，定位到之后靠它把气泡滚进可视区并高亮
  final Map<String, GlobalKey> _messageItemKeys = {};
  String? _highlightedMessageKey;
  Timer? _highlightResetTimer;
  bool _isLocating = false;

  // 「回到原文」时最多朝目标方向滚多少屏，防止目标消息始终构建不出来时死循环
  static const int _kMaxScrollLocateAttempt = 40;

  late MessageListViewModel vm;

  @override
  void dispose() {
    _receiptFlushTimer?.cancel();
    _highlightResetTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreMessages() async {
    final vm = ref.read(
      messageListViewModelProvider(widget.conversationKey).notifier,
    );
    try {
      print('上划加载更多历史消息');
      await vm.loadMoreHistoryMessageList();
    } catch (e) {
      debugPrint('加载历史消息失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // 回复详情页点击「回到原文」后发来的定位请求
    ref.listen<MessageLocateRequest?>(
      messageLocateRequestProvider(widget.conversationKey),
      (previous, next) {
        if (next == null) return;
        _handleLocateRequest(next);
      },
    );

    final messageKeyListAsync = ref.watch(
      messageListViewModelProvider(widget.conversationKey),
    );
    final isMultiSelectMode = ref.watch(messageMultiSelectModeProvider);
    vm = ref.read(
      messageListViewModelProvider(widget.conversationKey).notifier,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return messageKeyListAsync.when(
          data: (list) {
            final sortedList = [...list]
              ..sort((a, b) => a.orderKey.compareTo(b.orderKey));
            final displayList =
                widget.reverse ? sortedList.reversed.toList() : sortedList;
            final isLoadingMore = messageKeyListAsync.isLoading;
            final itemCount = displayList.length + (isLoadingMore ? 1 : 0);
            _pruneMessageItemKeys(displayList);
            _checkIsNeedToScrollToBottom(displayList.length);
            // 1. 当前消息列表涉及到的用户
            final currentUserIDs = _getNeedFetchInfoUserIDs(sortedList);

            // 2. 若用户列表发生变化，需要异步拉取用户详情
            final needFetch = widget.onGetUsersInfo != null &&
                !_isFetchingUserInfo &&
                !setEquals(currentUserIDs, _lastRequestedUserIDs);

            if (needFetch) {
              _isFetchingUserInfo = true;
              _lastRequestedUserIDs = currentUserIDs;

              widget.onGetUsersInfo!(currentUserIDs).then((map) {
                if (mounted) {
                  setState(() {
                    _cachedUserInfoMap = map;
                    _isFetchingUserInfo = false;
                  });
                  widget.onUserInfosUpdated?.call(map);
                }
              }).catchError((e) {
                _isFetchingUserInfo = false;
              });
            }

            return Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (scroll) {
                    final metrics = scroll.metrics;
                    final isForwardTrigger = widget.reverse
                        ? metrics.pixels >= metrics.maxScrollExtent - 100
                        : metrics.pixels <= metrics.minScrollExtent + 100;
                    if (isForwardTrigger &&
                        !_isLoadingMore &&
                        !_hasTriggeredLoadMore) {
                      _hasTriggeredLoadMore = true;
                      _loadMoreMessages().then((_) {
                        Future.delayed(const Duration(milliseconds: 500), () {
                          _hasTriggeredLoadMore = false;
                        });
                      });
                    }
                    return false;
                  },
                  child: ListView.builder(
                    key: const PageStorageKey('message_list_view'),
                    controller: _scrollController,
                    reverse: widget.reverse,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: itemCount,
                    itemBuilder: (context, index) {
                      final isLoadingItem = widget.reverse
                          ? index == itemCount - 1 // reverse=true，小菊花在最后（顶部）
                          : index == 0; // reverse=false，小菊花在最前（顶部）

                      if (isLoadingMore && isLoadingItem) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }

                      final realIndex = isLoadingMore
                          ? (widget.reverse ? index : index - 1)
                          : index;
                      final msg = displayList[realIndex];
                      // 简化版 previousMsg 获取逻辑，兼容 reverse = true / false 且避免越界
                      final int previousIndex =
                          widget.reverse ? realIndex + 1 : realIndex - 1;
                      final ZIMMessage? previousMsg = (previousIndex >= 0 &&
                              previousIndex < displayList.length)
                          ? displayList[previousIndex]
                          : null;
                      final timeDiffEnough = previousMsg == null ||
                          (msg.timestamp != 0 &&
                              (msg.timestamp - previousMsg.timestamp).abs() >
                                  5 * 60 * 1000);

                      final itemKeyString = _messageItemKeyString(msg);
                      final itemKey = _messageItemKeys.putIfAbsent(
                        itemKeyString,
                        () => GlobalKey(),
                      );

                      return Column(
                        key: itemKey,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (timeDiffEnough) _buildTimeLabel(msg.timestamp),
                          _MessageReceiptVisibilityObserver(
                            key: ValueKey(
                              'receipt-${msg.localMessageID}-${msg.messageID}',
                            ),
                            scrollController: _scrollController,
                            onVisible: () => _onMessageBubbleVisible(msg),
                            child: MessageCellView(
                              key: ValueKey(msg.localMessageID),
                              availableWidth: constraints.maxWidth,
                              userInfos: _cachedUserInfoMap,
                              messageKey: MessageKey(
                                msg.localMessageID,
                                msg.senderUserID,
                                msg.orderKey,
                              ),
                              isMultiSelectMode: isMultiSelectMode,
                              //bubbleRightForSender: widget.bubbleRightForSender,
                              onCancelSend: (msg) {
                                vm.cancelSendingMessage(msg).catchError(
                                    (error) =>
                                        APIErrorDialog.handleAPICallFailed(
                                          error,
                                        ),
                                );
                              },
                              onResend: (msg) {
                                vm
                                    .resendMessage(
                                      msg,
                                      communityID: widget.communityID,
                                      peerUserID: widget.peerUserID,
                                    )
                                    .catchError(
                                      (error) =>
                                          APIErrorDialog.handleAPICallFailed(
                                            error,
                                          ),
                                    );
                              },
                              onRevoked: (msg) {
                                vm.revokeMessage(msg).catchError(
                                    (error) =>
                                        APIErrorDialog.handleAPICallFailed(
                                          error,
                                        ),
                                );
                              },
                              onDeleted: (msg) {
                                showDeleteMessagesDialog(context, vm, [
                                  msg.zimMessage,
                                ]);
                              },
                              onReactMsg: (msg, position) {
                                _showEmojiReactionPopup(
                                  context,
                                  onEmojiSelected: (reaction) {
                                    _handleReactionSelected(msg, reaction);
                                  },
                                );
                              },
                              onDeleteAllReactions: (msg) {
                                vm.removeMessageAllReactions(msg);
                              },
                              onQueryAllReactionsList: (msg) {
                                _handleQueryMoreReactionUserList(msg, '');
                              },
                              onClickedReaction: (msg, reaction) {
                                _handleReactionSelected(msg, reaction);
                              },
                              onClickedQueryMoreReaction: (msg, reaction) {
                                _handleQueryMoreReactionUserList(msg, reaction);
                              },
                              onEditMsg: (msg) {
                                vm.enableEditMode(msg, true);
                              },
                              onSaveEditedContent: (msg, text) {
                                vm.enableEditMode(msg, false);
                              },
                              onCancelledEditing: (msg) {
                                vm.enableEditMode(msg, false);
                              },
                              onTapEditAtUsers: (msg) {
                                widget.onTapEditAtUsers?.call(msg);
                              },
                              onReEditText: (text) {
                                widget.onReEditTextAfterRevoked?.call(text);
                              },
                              onDownloadFile: (msg, fileType) {
                                vm.downloadMediaFile(msg, fileType);
                              },
                              onDownloadMultipleFile: (msg, fileType, index) {
                                vm.downloadMediaFile(
                                  msg,
                                  fileType,
                                  messageInfoIndex: index,
                                );
                              },
                              onReplyMsg: _onReplyMessage,
                              onShowRepliedList: _onShowRepliedList,
                              onPinMsg: _onPinMessage,
                              isHighlighted:
                                  _highlightedMessageKey == itemKeyString,
                              onGetUsersInfoForCombineMsg:
                                  widget.onGetUsersInfoForCombineMsg,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                _buildTypingOverlay(context),
              ],
            );
          },
          error: (error, _) => Center(child: Text('消息加载失败: $error')),
          loading: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  bool _hasNewLocalSendingMessage(List<MessageModel> displayList) {
    return displayList.any(
      (msg) =>
          msg.zimMessage.timestamp == 0 &&
          msg.zimMessage.direction == ZIMMessageDirection.send &&
          msg.zimMessage.orderKey > _lastMaxOrderKeyWhenScrollChecked,
    );
  }

  void _checkIsNeedToScrollToBottom(int currentListLength) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SchedulerBinding.instance.endOfFrame.then((_) {
        if (!_scrollController.hasClients) return;

        final isNewMessage =
            currentListLength > _lastMessageCount && vm.getLatestMsgIsNew();
        final isAtBottom = _scrollController.offset >=
            _scrollController.position.maxScrollExtent - 100;

        if (currentListLength > _lastMessageCount) {
          widget.onShowNewMessage?.call();
        }

        if (_lastMessageCount == 0 || (isNewMessage && !isAtBottom)) {
          final targetOffset = widget.reverse
              ? _scrollController.position.minScrollExtent
              : _scrollController.position.maxScrollExtent;

          if (_lastMessageCount == 0) {
            _scrollController.jumpTo(targetOffset);
          } else {
            _scrollController.animateTo(
              targetOffset,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          }
        }

        _lastMessageCount = currentListLength;
      });
    });
  }

  Widget _buildTypingOverlay(BuildContext context) {
    final typingList = ref.watch(
      commandMessageListProvider(widget.conversationKey),
    );

    if (typingList.isEmpty) return const SizedBox.shrink();

    final isWide = AppNavigator.isWideScreen(context);

    return Positioned(
      right: 12,
      bottom: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.edit, size: 16, color: Colors.white70),
            const SizedBox(width: 6),
            Flexible(
              child: isWide
                  ? Text(
                      // ✅ 宽屏模式：横向拼接
                      '${typingList.map((e) => e.displayName).join('、')} 正在输入...',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ✅ 竖屏模式：每人换行展示
                        ...typingList.map(
                          (e) => Text(
                            '${e.displayName} 正在输入...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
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

  /// 长按菜单选择「回复消息」：把源消息完整挂到输入栏上
  void _onReplyMessage(MessageModel msg) {
    ref
        .read(chatInputReplyMessageProvider(widget.conversationKey).notifier)
        .state = msg.zimMessage;
    // 回复详情面板和输入栏抢同一块视线，挂上源消息时先把面板收起来
    ref
        .read(repliedListPanelMessageProvider(widget.conversationKey).notifier)
        .state = null;
  }

  /// 点击气泡上方的源消息概要 / 气泡下方的「N 条回复」：打开回复列表详情
  ///
  /// 宽屏走 Provider，由聊天视图在右侧盖一层浮层，聊天区不受影响；
  /// 窄屏没有横向空间，改成往聊天页所在的导航器里压一个真正的路由页，
  /// 这样点返回退回的是聊天页而不是会话列表。
  void _onShowRepliedList(MessageModel msg) {
    if (AppNavigator.isWideScreen(context)) {
      ref
          .read(repliedListPanelMessageProvider(widget.conversationKey).notifier)
          .state = msg.zimMessage;
      return;
    }

    AppNavigator.push(
      context,
      MessageRepliedListPage(
        conversationKey: widget.conversationKey,
        anchorMessage: msg.zimMessage,
        userInfos: _cachedUserInfoMap,
      ),
      toRight: true,
    );
  }

  /// 长按菜单选择「置顶消息」/「取消置顶」
  void _onPinMessage(MessageModel msg, bool isPinned) {
    final vm = ref.read(
      pinnedMessageListViewModelProvider(widget.conversationKey).notifier,
    );
    final future = isPinned
        ? vm.pinMessage(msg.zimMessage)
        : vm.unpinMessage(msg.zimMessage);
    future.catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  /// 消费「回到原文」的定位请求：先把消息补进列表，再滚过去并高亮
  Future<void> _handleLocateRequest(MessageLocateRequest request) async {
    if (_isLocating) return;
    _isLocating = true;
    try {
      final located = await vm.locateMessage(
        messageID: request.messageID,
        messageSeq: request.messageSeq,
      );
      if (!mounted) return;
      if (located == null) {
        showSimpleToast(context, '原消息已不在本地聊天记录中');
        return;
      }
      await _scrollToMessage(located);
    } catch (error) {
      if (mounted) APIErrorDialog.handleAPICallFailed(error);
    } finally {
      _isLocating = false;
      if (mounted) {
        ref
            .read(messageLocateRequestProvider(widget.conversationKey).notifier)
            .state = null;
      }
    }
  }

  /// 把目标消息滚进可视区并短暂高亮。
  ///
  /// ListView.builder 只构建可视区附近的条目，目标消息不在可视区时它的
  /// GlobalKey 还没有 context，没法直接 ensureVisible。因此这里一屏一屏地滚，
  /// 等它被构建出来再精确对齐。
  /// 源消息通常比当前可视区更老，所以先朝更老的方向找；没找到再回头朝更新的
  /// 方向找一遍（回复消息可能比当前位置更新）。
  Future<void> _scrollToMessage(ZIMMessage target) async {
    final keyString = _messageItemKeyString(target);

    if (await _seekMessageIntoView(keyString, towardOlder: true)) return;
    await _seekMessageIntoView(keyString, towardOlder: false);
  }

  /// 朝一个方向滚动查找目标消息。
  /// 返回 true 表示外层不需要再换方向找了（已经命中，或者页面已经销毁）。
  Future<bool> _seekMessageIntoView(
    String keyString, {
    required bool towardOlder,
  }) async {
    for (var attempt = 0; attempt < _kMaxScrollLocateAttempt; attempt++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_scrollController.hasClients) return true;

      final itemContext = _messageItemKeys[keyString]?.currentContext;
      if (itemContext != null) {
        await Scrollable.ensureVisible(
          itemContext,
          alignment: 0.5,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
        _highlightMessage(keyString);
        return true;
      }

      // reverse=true 时列表是倒着排的，更老的消息在 pixels 更大的方向
      final position = _scrollController.position;
      final delta = position.viewportDimension * 0.8;
      final isForward = towardOlder == widget.reverse;
      final nextOffset =
          (isForward ? position.pixels + delta : position.pixels - delta)
              .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (nextOffset == position.pixels) {
        // 这个方向已经滚到头了
        return false;
      }
      _scrollController.jumpTo(nextOffset);
    }
    return false;
  }

  void _highlightMessage(String keyString) {
    setState(() {
      _highlightedMessageKey = keyString;
    });
    _highlightResetTimer?.cancel();
    _highlightResetTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _highlightedMessageKey = null;
      });
    });
  }

  /// 消息被删除、或消息 ID 从本地态变成服务端态之后，老的 GlobalKey 就没用了，
  /// 顺手清掉，避免这张表随着会话一直涨。
  void _pruneMessageItemKeys(List<ZIMMessage> displayList) {
    if (_messageItemKeys.isEmpty) return;
    final aliveKeys = displayList.map(_messageItemKeyString).toSet();
    _messageItemKeys.removeWhere((key, _) => !aliveKeys.contains(key));
  }

  /// 消息在列表里的唯一标识：服务端消息用 messageID，本地未发成功的用 localMessageID
  String _messageItemKeyString(ZIMMessage message) {
    if (message.messageID != 0) return 'server:${message.messageID}';
    return 'local:${message.localMessageID}:${message.senderUserID}';
  }

  void _onMessageBubbleVisible(ZIMMessage message) {
    if (message.direction != ZIMMessageDirection.receive ||
        message.receiptStatus == ZIMMessageReceiptStatus.none) {
      return;
    }

    final key = _receiptMessageKey(message);
    if (_reportedReceiptMessageKeys.contains(key) ||
        _inFlightReceiptMessageKeys.contains(key) ||
        _pendingVisibleReceiptMessages.containsKey(key)) {
      return;
    }

    _pendingVisibleReceiptMessages[key] = message;
    _receiptFlushTimer ??= Timer(
      const Duration(milliseconds: 100),
      _flushVisibleMessageReceipts,
    );
  }

  Future<void> _flushVisibleMessageReceipts() async {
    _receiptFlushTimer = null;
    if (_pendingVisibleReceiptMessages.isEmpty) return;

    final pending = Map<String, ZIMMessage>.from(
      _pendingVisibleReceiptMessages,
    );
    _pendingVisibleReceiptMessages.clear();
    _inFlightReceiptMessageKeys.addAll(pending.keys);
    try {
      await vm.sendVisibleMessageReceiptsRead(pending.values.toList());
      _reportedReceiptMessageKeys.addAll(pending.keys);
    } catch (error) {
      debugPrint('[MessageReceipt] send visible-message read failed: $error');
    } finally {
      _inFlightReceiptMessageKeys.removeAll(pending.keys);
    }
  }

  String _receiptMessageKey(ZIMMessage message) {
    if (message.messageID != 0) return 'server:${message.messageID}';
    return 'local:${message.localMessageID}:${message.senderUserID}';
  }

  void _showEmojiReactionPopup(
    BuildContext context, {
    Function(String emoji)? onEmojiSelected,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            GestureDetector(
              onTap: () => overlayEntry.remove(),
              child: Container(color: Colors.black54.withOpacity(0.3)),
            ),
            Positioned(
              top: 120,
              left: 24,
              right: 24,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(
                    maxWidth: 360,
                    maxHeight: 400,
                  ),
                  child: EmojiPicker(
                    onEmojiSelected: (category, emoji) {
                      overlayEntry.remove();
                      onEmojiSelected?.call(emoji.emoji);
                    },
                    config: const Config(
                      emojiViewConfig: EmojiViewConfig(emojiSizeMax: 24),
                      categoryViewConfig: CategoryViewConfig(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(overlayEntry);
  }

  void _handleReactionSelected(MessageModel msg, String reaction) {
    if (msg.zimMessage.reactions.any(
      (r) => (r.reactionType == reaction && r.isSelfIncluded),
    )) {
      CommonAlert.show(
        context,
        actions: [
          CommonAlertAction(
            text: '增加 1 次表态次数',
            onTap: () async {
              vm.addMessageReaction(reaction, msg, 1).catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );
            },
          ),
          CommonAlertAction(
            text: '增加 5 次表态次数',
            onTap: () async {
              vm.addMessageReaction(reaction, msg, 5).catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );
            },
          ),
          CommonAlertAction(
            text: '增加 10 次表态次数',
            onTap: () async {
              vm.addMessageReaction(reaction, msg, 10).catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );
            },
          ),
          CommonAlertAction(
            text: '取消表态',
            isDestructive: true,
            onTap: () async {
              vm.removeMessageReaction(reaction, msg).catchError(
                    (error) => APIErrorDialog.handleAPICallFailed(error),
                  );
            },
          ),
        ],
      );
    } else if (msg.zimMessage.reactions.any(
      (r) => (r.reactionType == reaction && !r.isSelfIncluded),
    )) {
      vm
          .addMessageReaction(reaction, msg, 0)
          .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
    } else if (msg.zimMessage.reactions.indexWhere(
          (r) => r.reactionType == reaction,
        ) ==
        -1) {
      vm
          .addMessageReaction(reaction, msg, 0)
          .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
    }
  }

  void _handleQueryMoreReactionUserList(
    MessageModel messageModel,
    String reaction,
  ) {
    final page = MessageReactionsUserListPage(
      message: messageModel,
      initReaction: reaction,
      onGetUsersInfo: widget.onGetUsersInfo,
    );

    final isWide = AppNavigator.isWideScreen(context);

    if (isWide) {
      showDialog(
        context: context,
        builder: (_) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 600,
              maxHeight: 700,
            ),
            child: Material(
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(12),
              child: page,
            ),
          ),
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => FractionallySizedBox(heightFactor: 0.8, child: page),
      );
    }
  }

  Set<String> _getNeedFetchInfoUserIDs(List<ZIMMessage> messageList) {
    /// ====== 收集所有需要查询用户信息的 userID ======
    final Set<String> currentUserIDs = {};

    for (final msg in messageList) {
      // 1. 发送者
      currentUserIDs.add(msg.senderUserID);

      // 2. 撤回消息：operatedUserID
      if (msg is ZIMRevokeMessage) {
        ZIMRevokeMessage revokeMsg = msg;
        currentUserIDs.add(revokeMsg.operatedUserID);
      }

      // 3. Tips 消息：operatedUser.userID + targetUserList[].userID
      if (msg is ZIMTipsMessage) {
        ZIMTipsMessage tipsMsg = msg;
        if (tipsMsg.operatedUser != null) {
          currentUserIDs.add(tipsMsg.operatedUser!.userID);
        }
        for (final u in tipsMsg.targetUserList) {
          currentUserIDs.add(u.userID);
        }
      }

      // 4. 回复消息：源消息的发送者（气泡上方的概要条要展示它的名字）
      final repliedInfo = msg.repliedInfo;
      if (repliedInfo != null) {
        currentUserIDs.add(repliedInfo.senderUserID);
      }

      // 5. Reaction 用户
      if (msg.reactions.isNotEmpty) {
        for (final reaction in msg.reactions) {
          for (final userInfo in reaction.userList) {
            currentUserIDs.add(userInfo.userID);
          }
        }
      }

      // 6. 被 at 的用户
      if (msg.mentionedUserIDs.isNotEmpty) {
        for (final userID in msg.mentionedUserIDs) {
          currentUserIDs.add(userID);
        }
      }
    }

    return currentUserIDs;
  }
}

class _MessageReceiptVisibilityObserver extends StatefulWidget {
  final ScrollController scrollController;
  final VoidCallback onVisible;
  final Widget child;

  const _MessageReceiptVisibilityObserver({
    super.key,
    required this.scrollController,
    required this.onVisible,
    required this.child,
  });

  @override
  State<_MessageReceiptVisibilityObserver> createState() =>
      _MessageReceiptVisibilityObserverState();
}

class _MessageReceiptVisibilityObserverState
    extends State<_MessageReceiptVisibilityObserver> {
  bool _wasVisible = false;
  bool _checkScheduled = false;

  @override
  Widget build(BuildContext context) => widget.child;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_scheduleVisibilityCheck);
    _scheduleVisibilityCheck();
  }

  @override
  void didUpdateWidget(covariant _MessageReceiptVisibilityObserver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_scheduleVisibilityCheck);
      widget.scrollController.addListener(_scheduleVisibilityCheck);
    }
    _scheduleVisibilityCheck();
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_scheduleVisibilityCheck);
    super.dispose();
  }

  void _scheduleVisibilityCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted) return;
      _checkVisibility();
    });
  }

  void _checkVisibility() {
    final renderObject = context.findRenderObject();
    if (renderObject == null || !renderObject.attached) return;

    final viewport = RenderAbstractViewport.maybeOf(renderObject);
    if (viewport == null || !viewport.attached) return;

    final itemBounds = MatrixUtils.transformRect(
      renderObject.getTransformTo(viewport),
      renderObject.paintBounds,
    );
    final intersection = itemBounds.intersect(viewport.paintBounds);
    final isVisible = intersection.width > 0 && intersection.height > 0;

    if (isVisible && !_wasVisible) {
      widget.onVisible();
    }
    _wasVisible = isVisible;
  }
}
