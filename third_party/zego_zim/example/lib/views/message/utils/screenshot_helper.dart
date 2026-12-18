import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screen_capturer/screen_capturer.dart';

/// 截图 / 剪贴板取图的统一入口。
///
/// 这两件事都做不到纯 Dart 实现：
///   - Flutter 自带的 Clipboard 只认文本，读不到剪贴板里的图片；
///   - Dart 侧也抓不到 Flutter 窗口之外的屏幕像素。
/// 所以走 screen_capturer 插件，由它调用各平台自带的截图能力
/// （macOS 的 screencapture -i，Windows 的随包 ScreenCapture.exe）。
/// 这也意味着框选、按 Esc 取消这些交互都是系统原生的，不需要自己画选框。
class ScreenshotHelper {
  /// 只在桌面端提供截图入口：移动端有系统级的截图手势，插件也不支持
  static bool get isScreenshotSupported {
    return defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// 剪贴板取图在 Linux 上插件也支持，但本 demo 只声明 Win / macOS
  static bool get isClipboardImageSupported => isScreenshotSupported;

  /// macOS 需要「屏幕录制」权限，第一次会弹系统授权面板。
  /// 返回 false 表示还没授权，调用方不要再往下走截图。
  static Future<bool> ensureScreenCaptureAccess() async {
    if (defaultTargetPlatform != TargetPlatform.macOS) return true;

    final isAllowed = await ScreenCapturer.instance.isAccessAllowed();
    if (isAllowed) return true;

    await ScreenCapturer.instance.requestAccess();
    return false;
  }

  /// 拉起系统框选截图。
  ///
  /// [copyToClipboard] 为 true 时同时写进系统剪贴板，这样用户既可以直接
  /// Ctrl+V 贴进输入框，也可以贴到别的应用里。
  /// 用户按 Esc 取消框选时插件拿不到图，这里返回 null。
  static Future<ScreenshotResult?> captureRegion({
    bool copyToClipboard = true,
  }) async {
    final imagePath = await _makeScreenshotFilePath();
    final captured = await ScreenCapturer.instance.capture(
      mode: CaptureMode.region,
      imagePath: imagePath,
      copyToClipboard: copyToClipboard,
    );
    if (captured == null) return null;

    return ScreenshotResult(
      filePath: captured.imagePath ?? imagePath,
      width: captured.imageWidth ?? 0,
      height: captured.imageHeight ?? 0,
    );
  }

  /// 读剪贴板里的图片并落盘。
  ///
  /// 发送图片消息需要一个真实的 fileLocalPath，剪贴板给的是裸字节，
  /// 所以这里统一先写到临时目录再把路径交出去。
  /// 剪贴板里没有图片（比如只复制了文字）时返回 null。
  static Future<ScreenshotResult?> readImageFromClipboard() async {
    if (!isClipboardImageSupported) return null;

    final Uint8List? imageBytes =
        await ScreenCapturer.instance.readImageFromClipboard();
    if (imageBytes == null || imageBytes.isEmpty) return null;

    final filePath = await _makeScreenshotFilePath();
    final file = File(filePath);
    await file.writeAsBytes(imageBytes);

    final decoded = await decodeImageFromList(imageBytes);
    return ScreenshotResult(
      filePath: filePath,
      width: decoded.width,
      height: decoded.height,
    );
  }

  static Future<String> _makeScreenshotFilePath() async {
    final dir = await getTemporaryDirectory();
    final screenshotDir = Directory('${dir.path}/zim_screenshots');
    if (!screenshotDir.existsSync()) {
      screenshotDir.createSync(recursive: true);
    }
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${screenshotDir.path}/screenshot_$timestamp.png';
  }
}

/// 一张截出来 / 粘出来的图
class ScreenshotResult {
  final String filePath;
  final int width;
  final int height;

  const ScreenshotResult({
    required this.filePath,
    required this.width,
    required this.height,
  });
}
