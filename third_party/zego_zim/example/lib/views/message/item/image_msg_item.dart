import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/view_models/message/message_view_model.dart';

class ImageMsgItem extends StatelessWidget {
  static const double _maxMobileDisplayRatio = 0.85;
  static const double _maxPcDisplayRatio = 0.65;
  static const double _minDisplayWidth = 80;
  static const double _minDisplayHeight = 60;

  final MessageModel msg;
  final double maxWidth;
  final bool fixedDisplaySize;
  final void Function(MessageModel, ZIMMediaFileType)? onNeedDownload;

  const ImageMsgItem({
    super.key,
    required this.msg,
    required this.maxWidth,
    this.fixedDisplaySize = true,
    this.onNeedDownload,
  });

  @override
  Widget build(BuildContext context) {
    final isSent = msg.zimMessage.direction == ZIMMessageDirection.send;

    return _buildImageMessageWidget(context, msg, isSent);
  }

  Widget _buildImageMessageWidget(
    BuildContext context,
    MessageModel msg,
    bool isSent,
  ) {
    final imageMsg = msg.zimMessage as ZIMImageMessage;
    final imageInfo = _resolveImagePathAndSize(imageMsg);
    final imagePath = imageInfo['path'] as String;
    final imageWidth = imageInfo['width'] as int;
    final imageHeight = imageInfo['height'] as int;
    final sourceType = imageInfo['source'] as String;

    if (imagePath.isEmpty) {
      return _buildPlaceholderImage();
    }

    final imageProvider = _resolveImageProvider(imagePath);
    final originalWidth = imageWidth.toDouble();
    final originalHeight = imageHeight.toDouble();
    final aspectRatio = (originalWidth > 0 && originalHeight > 0)
        ? originalWidth / originalHeight
        : 1.0;

    double displayWidth = originalWidth;
    double displayHeight = originalHeight;
    print(
      '[DEMO] original image displayWidth: $displayWidth, displayHeight: $displayHeight',
    );

    if (fixedDisplaySize) {
      const maxWidth = 280.0;
      const maxHeight = 300.0;
      const minWidth = 80.0;
      const minHeight = 60.0;

      final aspectRatio = originalWidth / originalHeight;

      if (aspectRatio >= 2.0) {
        // 横图，限制高度，按比例缩放
        displayHeight = 140; // 原来是 120
        displayWidth = (displayHeight * aspectRatio).clamp(minWidth, maxWidth);
      } else if (aspectRatio >= 1.3) {
        displayHeight = 180; // 原来是 150
        displayWidth = (displayHeight * aspectRatio).clamp(minWidth, maxWidth);
      } else if (aspectRatio >= 0.8) {
        displayWidth = 200; // 原来是 200
        displayHeight = (displayWidth / aspectRatio).clamp(
          minHeight,
          maxHeight,
        );
      } else if (aspectRatio >= 0.5) {
        displayWidth = 180; // 原来是 160
        displayHeight = (displayWidth / aspectRatio).clamp(
          minHeight,
          maxHeight,
        );
      } else {
        // 超高图
        displayWidth = 160; // 原来是 140
        displayHeight = (displayWidth / aspectRatio).clamp(
          minHeight,
          maxHeight,
        );
      }

      print(
        '[DEMO] after adjuste image displayWidth: $displayWidth, displayHeight: $displayHeight',
      );
    } else {
      final maxDisplayRatio = AppNavigator.isWideScreen(context)
          ? _maxPcDisplayRatio
          : _maxMobileDisplayRatio;

      final maxDisplayWidth = maxWidth * maxDisplayRatio;

      if (displayWidth > maxDisplayWidth) {
        displayWidth = maxDisplayWidth;
        displayHeight = displayWidth / aspectRatio;
      }
      if (displayWidth < _minDisplayWidth) {
        displayWidth = _minDisplayWidth;
        displayHeight = displayWidth / aspectRatio;
      }
      if (displayHeight < _minDisplayHeight) {
        displayHeight = _minDisplayHeight;
        displayWidth = displayHeight * aspectRatio;
      }
    }

    return GestureDetector(
      onTap: () => _openImageShowPage(context, imageMsg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: displayWidth,
            height: displayHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: imageProvider,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return _buildLoadingPlaceholder(
                        displayWidth,
                        displayHeight,
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholderImage(
                        displayWidth,
                        displayHeight,
                      );
                    },
                  ),
                  _buildSourceLabel(sourceType),
                ],
              ),
            ),
          ),
          _buildDownloadProgressBar(msg, displayWidth),
        ],
      ),
    );
  }

  void _openImageShowPage(BuildContext context, ZIMImageMessage imageMsg) {
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      // 在 PC 上使用独立窗口展示
      showDialog(
        context: context,
        builder: (_) => Dialog(
          child: ImageShowPage(
            imageMsg: imageMsg,
            isDesktop: true,
            onNeedDownloadImage: (fileType) {
              onNeedDownload?.call(msg, fileType);
            },
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ImageShowPage(
            imageMsg: imageMsg,
            onNeedDownloadImage: (fileType) {
              onNeedDownload?.call(msg, fileType);
            },
          ),
        ),
      );
    }
  }

  /// 返回值结构: { 'path': String, 'width': int, 'height': int, 'source': String }
  Map<String, dynamic> _resolveImagePathAndSize(ZIMImageMessage imageMsg) {
    // 优先本地路径
    if (imageMsg.fileLocalPath.isNotEmpty) {
      return {
        'path': imageMsg.fileLocalPath,
        'width': imageMsg.originalImageWidth,
        'height': imageMsg.originalImageHeight,
        'source': '本地原图',
      };
    }
    if (imageMsg.largeImageLocalPath.isNotEmpty) {
      return {
        'path': imageMsg.largeImageLocalPath,
        'width': imageMsg.largeImageWidth,
        'height': imageMsg.largeImageHeight,
        'source': '本地大图',
      };
    }
    if (imageMsg.thumbnailLocalPath.isNotEmpty) {
      return {
        'path': imageMsg.thumbnailLocalPath,
        'width': imageMsg.thumbnailWidth,
        'height': imageMsg.thumbnailHeight,
        'source': '本地缩略图',
      };
    }
    // 网络图路径 + 宽高匹配
    if (imageMsg.thumbnailDownloadUrl.isNotEmpty) {
      return {
        'path': imageMsg.thumbnailDownloadUrl,
        'width': imageMsg.thumbnailWidth,
        'height': imageMsg.thumbnailHeight,
        'source': 'URL 缩略图',
      };
    }
    if (imageMsg.largeImageDownloadUrl.isNotEmpty) {
      return {
        'path': imageMsg.largeImageDownloadUrl,
        'width': imageMsg.largeImageWidth,
        'height': imageMsg.largeImageHeight,
        'source': 'URL 大图',
      };
    }
    if (imageMsg.fileDownloadUrl.isNotEmpty) {
      return {
        'path': imageMsg.fileDownloadUrl,
        'width': imageMsg.originalImageWidth,
        'height': imageMsg.originalImageHeight,
        'source': 'URL 原图',
      };
    }
    // 全部为空时兜底
    return {'path': '', 'width': 0, 'height': 0, 'source': ''};
  }

  ImageProvider<Object> _resolveImageProvider(String pathOrUrl) {
    if (pathOrUrl.startsWith('http')) {
      return NetworkImage(pathOrUrl);
    } else {
      return FileImage(File(pathOrUrl));
    }
  }

  Widget _buildDownloadProgressBar(MessageModel msg, double displayWidth) {
    final imageMsg = msg.zimMessage as ZIMImageMessage;

    int current = 0;
    int total = 0;

    if (msg.currentDownloadOriginalFileSize > 0) {
      current = msg.currentDownloadOriginalFileSize;
      total = imageMsg.fileSize;
    } else if (msg.currentDownloadLargeImageSize > 0) {
      current = msg.currentDownloadLargeImageSize;
      total = msg.totalDownloadLargeImageSize;
    } else if (msg.currentDownloadThumbnailSize > 0) {
      current = msg.currentDownloadThumbnailSize;
      total = msg.totalDownloadThumbnailSize;
    }

    // 若无需展示（已下载完毕或未开始）则不显示
    if (current == -1 || total <= 0) return const SizedBox.shrink();

    final progress = current / total;
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: SizedBox(
        width: displayWidth,
        height: 4,
        child: LinearProgressIndicator(
          value: clampedProgress,
          backgroundColor: Colors.grey[300],
          color: Colors.blueAccent,
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder(double width, double height) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(color: Colors.grey[300]), // 占位底色
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage([double width = 160, double height = 120]) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, size: 48, color: Colors.grey),
    );
  }

  Widget _buildSourceLabel(String source) {
    return Positioned(
      right: 4,
      bottom: 4,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          source,
          style: const TextStyle(fontSize: 10, color: Colors.white),
        ),
      ),
    );
  }
}

