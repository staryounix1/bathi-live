import 'dart:io';

import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/views/message/item/image_msg_item.dart';
import 'package:zego_zim_example/views/message/item/video_msg_item.dart';
import 'package:zego_zim_example/views/message/utils/mention_highlight.dart';

/// 图文混排消息（ZIMMultipleMessage）的气泡内容。
///
/// messageInfoList 里的每个 item 就是输入框里的一段：文字段渲染成文本，
/// 图片段渲染成图片，顺序和发送时完全一致。
/// 下载图片要按 item 下标走 messageInfoIndex，否则 SDK 不知道下的是哪一张。
class MultipleMsgItem extends StatelessWidget {
  /// 媒体展示宽度占气泡可用宽度的比例，和单张图片 / 视频 / 文件气泡
  /// 用的是同一套口径，混排里的图片不该比单发时小一圈
  static const double _maxPcDisplayRatio = 0.65;
  static const double _maxMobileDisplayRatio = 0.85;

  /// 绝对上限同样对齐单图气泡（ImageMsgItem 固定尺寸模式下是 280 × 300），
  /// 否则 PC 横屏下整条混排气泡会明显偏窄
  static const double _maxMediaWidth = 280;
  static const double _maxMediaHeight = 300;
  static const double _minMediaWidth = 80;

  final MessageModel msg;
  final double maxWidth;

  /// 点图片时触发下载原图，第三个参数是这张图在 messageInfoList 里的下标
  final void Function(MessageModel msg, ZIMMediaFileType fileType, int index)?
  onNeedDownload;

  const MultipleMsgItem({
    super.key,
    required this.msg,
    required this.maxWidth,
    this.onNeedDownload,
  });

