import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/views/message/item/multiple_msg_item.dart';

/// 混排消息气泡的尺寸口径回归。
///
/// 这里盯的是「混排里的图片不能比单发图片小一圈」：
/// 单图气泡 ImageMsgItem 固定尺寸模式下上限是 280 × 300，
/// 混排一度写死成 220 × 240，PC 横屏上整条气泡看着明显偏窄。
MessageModel _multipleMessage({required int width, required int height}) {
  final info = ZIMImageMessageLiteInfo(
      originalImageWidth: width,
      originalImageHeight: height,
    )
    // 给个下载地址，渲染时才会走 Image 组件（本地路径不存在会退化成占位框，
    // 那样就量不到尺寸了）；测试环境下网络请求失败不影响布局尺寸
    ..fileDownloadUrl = 'https://example.com/shot.png';
  return MessageModel(
    type: MessageType.multiple,
    zimMessage: ZIMMultipleMessage(messageInfoList: [info]),
  );
}

Future<Size> _renderImageSize(
  WidgetTester tester, {
  required Size screenSize,
  required double bubbleMaxWidth,
  int imageWidth = 1000,
  int imageHeight = 500,
}) async {
  tester.view.physicalSize = screenSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MultipleMsgItem(
          msg: _multipleMessage(width: imageWidth, height: imageHeight),
          maxWidth: bubbleMaxWidth,
        ),
      ),
    ),
  );
  return tester.getSize(find.byType(Image).first);
}

void main() {
  testWidgets('PC 横屏下图片按 280 的上限展示，和单图气泡一致', (tester) async {
    final size = await _renderImageSize(
      tester,
      // 宽于 desktopBreakpoint(1186)，走宽屏比例 0.65
      screenSize: const Size(1600, 900),
      bubbleMaxWidth: 600,
    );

    // 0.65 * 600 = 390，被绝对上限 280 压住
    expect(size.width, 280);
    expect(size.height, 140); // 2:1 的图
  });

  testWidgets('窄屏下由比例兜底，不会溢出气泡宽度', (tester) async {
    const bubbleMaxWidth = 260.0;
    final size = await _renderImageSize(
      tester,
      screenSize: const Size(420, 900),
      bubbleMaxWidth: bubbleMaxWidth,
    );

    // 0.85 * 260 = 221，小于 280，所以由比例决定
    expect(size.width, closeTo(221, 1));
    expect(size.width, lessThan(bubbleMaxWidth));
  });

  testWidgets('长图按高度上限收，不会把气泡拉得很长', (tester) async {
    final size = await _renderImageSize(
      tester,
      screenSize: const Size(1600, 900),
      bubbleMaxWidth: 600,
      imageWidth: 400,
      imageHeight: 2000,
    );

    expect(size.height, 300);
  });

  testWidgets('小图保持原始尺寸，不会被放大', (tester) async {
    final size = await _renderImageSize(
      tester,
      screenSize: const Size(1600, 900),
      bubbleMaxWidth: 600,
      imageWidth: 120,
      imageHeight: 90,
    );

    expect(size.width, 120);
  });
}
