import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/message/message_reply_provider.dart';
import 'package:zego_zim_example/view_models/message/pinned_message_list_view_model.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';

/// 聊天页导航栏下方的置顶消息栏。
///
/// 多条置顶时默认只露出最近置顶的那一条，右边给一个「N 条」的展开入口，
/// 免得置顶一多就把聊天区吃掉半屏（飞书 / WhatsApp 都是这个思路）。
/// 展开后是一个限高的可滚动列表，每条右侧都有「回到原文」和「取消置顶」。
class PinnedMessageBar extends ConsumerStatefulWidget {
  final ConversationKey conversationKey;
  final Map<String, UserInfoModel>? userInfos;

  const PinnedMessageBar({
    super.key,
    required this.conversationKey,
    this.userInfos,
  });

  @override
  ConsumerState<PinnedMessageBar> createState() => _PinnedMessageBarState();
}

class _PinnedMessageBarState extends ConsumerState<PinnedMessageBar> {
  /// 展开后列表的最大高度，超出部分自己滚
  static const double _kExpandedMaxHeight = 168;

  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final pinnedAsync = ref.watch(
      pinnedMessageListViewModelProvider(widget.conversationKey),
    );

    // 置顶列表是异步补齐的，拉取中和失败都不该打扰聊天，安静地不占位
    final pinnedList = pinnedAsync.value ?? const <ZIMMessage>[];
    if (pinnedList.isEmpty) return const SizedBox.shrink();

    final isCollapsible = pinnedList.length > 1;
    final visibleList =
        (_isExpanded || !isCollapsible) ? pinnedList : [pinnedList.first];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _kExpandedMaxHeight),
            child: ListView.separated(
              shrinkWrap: true,
              physics:
                  _isExpanded
                      ? const ClampingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: visibleList.length,
              separatorBuilder:
                  (_, __) => Divider(height: 1, color: Colors.amber.shade100),
              itemBuilder:
                  (context, index) => _buildPinnedRow(visibleList[index]),
            ),
          ),
          if (isCollapsible) _buildExpandToggle(pinnedList.length),
        ],
      ),
    );
  }

  Widget _buildPinnedRow(ZIMMessage message) {
    final pinnedUserInfo = widget.userInfos?[message.pinnedUserID];
    final pinnedUserName =
        (pinnedUserInfo?.userName.isNotEmpty ?? false)
            ? pinnedUserInfo!.userName
            : message.pinnedUserID;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      child: Row(
        children: [
          Transform.rotate(
            angle: 0.7,
            child: const Icon(
              Icons.push_pin,
              size: 14,
              color: Color(0xFFD97706),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MessageSummaryUtils.summaryOfMessage(message),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$pinnedUserName 置顶于 ${_formatPinnedTime(message.pinnedTime)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.my_location_outlined, size: 16),
            color: const Color(0xFF2563EB),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            tooltip: '回到原文',
            onPressed: () => _locateMessage(message),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            color: const Color(0xFF6B7280),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            tooltip: '取消置顶',
            onPressed: () => _unpinMessage(message),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandToggle(int totalCount) {
    return InkWell(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.amber.shade100)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isExpanded ? '收起' : '共 $totalCount 条置顶',
              style: const TextStyle(fontSize: 11, color: Color(0xFF92400E)),
            ),
            const SizedBox(width: 2),
            Icon(
              _isExpanded ? Icons.expand_less : Icons.expand_more,
              size: 14,
              color: const Color(0xFF92400E),
            ),
          ],
        ),
      ),
    );
  }

  /// 「回到原文」复用回复详情那套定位链路：这里只发请求，
  /// 真正的查询 + 滚动 + 高亮由消息列表页完成
  void _locateMessage(ZIMMessage message) {
    ref
        .read(messageLocateRequestProvider(widget.conversationKey).notifier)
        .state = MessageLocateRequest(
      messageID: message.messageID,
      messageSeq: message.messageSeq,
      nonce: nextLocateRequestNonce(),
    );
  }

  void _unpinMessage(ZIMMessage message) {
    ref
        .read(
          pinnedMessageListViewModelProvider(widget.conversationKey).notifier,
        )
        .unpinMessage(message)
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  String _formatPinnedTime(int pinnedTime) {
    if (pinnedTime <= 0) return '';
    // 兼容部分平台可能返回秒级时间戳
    final milliseconds =
        pinnedTime < 100000000000 ? pinnedTime * 1000 : pinnedTime;
    return DateFormat(
      'MM-dd HH:mm',
    ).format(DateTime.fromMillisecondsSinceEpoch(milliseconds));
  }
}