  @override
  Widget build(BuildContext context) {
    final multipleMsg = msg.zimMessage as ZIMMultipleMessage;
    final infoList = multipleMsg.messageInfoList;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < infoList.length; index++) ...[
            if (index > 0) const SizedBox(height: 6),
            _buildItem(context, multipleMsg, infoList[index], index),
          ],
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    ZIMMultipleMessage multipleMsg,
    ZIMMessageLiteInfo info,
    int index,
  ) {
    // 发送失败的 item，SDK 会把下标记在 failedIndexList 里
    final isFailed = multipleMsg.failedIndexList.contains(index);

    Widget content;
    if (info is ZIMTextMessageLiteInfo) {
      // @ 信息挂在父消息上（item 自己不带），所以从 multipleMsg 取
      content = MentionHighlight.buildText(
        text: info.message,
        isMentionAll: multipleMsg.isMentionAll,
        extendedData: multipleMsg.extendedData,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
      );
    } else if (info is ZIMImageMessageLiteInfo) {
      content = _buildImage(context, info, index);
    } else if (info is ZIMVideoMessageLiteInfo) {
      content = _buildVideo(context, info, index);
    } else if (info is ZIMFileMessageLiteInfo) {
      content = _buildFile(info, index);
    } else {
      content = const Text(
        '[暂不支持的内容]',
        style: TextStyle(fontSize: 13, color: Colors.grey),
      );
    }

    if (!isFailed) return content;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 4, top: 2),
          child: Icon(Icons.error_outline, size: 14, color: Color(0xFFEF4444)),
        ),
        Flexible(child: content),
      ],
    );
  }

  Widget _buildImage(
    BuildContext context,
    ZIMImageMessageLiteInfo info,
    int index,
  ) {
    final displaySize = _resolveImageDisplaySize(context, info);
    final imageProvider = _resolveImageProvider(info);

    if (imageProvider == null) {
      return Container(
        width: displaySize.width,
        height: displaySize.height,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          size: 20,
          color: Color(0xFF9CA3AF),
        ),
      );
    }

    return GestureDetector(
      // 和单张图片消息一样，点开进详情预览页（可切原图 / 大图 / 缩略图、下载）
      onTap: () => _openImageShowPage(context, info, index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image(
          image: imageProvider,
          width: displaySize.width,
          height: displaySize.height,
          fit: BoxFit.cover,
          errorBuilder:
              (context, error, stackTrace) => Container(
                width: displaySize.width,
                height: displaySize.height,
                color: const Color(0xFFE5E7EB),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.broken_image_outlined,
                  size: 20,
                  color: Color(0xFF9CA3AF),
                ),
              ),
        ),
      ),
    );
  }

  /// 视频 item：首帧 + 播放标记，和视频气泡一样单击弹出播放
  Widget _buildVideo(
    BuildContext context,
    ZIMVideoMessageLiteInfo info,
    int index,
  ) {
    final displaySize = _resolveDisplaySize(
      context,
      info.videoFirstFrameWidth,
      info.videoFirstFrameHeight,
    );
    final firstFrameProvider = _resolveProvider(
      localPaths: [info.videoFirstFrameLocalPath],
      urls: [info.videoFirstFrameDownloadUrl],
    );

    return GestureDetector(
      onTap: () => _openVideoPlayer(context, info),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: displaySize.width,
          height: displaySize.height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (firstFrameProvider != null)
                Image(image: firstFrameProvider, fit: BoxFit.cover)
              else
                const ColoredBox(color: Color(0xFF1F2937)),
              const Center(
                child: Icon(
                  Icons.play_circle_outline,
                  size: 28,
                  color: Colors.white70,
                ),
              ),
              if (info.videoDuration > 0)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    color: Colors.black45,
                    child: Text(
                      '${info.videoDuration}s',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 文件 item：和文件气泡一样是「图标 + 文件名 + 大小」，单击下载
  Widget _buildFile(ZIMFileMessageLiteInfo info, int index) {
    return GestureDetector(
      onTap:
          () => onNeedDownload?.call(msg, ZIMMediaFileType.originalFile, index),
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth * 0.8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.insert_drive_file_outlined,
              size: 22,
              color: Color(0xFF6B7280),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    info.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                  if (info.fileSize > 0)
                    Text(
                      _formatFileSize(info.fileSize),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openVideoPlayer(BuildContext context, ZIMVideoMessageLiteInfo info) {
    final page = VideoPlayerPage(
      videoUrl: info.fileDownloadUrl,
      localPath: '${info.fileLocalPath}',
    );
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      showDialog(
        context: context,
        builder:
            (_) => Dialog(
              backgroundColor: Colors.black,
              insetPadding: const EdgeInsets.all(24),
              child: page,
            ),
      );
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }

  /// 复用单张图片消息的详情预览页。
  ///
  /// 那个页面是按 [ZIMImageMessage] 写的，而混排消息里的图片是
  /// [ZIMImageMessageLiteInfo]，两者字段名完全一致，所以这里按 lite info
  /// 拼一个等价的 ZIMImageMessage 交给它，纯展示用途。
  /// 顺带把父消息的 localMessageID / senderUserID / orderKey 抄过去，
  /// 让详情页里 watch 的 messageVMProvider 能落到父消息上，下载进度才是实时的。
  void _openImageShowPage(
    BuildContext context,
    ZIMImageMessageLiteInfo info,
    int index,
  ) {
    final parent = msg.zimMessage;
    final imageMsg =
        ZIMImageMessage(
            info.fileLocalPath,
            thumbnailDownloadUrl: info.thumbnailDownloadUrl,
            thumbnailLocalPath: info.thumbnailLocalPath,
            largeImageDownloadUrl: info.largeImageDownloadUrl,
            largeImageLocalPath: info.largeImageLocalPath,
            originalImageWidth: info.originalImageWidth,
            originalImageHeight: info.originalImageHeight,
            largeImageWidth: info.largeImageWidth,
            largeImageHeight: info.largeImageHeight,
            thumbnailWidth: info.thumbnailWidth,
            thumbnailHeight: info.thumbnailHeight,
          )
          ..fileDownloadUrl = info.fileDownloadUrl
          ..fileName = info.fileName
          ..fileSize = info.fileSize
          ..localMessageID = parent.localMessageID
          ..senderUserID = parent.senderUserID
          ..orderKey = parent.orderKey;

    // 下载依然要带 messageInfoIndex，否则 SDK 不知道下的是第几张
    void onNeedDownloadImage(ZIMMediaFileType fileType) {
      onNeedDownload?.call(msg, fileType, index);
    }

    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      showDialog(
        context: context,
        builder:
            (_) => Dialog(
              child: ImageShowPage(
                imageMsg: imageMsg,
                isDesktop: true,
                onNeedDownloadImage: onNeedDownloadImage,
              ),
            ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (_) => ImageShowPage(
                imageMsg: imageMsg,
                onNeedDownloadImage: onNeedDownloadImage,
              ),
        ),
      );
    }
  }

  ImageProvider? _resolveImageProvider(ZIMImageMessageLiteInfo info) {
    return _resolveProvider(
      localPaths: [
        info.largeImageLocalPath,
        '${info.fileLocalPath}',
        info.thumbnailLocalPath,
      ],
      urls: [
        info.largeImageDownloadUrl,
        info.thumbnailDownloadUrl,
        info.fileDownloadUrl,
      ],
    );
  }

  /// 本地文件优先，没有再退回下载地址；都没有返回 null 走占位图
  ImageProvider? _resolveProvider({
    required List<String> localPaths,
    required List<String> urls,
  }) {
    for (final localPath in localPaths) {
      if (localPath.isNotEmpty && File(localPath).existsSync()) {
        return FileImage(File(localPath));
      }
    }
    for (final url in urls) {
      if (url.isNotEmpty) return NetworkImage(url);
    }
    return null;
  }

  Size _resolveImageDisplaySize(
    BuildContext context,
    ZIMImageMessageLiteInfo info,
  ) {
    return _resolveDisplaySize(
      context,
      info.originalImageWidth > 0
          ? info.originalImageWidth
          : info.largeImageWidth,
      info.originalImageHeight > 0
          ? info.originalImageHeight
          : info.largeImageHeight,
    );
  }

  /// 可用的最大展示宽度：先按气泡宽度取平台比例，再压到绝对上限。
  /// 窄屏由比例兜住不会溢出，宽屏由上限兜住不会一张图独占半屏。
  double _maxDisplayWidthOf(BuildContext context) {
    final ratio =
        AppNavigator.isWideScreen(context)
            ? _maxPcDisplayRatio
            : _maxMobileDisplayRatio;
    return (maxWidth * ratio).clamp(_minMediaWidth, _maxMediaWidth);
  }

  Size _resolveDisplaySize(BuildContext context, int rawWidth, int rawHeight) {
    final displayMaxWidth = _maxDisplayWidthOf(context);
    final originalWidth = rawWidth.toDouble();
    final originalHeight = rawHeight.toDouble();

    // 拿不到原始宽高（还没下载下来）时给一个 4:3 的占位框
    if (originalWidth <= 0 || originalHeight <= 0) {
      final width = displayMaxWidth * 0.75;
      return Size(width, width * 3 / 4);
    }

    final aspectRatio = originalWidth / originalHeight;
    var width = originalWidth.clamp(_minMediaWidth, displayMaxWidth);
    var height = width / aspectRatio;
    // 长图限一下高，免得一张图把整个气泡拉得很长
    if (height > _maxMediaHeight) {
      height = _maxMediaHeight;
      width = height * aspectRatio;
    }
    return Size(width, height);
  }
}
