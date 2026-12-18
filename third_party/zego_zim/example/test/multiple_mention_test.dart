import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/views/message/item/multiple_msg_item.dart';

/// 图文混排消息里的 @xxx 要和纯文本消息一样高亮可点。
/// 之前混排的文字 item 是直接 Text(info.message)，@ 既不变色也点不动。
String _extendedData() => jsonEncode({
  'at_user_list': [
    {'user_id': 'lzp2', 'display_name': '张三'},
  ],
});

MessageModel _multipleWithMention({bool isMentionAll = false}) {
  final message =
      ZIMMultipleMessage(
          messageInfoList: [ZIMTextMessageLiteInfo(message: '你好 @张三 收到请回复')],
        )
        ..isMentionAll = isMentionAll
        ..extendedData = _extendedData();
  return MessageModel(type: MessageType.multiple, zimMessage: message);
}

List<TextSpan> _spansOf(WidgetTester tester) {
  final richText = tester.widget<RichText>(find.byType(RichText).first);
  final spans = <TextSpan>[];
  richText.text.visitChildren((span) {
    if (span is TextSpan && span.text != null) spans.add(span);
    return true;
  });
  return spans;
}

void main() {
  Future<void> pump(WidgetTester tester, MessageModel msg) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MultipleMsgItem(msg: msg, maxWidth: 400)),
      ),
    );
  }

  testWidgets('混排消息里的 @xxx 渲染成蓝色且可点击', (tester) async {
    await pump(tester, _multipleWithMention());

    final mention = _spansOf(tester).firstWhere((s) => s.text == '@张三');
    expect(mention.style!.color, Colors.blue);
    // recognizer 非空才点得动
    expect(mention.recognizer, isNotNull);
  });

  testWidgets('@所有人 在混排消息里也走同一套高亮', (tester) async {
    final msg = _multipleWithMention(isMentionAll: true);
    (msg.zimMessage as ZIMMultipleMessage).messageInfoList = [
      ZIMTextMessageLiteInfo(message: '@所有人 开会了'),
    ];
    await pump(tester, msg);

    final mention = _spansOf(tester).firstWhere((s) => s.text == '@所有人');
    expect(mention.style!.color, const Color(0xFFFF9800));
  });

  testWidgets('没有 @ 信息时退化成普通文本，不做任何染色', (tester) async {
    final message = ZIMMultipleMessage(
      messageInfoList: [ZIMTextMessageLiteInfo(message: '普通文字')],
    );
    await pump(
      tester,
      MessageModel(type: MessageType.multiple, zimMessage: message),
    );

    expect(find.text('普通文字'), findsOneWidget);
    // Text 内部本来就是 RichText 渲染的，所以不能断言「没有 RichText」，
    // 要看的是有没有被高亮出来的片段
    final colored = _spansOf(
      tester,
    ).where((span) => span.style?.color == Colors.blue);
    expect(colored, isEmpty);
  });
}
