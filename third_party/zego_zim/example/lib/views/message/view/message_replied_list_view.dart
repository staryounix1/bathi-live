import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/message/message_reply_provider.dart';
import 'package:zego_zim_example/view_models/message/message_replied_list_view_model.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';
import 'package:zego_zim_example/views/message/item/audio_msg_item.dart';
import 'package:zego_zim_example/views/message/item/file_msg_item.dart';
import 'package:zego_zim_example/views/message/item/image_msg_item.dart';
import 'package:zego_zim_example/views/message/item/video_msg_item.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

/// 回复列表详情（模仿飞书的「话题」面板）。
///
/// 数据来源是 SDK 的 queryMessageRepliedList：传入回复树里的任意一条消息，
/// 都会返回同一棵树 —— 顶部是源消息，下面是所有回复消息。
/// 每条消息右侧提供「回到原文」，由外部 [onRequestLocate] 去做真正的跳转。
///
/// 文本 / 自定义 / 合并消息按一行概要展示；图片、视频、语音、文件这类媒体消息
/// 则和聊天气泡里一样渲染真实内容，复用同一批 item widget。
class MessageRepliedListView extends ConsumerWidget {
  /// 被点击的那条消息，作为查询回复树的锚点。
  final ZIMMessage anchorMessage;

  final Map<String, UserInfoModel>? userInfos;

  /// 点击「回到原文」，把目标消息交给外部去定位。
  final void Function(ZIMMessage target)? onRequestLocate;

  const MessageRepliedListView({
    super.key,
    required this.anchorMessage,
    this.userInfos,
    this.onRequestLocate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncModel = ref.watch(
      messageRepliedListViewModelProvider(anchorMessage),
    );

    return asyncModel.when(
      data: (model) => _buildContent(context, ref, model),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _buildError(context, ref, error),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    MessageRepliedListModel model,
  ) {
    final rootInfo = model.rootRepliedInfo;
    final isLoadingMore =
        ref.watch(messageRepliedListViewModelProvider(anchorMessage)).isLoading;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _buildRootMessageCard(rootInfo),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text(
                '${rootInfo.repliedCount} 条回复',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(child: Divider(height: 1)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        if (model.replyList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                '还没有回复',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ),
        ...model.replyList.map(_buildReplyMessageRow),
        if (model.hasMore)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child:
                  isLoadingMore
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : TextButton(
                        onPressed: () {
                          ref
                              .read(
                                messageRepliedListViewModelProvider(
                                  anchorMessage,
                                ).notifier,
                              )
                              .loadMoreRepliedList()
                              .catchError(
                                (error) =>
                                    APIErrorDialog.handleAPICallFailed(error),
                              );
                        },
                        child: const Text('加载更多回复'),
                      ),
            ),
          ),
      ],
    );
  }

  /// 顶部的根消息卡片
  Widget _buildRootMessageCard(ZIMMessageRootRepliedInfo rootInfo) {
    // 根消息可能已被删除 / 查不到 / 本地还没同步，三种情况文案各不相同，
    // 统一由 MessageSummaryUtils 给，不在视图里另写一套
    final unavailableText = MessageSummaryUtils.unavailableTextOf(
      rootInfo.state,
      hasMessage: rootInfo.message != null,
      isRoot: true,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(6),
      ),
      child: _RepliedMessageRow(
        anchorMessage: anchorMessage,
        message: unavailableText == null ? rootInfo.message : null,
        unavailableText: unavailableText,
        senderUserID: rootInfo.senderUserID,
        sentTime: rootInfo.sentTime,
        isRoot: true,
        userInfos: userInfos,
        onRequestLocate: onRequestLocate,
      ),
    );
  }

  /// 每一条回复消息
  Widget _buildReplyMessageRow(ZIMMessage message) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: _RepliedMessageRow(
        anchorMessage: anchorMessage,
        message: message,
        senderUserID: message.senderUserID,
        sentTime: message.timestamp,
        isRoot: false,
        userInfos: userInfos,
        onRequestLocate: onRequestLocate,
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '回复列表加载失败：$error',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                ref
                    .read(
                      messageRepliedListViewModelProvider(
                        anchorMessage,
                      ).notifier,
                    )
                    .refreshRepliedList();
              },
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 详情页里的一行消息：左侧头像，中间「昵称 + 时间 + 内容」，右侧「回到原文」。
class _RepliedMessageRow extends ConsumerWidget {
  /// 回复树的锚点消息，用于取到详情页自己的 VM（下载媒体文件要用）
  final ZIMMessage anchorMessage;

  /// 这一行对应的消息；为 null 表示消息已不可用，只渲染 [unavailableText]
  final ZIMMessage? message;
  final String? unavailableText;

  final String senderUserID;
  final int sentTime;
  final bool isRoot;
  final Map<String, UserInfoModel>? userInfos;
  final void Function(ZIMMessage target)? onRequestLocate;

