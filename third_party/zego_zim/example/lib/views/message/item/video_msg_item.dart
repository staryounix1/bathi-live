import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';

class VideoMsgItem extends StatelessWidget {
  final MessageModel msg;
  final double maxWidth;
  final VoidCallback? onTap;
  static const double _maxMobileDisplayRatio = 0.85;
  static const double _maxPcDisplayRatio = 0.65;

  const VideoMsgItem({
    Key? key,
    required this.msg,
    required this.maxWidth,
    this.onTap,
  }) : super(key: key);

  bool get isMobilePlatform => Platform.isAndroid || Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final m = msg.zimMessage as ZIMVideoMessage;

    final aspectRatio = m.videoFirstFrameWidth / m.videoFirstFrameHeight;
    final maxDisplayRatio = AppNavigator.isWideScreen(context)
        ? _maxPcDisplayRatio
        : _maxMobileDisplayRatio;
    final maxDisplayWidth = maxWidth * maxDisplayRatio;

    final Size displaySize = getDisplaySizeByAspectRatio(
      aspectRatio,
      maxDisplayWidth,
    );
    final displayWidth = displaySize.width;
    final displayHeight = displaySize.height;

    final isLocal = m.videoFirstFrameLocalPath.isNotEmpty;
    final sourceLabel = isLocal ? '本地首帧图' : 'URL 首帧图';

    return GestureDetector(
      onTap: () {
        if (isMobilePlatform) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VideoPlayerPage(
                videoUrl: m.fileDownloadUrl,
                localPath: m.fileLocalPath,
              ),
            ),
          );
        } else {
          showDialog(
            context: context,
            builder: (_) => Dialog(
              backgroundColor: Colors.black,
              insetPadding: const EdgeInsets.all(24),
              child: VideoPlayerPage(
                videoUrl: m.fileDownloadUrl,
                localPath: m.fileLocalPath,
              ),
            ),
          );
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: displayWidth,
          height: displayHeight,
          child: Stack(
            children: [
              Image.network(
                m.videoFirstFrameDownloadUrl,
                width: displayWidth,
                height: displayHeight,
                fit: BoxFit.cover,
              ),
              const Positioned.fill(
                child: Center(
                  child: Icon(
                    Icons.play_circle_filled,
                    size: 40,
                    color: Colors.white70,
                  ),
                ),
              ),
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    sourceLabel,
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ 根据宽高比与最大宽度计算合理的展示宽高（带弹性区间）
  Size getDisplaySizeByAspectRatio(double aspectRatio, double maxDisplayWidth) {
    // 可调整
    const minWidth = 120.0;
    const maxWidth = 280.0;
    const minHeight = 100.0;
    const maxHeight = 300.0;

    double width = maxDisplayWidth;
    double height;

    if (aspectRatio >= 2.0) {
      // 超宽图（如 16:5）
      height = 140;
      width = (height * aspectRatio).clamp(minWidth, maxWidth);
    } else if (aspectRatio >= 1.3) {
      height = 180;
      width = (height * aspectRatio).clamp(minWidth, maxWidth);
    } else if (aspectRatio >= 0.8) {
      width = 220;
      height = (width / aspectRatio).clamp(minHeight, maxHeight);
    } else if (aspectRatio >= 0.5) {
      width = 180;
      height = (width / aspectRatio).clamp(minHeight, maxHeight);
    } else {
      // 超高图
      width = 160;
      height = (width / aspectRatio).clamp(minHeight, maxHeight);
    }

    return Size(width, height);
  }
}

class VideoPlayerPage extends StatefulWidget {
  final String videoUrl;
  final String localPath;

  const VideoPlayerPage({
    Key? key,
    required this.videoUrl,
    required this.localPath,
  }) : super(key: key);

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  @override
  Widget build(BuildContext context) {
    final isLocal = widget.localPath.isNotEmpty;
    final videoPlayPath = isLocal ? widget.localPath : widget.videoUrl;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: VideoPlayerWidget(
                videoPlayPath: videoPlayPath,
                isLocal: isLocal,
              ),
            ),

            // 顶部返回按钮
            Positioned(
              top: 20,
              left: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),

            // 右下角标签
            Positioned(
              bottom: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isLocal ? '本地视频' : '网络视频',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    if (!isLocal)
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('模拟下载: ${widget.videoUrl}')),
                          );
                        },
                        icon: const Icon(
                          Icons.download,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String videoPlayPath;
  final bool isLocal;

  const VideoPlayerWidget({
    Key? key,
    required this.videoPlayPath,
    required this.isLocal,
  }) : super(key: key);

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _initVideoController();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initVideoController() async {
    if (widget.isLocal) {
      _controller = VideoPlayerController.file(File(widget.videoPlayPath));
    } else {
      final realUrl = await resolveRedirectUrl(widget.videoPlayPath);
      _controller = VideoPlayerController.networkUrl(Uri.parse(realUrl));
    }

    await _controller!.initialize();
    setState(() {});
    _controller!.play();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    print(
      '[DEMO] current play video width: ${_controller!.value.size.width}, height: ${_controller!.value.size.height}',
    );
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: _controller!.value.size.width,
        height: _controller!.value.size.height,
        child: VideoPlayer(_controller!),
      ),
    );
  }

  Future<String> resolveRedirectUrl(String url) async {
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(url))
        ..followRedirects = false;
      final response = await client.send(request);

      final location = response.headers['location'];
      if (response.isRedirect ||
          response.statusCode == 302 ||
          response.statusCode == 301 ||
          response.statusCode == 307 ||
          response.statusCode == 308) {
        if (location != null) {
          final redirectUri = Uri.parse(location);
          return redirectUri.hasScheme
              ? location
              : Uri.parse(url).resolveUri(redirectUri).toString();
        }
      }
      return url;
    } finally {
      client.close();
    }
  }
}