// 新增图片详情页
class ImageShowPage extends ConsumerStatefulWidget {
  final ZIMImageMessage imageMsg;
  final bool isDesktop;
  final void Function(ZIMMediaFileType)? onNeedDownloadImage;
  const ImageShowPage({
    Key? key,
    required this.imageMsg,
    this.isDesktop = false,
    this.onNeedDownloadImage,
  }) : super(key: key);

  @override
  ConsumerState<ImageShowPage> createState() => _ImageShowPageState();
}

class _ImageShowPageState extends ConsumerState<ImageShowPage> {
  late String _selectedType;
  late String _selectedPath;
  late int _selectedWidth;
  late int _selectedHeight;
  late String _sourceLabel;
  final Map<String, String> _typeMap = {
    '原图': 'original',
    '大图': 'large',
    '缩略图': 'thumb',
  };

  @override
  void initState() {
    super.initState();
    _selectedType = '原图';
    _updateSelectedPath();
  }

  void _updateSelectedPath() {
    final imageMsg = widget.imageMsg;
    String path = '';
    int width = 0, height = 0;
    String label = '';
    switch (_selectedType) {
      case '原图':
        if (imageMsg.fileLocalPath.isNotEmpty) {
          path = imageMsg.fileLocalPath;
          width = imageMsg.originalImageWidth;
          height = imageMsg.originalImageHeight;
          label = '本地原图';
        } else if (imageMsg.fileDownloadUrl.isNotEmpty) {
          path = imageMsg.fileDownloadUrl;
          width = imageMsg.originalImageWidth;
          height = imageMsg.originalImageHeight;
          label = 'URL 原图';
        }
        break;
      case '大图':
        if (imageMsg.largeImageLocalPath.isNotEmpty) {
          path = imageMsg.largeImageLocalPath;
          width = imageMsg.largeImageWidth;
          height = imageMsg.largeImageHeight;
          label = '本地大图';
        } else if (imageMsg.largeImageDownloadUrl.isNotEmpty) {
          path = imageMsg.largeImageDownloadUrl;
          width = imageMsg.largeImageWidth;
          height = imageMsg.largeImageHeight;
          label = 'URL 大图';
        }
        break;
      case '缩略图':
        if (imageMsg.thumbnailLocalPath.isNotEmpty) {
          path = imageMsg.thumbnailLocalPath;
          width = imageMsg.thumbnailWidth;
          height = imageMsg.thumbnailHeight;
          label = '本地缩略图';
        } else if (imageMsg.thumbnailDownloadUrl.isNotEmpty) {
          path = imageMsg.thumbnailDownloadUrl;
          width = imageMsg.thumbnailWidth;
          height = imageMsg.thumbnailHeight;
          label = 'URL 缩略图';
        }
        break;
    }
    setState(() {
      _selectedPath = path;
      _selectedWidth = width;
      _selectedHeight = height;
      _sourceLabel = label;
    });
  }

