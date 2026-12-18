import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';

class TipsMsgItem extends StatelessWidget {
  final MessageModel msg;

  const TipsMsgItem({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    final zimTips = msg.zimMessage as ZIMTipsMessage;

    final eventWidget = _buildTipsRichText(context, zimTips);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(child: eventWidget),
    );
  }

  /// ============================================================
  ///  🔵 构建富文本：支持蓝色可点击的用户名节点
  /// ============================================================
  Widget _buildTipsRichText(BuildContext context, ZIMTipsMessage tips) {
    final spans = <InlineSpan>[];

    // 文案统一由 MessageSummaryUtils 提供，气泡正文和会话列表 / 置顶栏
    // 那些概要展示的是同一份内容
    final String tipsContent = MessageSummaryUtils.summaryOfTipsMessage(tips);

    // 将模板文本中出现的用户名字段替换成可点击富文本
    return RichText(
      text: TextSpan(
        children: _convertToClickableUserSpans(
          context: context,
          content: tipsContent,
          tips: tips,
        ),
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      ),
      textAlign: TextAlign.center,
    );
  }

  /// ============================================================
  ///  🔵 将文本中所有出现的「username」替换为可点击蓝色 Span
  /// ============================================================
  List<InlineSpan> _convertToClickableUserSpans({
    required BuildContext context,
    required String content,
    required ZIMTipsMessage tips,
  }) {
    final operated = tips.operatedUser;
    final targets = tips.targetUserList;

    /// 构建 name → userId 映射（允许 name 为空）
    /// name 有优先级：userName > userID（若 userName 缺失）
    final Map<String, String> userMap = {};

    void addUser(ZIMUserInfo? u) {
      if (u == null) return;

      final userID = u.userID;
      final name = (u.userName.trim().isNotEmpty ?? false)
          ? u.userName.trim()
          : userID; // 若 userName 为空，fallback 到 userID

      userMap[name] = userID;

      // 若 userName 为空，需要额外允许用 userID 直接匹配
      if (u.userName.trim().isEmpty) {
        userMap[userID] = userID;
      }
    }

    addUser(operated);
    for (var t in targets) {
      addUser(t);
    }

    /// 识别「xxx」
    final regex = RegExp(r'「(.*?)」');
    final matches = regex.allMatches(content);

    List<InlineSpan> spans = [];
    int lastIndex = 0;

    for (final m in matches) {
      // 添加前部普通文本
      if (m.start > lastIndex) {
        spans.add(TextSpan(text: content.substring(lastIndex, m.start)));
      }

      String raw = m.group(1)?.trim() ?? '';

      /// 🟦 匹配逻辑：
      /// 1. raw 非空时，按 raw 匹配（可能是 userName 或 userID）
      /// 2. raw 为空时，使用 operated/targets 的 userID 填充匹配
      String? matchUserID;

      if (raw.isNotEmpty) {
        matchUserID = userMap[raw];
      } else {
        /// raw 为空 → fallback 匹配 userID
        /// 情况如：content = "「」" → 我们应该用 userID 匹配
        for (final entry in userMap.entries) {
          if (entry.key == entry.value) {
            matchUserID = entry.value; // key == value 说明是 userID
            break;
          }
        }
      }

      if (matchUserID != null) {
        /// 🔵 匹配成功 → 蓝色高亮可点击
        spans.add(
          TextSpan(
            text: raw.isNotEmpty ? raw : matchUserID,
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.w600,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                debugPrint("点击用户名: $raw → userID=$matchUserID");
              },
          ),
        );
      } else {
        /// 普通文本
        spans.add(TextSpan(text: raw));
      }

      lastIndex = m.end;
    }

    /// 添加尾部文本
    if (lastIndex < content.length) {
      spans.add(TextSpan(text: content.substring(lastIndex)));
    }

    return spans;
  }
}
