import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/item/image_msg_item.dart';
import 'package:zego_zim_example/views/message/item/video_msg_item.dart';
import 'package:zego_zim_example/views/message/utils/chat_composer_controller.dart';
import 'package:zego_zim_example/views/message/utils/mention_text_controller.dart';

/// 图文混排输入框（复合编辑器）。
///
/// 纵向排布若干「文本块」和「媒体块」，外面套一个边框，看起来是一个输入框。
/// 之所以不用「单个 TextField + WidgetSpan」，原因见 ChatComposerController
/// 的类注释（RenderEditable 不把 WidgetSpan 高度算进行高）。
///
/// 交互：
///   - 媒体在光标处插入，前后文字各自成块，顺序即发送顺序；
///   - 在文本块开头按退格 → 删掉前面那块媒体，两侧文字自动并回一块；
///   - 媒体右上角有删除按钮；单击媒体本体走各自的预览（大图 / 播放）。
class ChatComposerField extends StatefulWidget {
  final ChatComposerController controller;

  /// 当前文本块的内容变化时回调。
  ///
  /// ⚠️ 给出的是「正在编辑的那个块」的文本，不是所有块拼接后的结果。
  /// 需要整体文本的地方（草稿、正在输入信令）自己去读 controller.plainText：
  /// 早先这里回调的是拼接文本，而输入栏拿它算完又写回单个块，
  /// 多块时会把别的块的内容灌进当前块。
  final ValueChanged<String>? onChanged;

  /// 需要整体高亮的 @xxx 文案（含 `@所有人`），由输入栏同步进来
  final List<String> mentionLabels;

  /// 键盘事件透传给输入栏处理（Enter 发送、Ctrl+V 贴图等）
  final FocusOnKeyEventCallback? onKeyEvent;

  final String hintText;

  /// 内容超过这个高度就在框内滚动
  final double maxHeight;

  const ChatComposerField({
    super.key,
    required this.controller,
    this.onChanged,
    this.mentionLabels = const [],
    this.onKeyEvent,
    this.hintText = '说点什么吧',
    this.maxHeight = 220,
  });

  @override
  State<ChatComposerField> createState() => _ChatComposerFieldState();
}

