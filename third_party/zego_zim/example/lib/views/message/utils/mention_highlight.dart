import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// 消息气泡里 @xxx 的高亮渲染。
///
/// 纯文本消息和图文混排消息（ZIMMultipleMessage 里的文字 item）共用这一份：
/// 混排消息原来是直接 Text(info.message)，@xxx 既不高亮也点不动。
///
/// @ 信息挂在**消息本身**上（isMentionAll + extendedData 里的 at_user_list），
/// 混排消息的 item 自己不带这些字段，所以要把父消息的值传进来。
class MentionHighlight {
  static const TextStyle _defaultTextStyle = TextStyle(
    color: Colors.black,
    fontSize: 14,
  );

  /// 按 @ 信息把 [text] 渲染成富文本；没有任何 @ 时退化成普通 Text
  static Widget buildText({
    required String text,
    required bool isMentionAll,
    required String extendedData,
    TextStyle style = _defaultTextStyle,
    void Function(String userID)? onTapUser,
  }) {
    final atList = parseAtUserList(extendedData);

    if (atList.isEmpty && !isMentionAll) {
      return Text(text, style: style);
    }

    // 匹配关键词优先用显示名，回落到 userID —— 和输入框插入时的口径一致
    final atDisplayNames = [
      if (isMentionAll) '@所有人',
      ...atList.map((e) => "@${e['display_name'] ?? e['user_id']}"),
    ];
    if (atDisplayNames.isEmpty) {
      return Text(text, style: style);
    }

    final pattern = RegExp('(${atDisplayNames.map(RegExp.escape).join('|')})');
    final spans = <TextSpan>[];

    text.splitMapJoin(
      pattern,
      onMatch: (match) {
        final matchText = match.group(0)!;

        if (matchText == '@所有人') {
          // @所有人 只改字色，不做点击
          spans.add(
            TextSpan(
              text: matchText,
              style: style.copyWith(
                color: const Color(0xFFFF9800),
                fontWeight: FontWeight.w700,
              ),
            ),
          );
        } else {
          final target = atList.firstWhere(
            (item) =>
                matchText == "@${item['display_name']}" ||
                matchText == "@${item['user_id']}",
            orElse: () => const {},
          );
          final userID = '${target['user_id'] ?? ''}';

          spans.add(
            TextSpan(
              text: matchText,
              style: style.copyWith(
                color: Colors.blue,
                fontWeight: FontWeight.w600,
              ),
              recognizer:
                  TapGestureRecognizer()
                    ..onTap = () {
                      debugPrint('点击了 $matchText (userID=$userID)');
                      onTapUser?.call(userID);
                    },
            ),
          );
        }
        return '';
      },
      onNonMatch: (nonMatch) {
        if (nonMatch.isNotEmpty) {
          spans.add(TextSpan(text: nonMatch, style: style));
        }
        return '';
      },
    );

    return RichText(text: TextSpan(children: spans), textAlign: TextAlign.left);
  }

  /// 从 extendedData 里取出 at_user_list，解析不出来就当没有 @
  static List<dynamic> parseAtUserList(String extendedData) {
    if (extendedData.isEmpty) return const [];
    try {
      final data = jsonDecode(extendedData);
      if (data is Map && data['at_user_list'] is List) {
        return data['at_user_list'] as List;
      }
    } catch (_) {}
    return const [];
  }
}
