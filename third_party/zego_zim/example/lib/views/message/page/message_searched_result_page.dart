import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_do_search_info_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/view_models/message/message_searched_result_view_model.dart';
import 'package:zego_zim_example/views/message/view/message_cell_view.dart';
import 'package:zego_zim/zego_zim.dart';

/// 消息搜索结果展示页
class MessageSearchedResultPage extends ConsumerStatefulWidget {
  final ZIMMessageSearchConfig searchConfig;
  final ConversationKey conversationKey;
  final ZIMMessageOrder order;
  late MessageDoSearchInfoModel _infoModel;

  MessageSearchedResultPage({
    super.key,
    required this.searchConfig,
    required this.conversationKey,
    this.order = ZIMMessageOrder.descending,
  });

  @override
  ConsumerState<MessageSearchedResultPage> createState() =>
      _MessageSearchedResultPageState();
}

class _MessageSearchedResultPageState
    extends ConsumerState<MessageSearchedResultPage> {
  final ScrollController _scrollController = ScrollController();
  late MessageSearchedResultViewModel vm;
  late MessageDoSearchInfoModel _infoModel;

  @override
  void initState() {
    super.initState();
    _infoModel = MessageDoSearchInfoModel(
      conversationKey: widget.conversationKey,
      config: widget.searchConfig,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultAsync = ref.watch(
      messageSearchedResultViewModelProvider(_infoModel),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('搜索结果'), centerTitle: true),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return resultAsync.when(
            data: (list) {
              //final orderedList = widget.order == ZIMMessageOrder.descending
              //    ? list
              //    : list.reversed.toList(); // 升序时反向展示（新消息在下）

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      key: const PageStorageKey('search_message_list_view'),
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
                              availableWidth: constraints.maxWidth, // ✅ 传入宽度
                              messageKey: MessageKey(
                                msg.zimMessage.localMessageID,
                                msg.zimMessage.senderUserID,
                                msg.zimMessage.orderKey,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  _buildLoadMoreButton(context),
                ],
              );
            },
            error: (err, _) => Center(child: Text('加载失败：$err')),
            loading: () => const Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }

  /// 点击加载更多按钮
  Widget _buildLoadMoreButton(BuildContext context) {
    vm = ref.read(messageSearchedResultViewModelProvider(_infoModel).notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ElevatedButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('点击加载更多'),
          onPressed: () async {
            final success = await vm.loadMore(
              order: widget.order,
              context: context,
            );
            if (!success) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('没有更多消息了')));
            }
          },
        ),
      ),
    );
  }

  /// 可选时间标签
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
}
