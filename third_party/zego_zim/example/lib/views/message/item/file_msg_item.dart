import 'dart:io';

import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';

typedef FileActionCallback = void Function(MessageModel msg);

class FileMsgItem extends StatelessWidget {
  final MessageModel msg;
  final double maxWidth;
  final FileActionCallback? onDownload;
  final FileActionCallback? onOpen;

  static const double _maxPCDisplayRatio = 0.65;
  static const double _maxMobileDisplayRatio = 0.85;

  const FileMsgItem({
    Key? key,
    required this.msg,
    required this.maxWidth,
    this.onDownload,
    this.onOpen,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 强制按 ZIMFileMessage 解析（根据你的实际 SDK 类型调整）
    final fileMsg = msg.zimMessage as ZIMFileMessage;

    final fileName = _extractFileName(fileMsg);
    final fileSize = fileMsg.fileSize;
    final localPath = _extractLocalPath(fileMsg);

    final isSelf = msg.zimMessage.direction == ZIMMessageDirection.send;

    final progress = (fileSize == 0)
        ? 0.0
        : (isSelf
            ? (msg.currentUploadSize / fileSize).clamp(0.0, 1.0)
            : (msg.currentDownloadOriginalFileSize / fileSize).clamp(
                0.0,
                1.0,
              ));

    final downloading = !isSelf &&
        msg.zimMessage.sentStatus == ZIMMessageSentStatus.sending &&
        _isDownloadingLike(msg);

    final displayWidth = AppNavigator.isWideScreen(context)
        ? maxWidth * _maxPCDisplayRatio
        : maxWidth;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: displayWidth),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // file preview icon + circular progress overlay
            Stack(
              alignment: Alignment.center,
              children: [
                _buildFilePreviewBox(fileName),
                // progress overlay when downloading/uploading
                if (downloading)
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 3,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 6),

            // name + size column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _humanReadableSize(fileSize),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // right action: open if local path exists else download
            if (localPath != null && localPath.isNotEmpty)
              Tooltip(
                message: '打开本地文件',
                child: IconButton(
                  icon: const Icon(Icons.folder_open_outlined),
                  onPressed: () => onOpen?.call(msg),
                ),
              )
            else if (!isSelf)
              Tooltip(
                message: '下载',
                child: IconButton(
                  icon: const Icon(Icons.file_download_outlined),
                  onPressed: () => onDownload?.call(msg),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilePreviewBox(String fileName) {
    final ext = _fileExtension(fileName).toLowerCase();
    final iconData = _fileIconForExt(ext);
    final color = _fileIconColorForExt(ext);

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconData, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              ext.isEmpty ? '文件' : ext.toUpperCase(),
              style: TextStyle(fontSize: 10, color: color),
            ),
          ],
        ),
      ),
    );
  }

  // 简单扩展，按常见后缀返回图标（可继续完善）
  IconData _fileIconForExt(String ext) {
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'zip':
      case 'rar':
        return Icons.archive;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'txt':
        return Icons.note;
      case 'mp3':
      case 'wav':
        return Icons.audiotrack;
      case 'mp4':
      case 'mov':
      case 'avi':
        return Icons.videocam;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _fileIconColorForExt(String ext) {
    switch (ext) {
      case 'pdf':
        return Colors.red.shade700;
      case 'zip':
      case 'rar':
        return Colors.orange.shade700;
      case 'doc':
      case 'docx':
        return Colors.blue.shade700;
      case 'xls':
      case 'xlsx':
        return Colors.green.shade700;
      case 'ppt':
      case 'pptx':
        return Colors.deepOrange.shade700;
      case 'mp3':
      case 'wav':
        return Colors.purple.shade700;
      case 'mp4':
      case 'mov':
      case 'avi':
        return Colors.indigo.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  String _extractFileName(ZIMFileMessage fileMsg) {
    // 尝试从字段里取文件名（根据 SDK 字段调整）
    if ((fileMsg.fileName ?? '').isNotEmpty) return fileMsg.fileName;
    // 回退：从 download url 解析
    final url = fileMsg.fileDownloadUrl ?? '';
    if (url.isNotEmpty) {
      try {
        final uri = Uri.parse(url);
        final last = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
        if (last.isNotEmpty) return last;
      } catch (_) {}
    }
    return '未知文件';
  }

  String _fileExtension(String name) {
    final idx = name.lastIndexOf('.');
    if (idx == -1) return '';
    return name.substring(idx + 1);
  }

  String _humanReadableSize(int size) {
    if (size <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    double s = size.toDouble();
    int i = 0;
    while (s >= 1024 && i < suffixes.length - 1) {
      s /= 1024;
      i++;
    }
    return '${s.toStringAsFixed(s >= 100 || i == 0 ? 0 : 1)} ${suffixes[i]}';
  }

  String? _extractLocalPath(ZIMFileMessage m) {
    // SDK 字段名可能不同，请根据实际字段调整
    if ((m.fileLocalPath ?? '').isNotEmpty) return m.fileLocalPath;
    if ((m.fileDownloadUrl ?? '').isNotEmpty) {
      // 有些实现会在下载后将 local path 写入某个字段，这里先返回 null
    }
    return null;
  }

  bool _isDownloadingLike(MessageModel m) {
    return m.currentDownloadOriginalFileSize > 0;
  }
}