  @override
  Widget build(BuildContext context) {
    final path = _selectedPath;
    final width = _selectedWidth;
    final height = _selectedHeight;
    final source = _sourceLabel;
    final isUrl = _isUrlSource(path);
    final imageProvider = path.isEmpty
        ? null
        : (path.startsWith('http') ? NetworkImage(path) : FileImage(File(path)))
            as ImageProvider<Object>;
    final dropdownItems = ['原图', '大图', '缩略图'];

    final msg = ref.watch(
      messageVMProvider(
        MessageKey(
          widget.imageMsg.localMessageID,
          widget.imageMsg.senderUserID,
          widget.imageMsg.orderKey,
        ),
      ),
    );

    Widget imageWidget;
    if (path.isEmpty || imageProvider == null) {
      imageWidget = Center(
        child: Icon(Icons.broken_image, size: 80, color: Colors.grey[400]),
      );
    } else if (widget.isDesktop) {
      // PC端：可拖拽缩放
      imageWidget = LayoutBuilder(
        builder: (context, constraints) {
          double maxW = constraints.maxWidth;
          double maxH = constraints.maxHeight;
          double scale = 1.0;
          if (width > 0 && height > 0) {
            final wr = maxW / width;
            final hr = maxH / height;
            scale = wr < hr ? wr : hr;
            scale = scale > 1 ? 1 : scale;
          }
          return Center(
            child: SizedBox(
              width: width > 0 ? width * scale : maxW * 0.8,
              height: height > 0 ? height * scale : maxH * 0.8,
              child: Material(
                color: Colors.transparent,
                child: _DraggableResizable(
                  child: Image(image: imageProvider, fit: BoxFit.contain),
                ),
              ),
            ),
          );
        },
      );
    } else {
      // 移动端：双指缩放
      imageWidget = Container(
        color: Colors.black,
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 5.0,
          child: Center(
            child: Image(image: imageProvider, fit: BoxFit.contain),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: widget.isDesktop ? Colors.white : Colors.black,
      appBar: widget.isDesktop
          ? null
          : AppBar(
              backgroundColor: Colors.black,
              iconTheme: const IconThemeData(color: Colors.white),
              title: const Text(
                '图片预览',
                style: TextStyle(color: Colors.white),
              ),
              elevation: 0,
            ),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: imageWidget),
            // 顶部类型切换
            Positioned(
              left: 16,
              top: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.isDesktop ? Colors.white : Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedType,
                  dropdownColor:
                      widget.isDesktop ? Colors.white : Colors.black87,
                  style: TextStyle(
                    color: widget.isDesktop ? Colors.black : Colors.white,
                    fontSize: 14,
                  ),
                  underline: SizedBox(),
                  items: dropdownItems
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _selectedType = v;
                        _updateSelectedPath();
                      });
                    }
                  },
                ),
              ),
            ),
            // 右下角 source 和下载
            Positioned(
              right: 16,
              bottom: 16,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Text(
                          source,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                        if (isUrl && path.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              buildDownloadProgressSquare(msg), // 放在最左侧
                              IconButton(
                                onPressed: () =>
                                    _downloadImage(path, _selectedType),
                                tooltip: '下载图片',
                                icon: const Icon(Icons.download),
                              ),
                            ],
                          ),
                      ],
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

  Widget buildDownloadProgressSquare(MessageModel msg) {
    int current = 0;
    int total = 0;

    if (_selectedType == '原图') {
      current = msg.currentDownloadOriginalFileSize;
      // 原图大小直接取正在预览的这张图。
      // 不能从 provider 里的消息强转 ZIMImageMessage：图文混排消息里的图片
      // 也会复用这个详情页，那时挂在 provider 上的是 ZIMMultipleMessage。
      total = widget.imageMsg.fileSize;
    } else if (_selectedType == '大图') {
      current = msg.currentDownloadLargeImageSize;
      total = msg.totalDownloadLargeImageSize;
    } else if (_selectedType == '缩略图') {
      current = msg.currentDownloadThumbnailSize;
      total = msg.totalDownloadThumbnailSize;
    }

    if (current == -1 || total <= 0) return const SizedBox.shrink();

    final progress = current / total;
    final clampedProgress = progress.clamp(0.0, 1.0);
    final percentText = '${(clampedProgress * 100).toInt()}%';
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: clampedProgress,
            strokeWidth: 3,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          Text(
            percentText,
            style: const TextStyle(fontSize: 10, color: Colors.white),
          ),
        ],
      ),
    );
  }

  bool _isUrlSource(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  void _downloadImage(String url, String selectType) {
    ZIMMediaFileType fileType = ZIMMediaFileType.originalFile;
    if (selectType == '大图') {
      fileType = ZIMMediaFileType.largeImage;
    } else if (selectType == '缩略图') {
      fileType = ZIMMediaFileType.thumbnail;
    } else {
      fileType = ZIMMediaFileType.originalFile;
    }

    widget.onNeedDownloadImage?.call(fileType);
  }
}

// 简单可拖拽缩放容器，仅作演示
class _DraggableResizable extends StatefulWidget {
  final Widget child;
  const _DraggableResizable({required this.child});
  @override
  State<_DraggableResizable> createState() => _DraggableResizableState();
}

class _DraggableResizableState extends State<_DraggableResizable> {
  double _scale = 1.0;
  double _previousScale = 1.0;
  Offset _offset = Offset.zero;
  Offset _startOffset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (details) {
        _previousScale = _scale;
        _startOffset = details.focalPoint - _offset;
      },
      onScaleUpdate: (details) {
        setState(() {
          _scale = (_previousScale * details.scale).clamp(0.5, 5.0);
          _offset = details.focalPoint - _startOffset;
        });
      },
      onScaleEnd: (details) {},
      child: Transform.translate(
        offset: _offset,
        child: Transform.scale(scale: _scale, child: widget.child),
      ),
    );
  }
}