class _ChatComposerFieldState extends State<ChatComposerField> {
  /// 媒体块上下各留的外边距
  static const double _kMediaBlockMargin = 4;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onComposerChanged);
  }

  @override
  void didUpdateWidget(ChatComposerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onComposerChanged);
      widget.controller.addListener(_onComposerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onComposerChanged);
    super.dispose();
  }

  void _onComposerChanged() {
    if (!mounted) return;
    setState(() {});
    // 插入 / 删除媒体之后，把焦点交还给当前文本块，打字不中断
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.activeFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    // 纵向堆叠：媒体各占一整行，跟在它后面的文本块排在它正下方。
    // 试过把文本块贴到媒体右侧（更紧凑），但文字一多就得在图片右边那条
    // 窄列里续写，观感更别扭，所以回到「图片下方继续写」这种更直白的排布。
    final children = <Widget>[];
    for (var index = 0; index < controller.blockCount; index++) {
      children.add(_buildTextBlock(index));
      if (index < controller.medias.length) {
        children.add(_buildMediaBlock(index));
      }
    }

    return Container(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }

  Widget _buildTextBlock(int index) {
    final controller = widget.controller;
    // 只在「整体为空」时给第一块显示 hint，免得每块都挂一个占位文案
    final showHint = index == 0 && controller.isEmpty;

    final textController = controller.textControllerAt(index);
    // 只赋值不发通知：调用方本来就在重建，下一帧染色自然生效
    textController.mentionLabels = widget.mentionLabels;

    return Focus(
      canRequestFocus: false,
      onKeyEvent: (node, event) => _handleTextBlockKey(index, node, event),
      child: TextField(
        controller: textController,
        focusNode: controller.focusNodeAt(index),
        minLines: null,
        maxLines: null,
        style: const TextStyle(fontSize: 14),
        // 每个状态的边框都要显式清掉，且关掉填充色：
        // 全局 inputDecorationTheme 里给 enabledBorder / focusedBorder
        // 都配了 OutlineInputBorder，只写 border: none 是盖不住的，
        // 子输入框会各自描出一个方框，看着就不像一个整体输入框了
        decoration: InputDecoration(
          isDense: true,
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          hintText: showHint ? widget.hintText : null,
        ),
        onTap: () => controller.setActiveIndex(index),
        onChanged: (value) => widget.onChanged?.call(value),
      ),
    );
  }

  /// 文本块内的按键处理：
  ///   - 开头按退格 → 删掉前面那块媒体（和主流编辑器一致）
  ///   - 光标贴着 @xxx 右侧按左方向键 → 整体跳到它左侧，而不是一个字一个字挪
  KeyEventResult _handleTextBlockKey(
    int index,
    FocusNode node,
    KeyEvent event,
  ) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.arrowLeft &&
        _skipMention(index, toLeft: true)) {
      return KeyEventResult.handled;
    }

    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.arrowRight &&
        _skipMention(index, toLeft: false)) {
      return KeyEventResult.handled;
    }

    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        index > 0) {
      final textController = widget.controller.textControllerAt(index);
      final selection = textController.selection;
      if (selection.isCollapsed && selection.baseOffset == 0) {
        widget.controller.removeMediaAt(index - 1);
        return KeyEventResult.handled;
      }
    }
    // 其余按键（Enter 发送、Ctrl+V 贴图等）交回输入栏统一处理
    return widget.onKeyEvent?.call(node, event) ?? KeyEventResult.ignored;
  }

  /// 光标紧贴某个 @xxx 时，一次方向键直接跨过整段而不是逐字挪。
  /// [toLeft] 为 true 看光标左边那段，为 false 看右边那段。
  bool _skipMention(int index, {required bool toLeft}) {
    if (widget.mentionLabels.isEmpty) return false;

    final textController = widget.controller.textControllerAt(index);
    final selection = textController.selection;
    if (!selection.isCollapsed) return false;

    final offset = selection.baseOffset;
    final text = textController.text;

    final String? mention;
    if (toLeft) {
      if (offset <= 0) return false;
      mention = MentionTextEditingController.matchMentionEndingAt(
        text.substring(0, offset),
        widget.mentionLabels,
      );
    } else {
      if (offset >= text.length) return false;
      mention = MentionTextEditingController.matchMentionStartingAt(
        text.substring(offset),
        widget.mentionLabels,
      );
    }
    if (mention == null) return false;

    textController.selection = TextSelection.collapsed(
      offset: toLeft ? offset - mention.length : offset + mention.length,
    );
    return true;
  }

  Widget _buildMediaBlock(int index) {
    final media = widget.controller.mediaAt(index);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _kMediaBlockMargin),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: () => _previewMedia(media),
            child: _buildMediaPreview(media),
          ),
          Positioned(top: -6, right: -6, child: _buildRemoveButton(index)),
        ],
      ),
    );
  }

  Widget _buildRemoveButton(int index) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => widget.controller.removeMediaAt(index),
        child: const Padding(
          padding: EdgeInsets.all(2),
          child: Icon(Icons.close, size: 12, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildMediaPreview(ChatInputMedia media) {
    switch (media.type) {
      case ChatInputMediaType.image:
        return _buildImagePreview(media);
      case ChatInputMediaType.video:
        return _buildVideoPreview(media);
      case ChatInputMediaType.file:
        return _buildFilePreview(media);
    }
  }

  Widget _buildImagePreview(ChatInputMedia media) {
    final size = _thumbnailSizeOf(media);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.file(
        File(media.localPath),
        width: size.width,
        height: size.height,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) => _buildBrokenThumbnail(size),
      ),
    );
  }

  /// 视频块：深色底 + 播放标记 + 时长，和视频气泡一个意思，单击弹出播放
  Widget _buildVideoPreview(ChatInputMedia media) {
    final size = _thumbnailSizeOf(media);
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.play_circle_outline,
            size: 24,
            color: Colors.white70,
          ),
          if (media.duration > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '${media.duration}s',
                style: const TextStyle(fontSize: 10, color: Colors.white70),
              ),
            ),
        ],
      ),
    );
  }

  /// 文件块：和文件气泡一样是「图标 + 文件名 + 大小」
  Widget _buildFilePreview(ChatInputMedia media) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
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
                  media.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
                if (media.fileSize > 0)
                  Text(
                    _formatFileSize(media.fileSize),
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
    );
  }

  Widget _buildBrokenThumbnail(Size size) {
    return Container(
      width: size.width,
      height: size.height,
      color: const Color(0xFFE5E7EB),
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_outlined,
        size: 18,
        color: Color(0xFF9CA3AF),
      ),
    );
  }

  /// 单击媒体：图片走大图预览页，视频走播放页，两者都复用消息气泡那一套
  void _previewMedia(ChatInputMedia media) {
    switch (media.type) {
      case ChatInputMediaType.image:
        _openImagePreview(media);
        break;
      case ChatInputMediaType.video:
        _openVideoPreview(media);
        break;
      case ChatInputMediaType.file:
        // 文件没有预览形态，和文件气泡一样只展示信息
        break;
    }
  }

  void _openImagePreview(ChatInputMedia media) {
    // ImageShowPage 是按 ZIMImageMessage 写的，这里拼一个等价对象给它，纯展示用
    final imageMsg = ZIMImageMessage(
      media.localPath,
      originalImageWidth: media.width,
      originalImageHeight: media.height,
    )..fileName = media.fileName;

    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      showDialog(
        context: context,
        builder:
            (_) => Dialog(
              child: ImageShowPage(imageMsg: imageMsg, isDesktop: true),
            ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ImageShowPage(imageMsg: imageMsg)),
      );
    }
  }

  void _openVideoPreview(ChatInputMedia media) {
    final page = VideoPlayerPage(videoUrl: '', localPath: media.localPath);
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

  /// 缩略图按原始比例算，拿不到宽高时退回正方形
  Size _thumbnailSizeOf(ChatInputMedia media) {
    const height = 72.0;
    const maxWidth = 140.0;
    if (media.width <= 0 || media.height <= 0) {
      return const Size(height, height);
    }
    final width = (height * media.width / media.height).clamp(
      height / 2,
      maxWidth,
    );
    return Size(width, height);
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
}