  const _RepliedMessageRow({
    required this.anchorMessage,
    required this.message,
    required this.senderUserID,
    required this.sentTime,
    required this.isRoot,
    this.unavailableText,
    this.userInfos,
    this.onRequestLocate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userInfo = userInfos?[senderUserID];
    final displayName =
        (userInfo?.userName.isNotEmpty ?? false)
            ? userInfo!.userName
            : senderUserID;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: SVGNetworkAvatar(
            avatarUrl: userInfo?.userAvatarUrl ?? '',
            displayName: displayName,
            type: AvatarType.user,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isRoot ? FontWeight.w600 : FontWeight.w500,
                        color: const Color(0xFF374151),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatTime(sentTime),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              // 媒体消息要按真实宽度渲染，这里用 LayoutBuilder 拿到行内可用宽度，
              // 免得手算头像、间距、按钮各占多少
              LayoutBuilder(
                builder:
                    (context, constraints) =>
                        _buildContent(ref, constraints.maxWidth),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        // 源消息 / 回复消息都支持回到原文；查不到的消息不给入口
        IconButton(
          icon: const Icon(Icons.my_location_outlined, size: 16),
          color: const Color(0xFF2563EB),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          tooltip: '回到原文',
          onPressed:
              message == null ? null : () => onRequestLocate?.call(message!),
        ),
      ],
    );
  }

  Widget _buildContent(WidgetRef ref, double maxWidth) {
    final zimMessage = message;
    if (zimMessage == null) {
      // unavailableText 必然由调用方给出；这里只是防御性兜底
      return _buildSummaryText(unavailableText ?? '[消息不可用]', italic: true);
    }

    // 媒体消息的展示依赖 MessageModel 上的下载进度和本地路径，
    // 这份状态和聊天列表共用同一个 messageVMProvider
    final msgModel = ref.watch(
      messageVMProvider(
        MessageKey(
          zimMessage.localMessageID,
          zimMessage.senderUserID,
          zimMessage.orderKey,
        ),
      ),
    );
    // VM 还没来得及同步时先按当前消息兜底渲染，避免闪一下「不支持的消息类型」
    final msg =
        msgModel.type == MessageType.unknown
            ? MessageModel(
              type: MessageModel.getMessageType(zimMessage.type),
              zimMessage: zimMessage,
            )
            : msgModel;

    switch (msg.type) {
      case MessageType.image:
        return ImageMsgItem(
          msg: msg,
          maxWidth: maxWidth,
          // 详情面板比聊天区窄得多，用固定展示尺寸会把这一列撑爆，
          // 这里改成按可用宽度自适应
          fixedDisplaySize: false,
          onNeedDownload:
              (msg, fileType) => _downloadMediaFile(ref, msg, fileType),
        );
      case MessageType.video:
        return VideoMsgItem(msg: msg, maxWidth: maxWidth);
      case MessageType.audio:
        return AudioMsgItem(msg: msg);
      case MessageType.file:
        return FileMsgItem(
          msg: msg,
          maxWidth: maxWidth,
          onDownload:
              (msg) =>
                  _downloadMediaFile(ref, msg, ZIMMediaFileType.originalFile),
        );
      default:
        // 文本 / 自定义 / 合并 / 撤回等仍然只展示一行概要
        return _buildSummaryText(
          MessageSummaryUtils.summaryOfMessage(msg.zimMessage),
        );
    }
  }

  Widget _buildSummaryText(String text, {bool italic = false}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        color: const Color(0xFF1F2937),
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      ),
    );
  }

  void _downloadMediaFile(
    WidgetRef ref,
    MessageModel msg,
    ZIMMediaFileType fileType,
  ) {
    ref
        .read(messageRepliedListViewModelProvider(anchorMessage).notifier)
        .downloadMediaFile(msg, fileType)
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  String _formatTime(int timestamp) {
    if (timestamp <= 0) return '';
    return DateFormat(
      'MM-dd HH:mm',
    ).format(DateTime.fromMillisecondsSinceEpoch(timestamp));
  }
}

/// 回复列表详情面板：宽屏下从聊天页右侧浮出来的容器。
///
/// 窄屏走的是独立路由页 MessageRepliedListPage，不会用到这个组件。
/// 面板只负责发出「回到原文」的定位请求，真正的查询 + 滚动 + 高亮
/// 由消息列表页消费 messageLocateRequestProvider 完成。
class MessageRepliedListPanel extends ConsumerWidget {
  final ConversationKey conversationKey;
  final ZIMMessage anchorMessage;
  final Map<String, UserInfoModel>? userInfos;

  const MessageRepliedListPanel({
    super.key,
    required this.conversationKey,
    required this.anchorMessage,
    this.userInfos,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    '回复详情',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: '关闭',
                  onPressed: () => _closePanel(ref),
                ),
              ],
            ),
          ),
          Expanded(
            child: MessageRepliedListView(
              anchorMessage: anchorMessage,
              userInfos: userInfos,
              onRequestLocate: (target) {
                ref
                    .read(
                      messageLocateRequestProvider(conversationKey).notifier,
                    )
                    .state = MessageLocateRequest(
                  messageID: target.messageID,
                  messageSeq: target.messageSeq,
                  nonce: nextLocateRequestNonce(),
                );
                // 聊天区这会儿蒙着一层遮罩，浮层不收掉的话跳过去的消息
                // 是灰的，等于白跳；收掉正好回到干净的聊天页
                _closePanel(ref);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _closePanel(WidgetRef ref) {
    ref.read(repliedListPanelMessageProvider(conversationKey).notifier).state =
        null;
  }
}
