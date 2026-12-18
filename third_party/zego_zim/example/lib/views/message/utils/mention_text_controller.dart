import 'package:flutter/material.dart';

/// 输入框里把 @xxx 整体高亮的文本控制器。
///
/// [mentionLabels] 是当前这条消息里已经 @ 的完整文案（含 `@所有人`），
/// 由输入栏在每次 build 时同步进来 —— 只是赋值，不发通知，
/// 因为调用方本来就在重建，下一帧 buildTextSpan 自然会用上新值。
///
/// 只负责「染色」；光标把 @xxx 当整体跳过的逻辑在 ChatComposerField 里，
/// 那里才拿得到按键事件。两边共用 [matchMentionEndingAt] 判断边界。
class MentionTextEditingController extends TextEditingController {
  List<String> mentionLabels = const [];

  MentionTextEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final pattern = _buildPattern(mentionLabels);
    if (pattern == null) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    final mentionStyle = (style ?? const TextStyle()).copyWith(
      color: Theme.of(context).colorScheme.primary,
    );

    final children = <InlineSpan>[];
    text.splitMapJoin(
      pattern,
      onMatch: (match) {
        children.add(TextSpan(text: match.group(0), style: mentionStyle));
        return '';
      },
      onNonMatch: (nonMatch) {
        if (nonMatch.isNotEmpty) {
          children.add(TextSpan(text: nonMatch, style: style));
        }
        return '';
      },
    );

    return TextSpan(style: style, children: children);
  }

  /// [before] 末尾是不是正好是一个 @xxx，是则返回它，用于把光标整体跳过去
  static String? matchMentionEndingAt(String before, List<String> labels) {
    String? matched;
    for (final label in labels) {
      if (label.isEmpty || !before.endsWith(label)) continue;
      // 名字互为前缀时（@张三 / @张三丰）取更长的那个，避免只跳一半
      if (matched == null || label.length > matched.length) matched = label;
    }
    return matched;
  }

  /// [after] 开头是不是正好是一个 @xxx，是则返回它，用于把光标整体跳过去
  static String? matchMentionStartingAt(String after, List<String> labels) {
    String? matched;
    for (final label in labels) {
      if (label.isEmpty || !after.startsWith(label)) continue;
      // 同样取更长的那个，避免 @张三 先命中而把 @张三丰 跳了一半
      if (matched == null || label.length > matched.length) matched = label;
    }
    return matched;
  }

  static RegExp? _buildPattern(List<String> labels) {
    final valid = labels.where((label) => label.isNotEmpty).toList();
    if (valid.isEmpty) return null;
    // 长的排前面，避免 @张三 先匹配掉 @张三丰 的前半截
    valid.sort((a, b) => b.length.compareTo(a.length));
    return RegExp(valid.map(RegExp.escape).join('|'));
  }
}
