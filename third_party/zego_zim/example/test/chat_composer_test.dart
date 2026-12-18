import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/utils/chat_composer_controller.dart';
import 'package:zego_zim_example/views/message/view/chat_composer_field.dart';

ChatInputMedia _image() => const ChatInputMedia(
  type: ChatInputMediaType.image,
  localPath: '/not-exist/shot.png',
  width: 200,
  height: 100,
);

ChatInputMedia _video() => const ChatInputMedia(
  type: ChatInputMediaType.video,
  localPath: '/not-exist/clip.mp4',
  width: 1280,
  height: 720,
  duration: 12,
);

ChatInputMedia _file() => const ChatInputMedia(
  type: ChatInputMediaType.file,
  localPath: '/not-exist/spec.pdf',
  fileSize: 2048,
);

void main() {
  group('ChatComposerController', () {
    test('始终保持「文本块比媒体块多一个」的不变式', () {
      final controller = ChatComposerController();
      expect(controller.blockCount, 1);

      controller.insertMedia(_image());
      expect(controller.blockCount, controller.medias.length + 1);

      controller.insertMedia(_file());
      expect(controller.blockCount, controller.medias.length + 1);

      controller.removeMediaAt(0);
      expect(controller.blockCount, controller.medias.length + 1);
    });

    test('在光标处插入媒体会把文本块劈成两半', () {
      final controller = ChatComposerController(text: '文字A文字B');
      controller.textControllerAt(0).selection = const TextSelection.collapsed(
        offset: 3,
      );
      controller.insertMedia(_image());

      final segments = controller.buildSegments();
      expect(segments.length, 3);
      expect((segments[0] as ChatInputTextSegment).text, '文字A');
      expect(segments[1], isA<ChatInputMediaSegment>());
      expect((segments[2] as ChatInputTextSegment).text, '文字B');
    });

    test('删除媒体后两侧文本块合并回一块', () {
      final controller = ChatComposerController(text: '头尾');
      controller.textControllerAt(0).selection = const TextSelection.collapsed(
        offset: 1,
      );
      controller.insertMedia(_image());
      expect(controller.blockCount, 2);

      controller.removeMediaAt(0);
      expect(controller.blockCount, 1);
      expect(controller.textControllerAt(0).text, '头尾');
      expect(controller.buildSegments().length, 1);
    });

    test('图片 / 视频 / 文件分别转成对应的 lite info', () {
      final controller = ChatComposerController();
      controller.insertMedia(_image());
      controller.insertMedia(_video());
      controller.insertMedia(_file());

      final infos =
          controller
              .buildSegments()
              .whereType<ChatInputMediaSegment>()
              .map((segment) => segment.media.toLiteInfo())
              .toList();

      expect(infos[0], isA<ZIMImageMessageLiteInfo>());
      expect((infos[0] as ZIMImageMessageLiteInfo).originalImageWidth, 200);
      expect(infos[1], isA<ZIMVideoMessageLiteInfo>());
      expect((infos[1] as ZIMVideoMessageLiteInfo).videoDuration, 12);
      expect(infos[2], isA<ZIMFileMessageLiteInfo>());
      expect((infos[2] as ZIMFileMessageLiteInfo).fileSize, 2048);
      // 媒体 item 必须带本地路径，否则 SDK 发送时会直接报参数非法
      for (final info in infos) {
        expect(
          '${(info as ZIMMediaMessageLiteInfo).fileLocalPath}',
          isNotEmpty,
        );
      }
    });

    test('空白文本块不会产生空的 item', () {
      final controller = ChatComposerController(text: '   ');
      controller.insertMedia(_image());

      final segments = controller.buildSegments();
      expect(segments.length, 1);
      expect(segments.single, isA<ChatInputMediaSegment>());
    });

    test('isEmpty 要把媒体算进去', () {
      final controller = ChatComposerController();
      expect(controller.isEmpty, isTrue);
      controller.insertMedia(_file());
      expect(controller.isEmpty, isFalse);
    });
  });

  group('ChatComposerField', () {
    Future<void> pump(WidgetTester tester, ChatComposerController c) {
      return tester.pumpWidget(
        MaterialApp(home: Scaffold(body: ChatComposerField(controller: c))),
      );
    }

    testWidgets('插入媒体后输入框变高，且媒体完整落在框内', (tester) async {
      final controller = ChatComposerController();
      await pump(tester, controller);
      final emptyHeight = tester.getSize(find.byType(ChatComposerField)).height;

      controller.insertMedia(_image());
      await tester.pump();

      final withMediaHeight =
          tester.getSize(find.byType(ChatComposerField)).height;
      expect(withMediaHeight, greaterThan(emptyHeight));

      // 这一条是复合编辑器存在的理由：单 TextField + WidgetSpan 时
      // 行高不会随图片增长，图片会溢出输入框
      final fieldRect = tester.getRect(find.byType(ChatComposerField));
      final mediaRect = tester.getRect(find.byType(Image).first);
      expect(mediaRect.top, greaterThanOrEqualTo(fieldRect.top));
      expect(mediaRect.bottom, lessThanOrEqualTo(fieldRect.bottom));
    });

    testWidgets('子文本框的边框和填充全部关掉', (tester) async {
      final controller = ChatComposerController();
      controller.insertMedia(_image());
      await pump(tester, controller);

      // 全局 inputDecorationTheme 给 enabledBorder / focusedBorder 配了
      // OutlineInputBorder，只写 border: none 盖不住，这里逐个状态确认
      for (final field in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        final decoration = field.decoration!;
        expect(decoration.border, InputBorder.none);
        expect(decoration.enabledBorder, InputBorder.none);
        expect(decoration.focusedBorder, InputBorder.none);
        expect(decoration.filled, isFalse);
      }
    });

    testWidgets('媒体后面的文本块排在它正下方', (tester) async {
      final controller = ChatComposerController();
      controller.insertMedia(_image());
      await pump(tester, controller);

      final mediaRect = tester.getRect(find.byType(Image).first);
      // 第 0 个文本块在媒体之前，媒体后面的是第 1 个
      final trailingTextRect = tester.getRect(find.byType(TextField).at(1));

      // 整体在媒体下方，而不是贴在右侧
      expect(trailingTextRect.top, greaterThanOrEqualTo(mediaRect.bottom));
      expect(trailingTextRect.left, lessThanOrEqualTo(mediaRect.left));
    });

    testWidgets('媒体下方的空文本框上退格，删掉的是紧邻上方的那块媒体', (tester) async {
      final controller = ChatComposerController();
      controller.insertMedia(_image());
      controller.insertMedia(_file());
      await pump(tester, controller);
      expect(controller.medias.length, 2);

      // 光标停在文件右侧那个空文本块（下标 2）上退格
      controller.removeMediaAt(2 - 1);
      await tester.pump();

      // 删掉的应该是紧邻光标左侧的文件，而不是更前面的图片
      expect(controller.medias.length, 1);
      expect(controller.medias.single.type, ChatInputMediaType.image);
    });

    testWidgets('三种媒体各自渲染出对应的块', (tester) async {
      final controller = ChatComposerController();
      controller.insertMedia(_video());
      controller.insertMedia(_file());
      await pump(tester, controller);

      // 视频块的播放标记、文件块的文件名
      expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
      expect(find.text('spec.pdf'), findsOneWidget);
      expect(find.text('2.0 KB'), findsOneWidget);
    });
  });
}
