import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/utils/mention_text_controller.dart';

enum ChatInputMediaType { image, video, file }

/// 输入框里的一块媒体内容（图片 / 视频 / 文件）。
///
/// 这些字段最终要拼成 ZIMMultipleMessage 的一个 item，
/// 所以尺寸、时长这类发送必需的信息在插入时就要拿到，不能等到发送时再补。
class ChatInputMedia {
  final ChatInputMediaType type;

  /// 本地文件路径，发送时作为 fileLocalPath 交给 SDK
  final String localPath;
  final int fileSize;

  /// 图片宽高 / 视频首帧宽高
  final int width;
  final int height;

  /// 视频时长（秒）
  final int duration;

  const ChatInputMedia({
    required this.type,
    required this.localPath,
    this.fileSize = 0,
    this.width = 0,
    this.height = 0,
    this.duration = 0,
  });

  String get fileName => localPath.split(Platform.pathSeparator).last;

  /// 转成 ZIMMultipleMessage 的一个 item。
  ///
  /// lite info 的构造函数不收 media 基类的字段（fileLocalPath / fileName 等），
  /// 只能构造完再逐个赋值。
  ZIMMessageLiteInfo toLiteInfo() {
    switch (type) {
      case ChatInputMediaType.image:
        return ZIMImageMessageLiteInfo(
            originalImageWidth: width,
            originalImageHeight: height,
          )
          ..fileLocalPath = localPath
          ..fileName = fileName;
      case ChatInputMediaType.video:
        return ZIMVideoMessageLiteInfo(
            videoDuration: duration,
            videoFirstFrameWidth: width,
            videoFirstFrameHeight: height,
          )
          ..fileLocalPath = localPath
          ..fileName = fileName;
      case ChatInputMediaType.file:
        return ZIMFileMessageLiteInfo()
          ..fileLocalPath = localPath
          ..fileName = fileName
          ..fileSize = fileSize;
    }
  }

  /// 单独发送时对应的消息类型
  ZIMMessageType get zimMessageType {
    switch (type) {
      case ChatInputMediaType.image:
        return ZIMMessageType.image;
      case ChatInputMediaType.video:
        return ZIMMessageType.video;
      case ChatInputMediaType.file:
        return ZIMMessageType.file;
    }
  }
}

/// 点发送时从输入框拆出来的一段内容。
///
/// 「文字A [图] 文字B [文件]」会拆成 文字A / 图 / 文字B / 文件 四段，
/// 正好对应 ZIMMultipleMessage 里的四个 item。
sealed class ChatInputSegment {
  const ChatInputSegment();
}

class ChatInputTextSegment extends ChatInputSegment {
  final String text;
  const ChatInputTextSegment(this.text);
}

class ChatInputMediaSegment extends ChatInputSegment {
  final ChatInputMedia media;
  const ChatInputMediaSegment(this.media);
}

/// 图文混排输入框的控制器（复合编辑器）。
///
/// 为什么不是「一个 TextField + WidgetSpan」：Flutter 的 RenderEditable
/// 不会把 WidgetSpan 的高度算进行高（同样的 span 放进 Text.rich 会撑开，
/// 放进 TextField 不会，实测到 3.29 仍如此），图片只能靠 StrutStyle 硬撑行高，
/// 代价是所有文字行跟着一起变高，而且塞不下视频、文件这种更高的块。
/// 所以这里改成复合编辑器：若干个文本块和媒体块按顺序纵向排布，
/// 外面套一个边框，看起来仍然是一个输入框。
///
/// 结构上始终保持「文本块和媒体块交替、两端都是文本块」：
///   text[0] media[0] text[1] media[1] ... text[n]
/// 即 media[i] 夹在 text[i] 和 text[i+1] 之间，恒有
/// `_textControllers.length == _medias.length + 1`。
/// 这个不变式让插入 / 删除都只是「拆一个文本块」或「并两个文本块」，
/// 也保证任何时候都有文本块可以接收焦点。
class ChatComposerController extends ChangeNotifier {
  final List<MentionTextEditingController> _textControllers = [];
  final List<FocusNode> _focusNodes = [];
  final List<ChatInputMedia> _medias = [];

  /// 最近获得过焦点的文本块下标，插入媒体时以它为准
  int _activeIndex = 0;

  ChatComposerController({String? text}) {
    _appendTextBlock(text: text);
  }

  int get blockCount => _textControllers.length;

  List<ChatInputMedia> get medias => List.unmodifiable(_medias);

  bool get hasMedia => _medias.isNotEmpty;

  MentionTextEditingController textControllerAt(int index) =>
      _textControllers[index];

  /// 当前有焦点的文本块下标，输入栏据此判断「是不是换块了」
  int get activeIndex => _activeIndex.clamp(0, _textControllers.length - 1);

  FocusNode focusNodeAt(int index) => _focusNodes[index];

  ChatInputMedia mediaAt(int index) => _medias[index];

  /// 当前有焦点的文本块，输入栏里插表情、插 @ 都作用在它上面
  MentionTextEditingController get activeTextController =>
      _textControllers[_activeIndex.clamp(0, _textControllers.length - 1)];

  FocusNode get activeFocusNode =>
      _focusNodes[_activeIndex.clamp(0, _focusNodes.length - 1)];

  /// 各文本块拼起来的纯文本，用于草稿和「正在输入」信令
  String get plainText => _textControllers
      .map((controller) => controller.text)
      .where((text) => text.trim().isNotEmpty)
      .join('\n');

  bool get isEmpty => _medias.isEmpty && plainText.trim().isEmpty;

  void setActiveIndex(int index) {
    if (index < 0 || index >= _textControllers.length) return;
    _activeIndex = index;
  }

  /// 在当前光标处插入一块媒体：把所在文本块从光标处劈成两半，媒体夹在中间
  void insertMedia(ChatInputMedia media) {
    final index = _activeIndex.clamp(0, _textControllers.length - 1);
    final controller = _textControllers[index];
    final selection = controller.selection;
    // 输入框还没获得过焦点时 selection 是无效的，这种情况把媒体接在末尾
    final splitStart =
        selection.isValid ? selection.start : controller.text.length;
    final splitEnd = selection.isValid ? selection.end : controller.text.length;

    final head = controller.text.substring(0, splitStart);
    final tail = controller.text.substring(splitEnd);

    controller.text = head;
    _medias.insert(index, media);
    _insertTextBlock(index + 1, text: tail);

    // 焦点落到媒体后面那个文本块，可以接着往下打字
    _activeIndex = index + 1;
    notifyListeners();
  }

  /// 删掉第 index 块媒体，并把它两边的文本块并回一个
  void removeMediaAt(int index) {
    if (index < 0 || index >= _medias.length) return;

    final headController = _textControllers[index];
    final tailController = _textControllers[index + 1];
    final mergedText = '${headController.text}${tailController.text}';
    final caretOffset = headController.text.length;

    _medias.removeAt(index);
    _removeTextBlock(index + 1);

    headController.value = TextEditingValue(
      text: mergedText,
      selection: TextSelection.collapsed(offset: caretOffset),
    );
    _activeIndex = index;
    notifyListeners();
  }

  /// 整体替换文本内容（草稿回填、撤回后重新编辑都走这里），媒体一并清掉
  void setText(String text) {
    _clearBlocks();
    _appendTextBlock(text: text);
    _activeIndex = 0;
    notifyListeners();
  }

  void clearAll() {
    _clearBlocks();
    _appendTextBlock();
    _activeIndex = 0;
    notifyListeners();
  }

  /// 拆成待发送的段落列表，只有空白的文本块会被丢掉，
  /// 免得媒体前后的换行凭空多出空文本 item
  List<ChatInputSegment> buildSegments() {
    final segments = <ChatInputSegment>[];
    for (var index = 0; index < _textControllers.length; index++) {
      final text = _textControllers[index].text.trim();
      if (text.isNotEmpty) segments.add(ChatInputTextSegment(text));
      if (index < _medias.length) {
        segments.add(ChatInputMediaSegment(_medias[index]));
      }
    }
    return segments;
  }

  void _appendTextBlock({String? text}) {
    _insertTextBlock(_textControllers.length, text: text);
  }

  void _insertTextBlock(int index, {String? text}) {
    final controller = MentionTextEditingController(text: text ?? '');
    final focusNode = FocusNode();
    // 焦点变化时记住当前块，插表情 / 插 @ / 插媒体都要落到它上面
    focusNode.addListener(() {
      if (!focusNode.hasFocus) return;
      final currentIndex = _focusNodes.indexOf(focusNode);
      if (currentIndex != -1) _activeIndex = currentIndex;
    });
    _textControllers.insert(index, controller);
    _focusNodes.insert(index, focusNode);
  }

  void _removeTextBlock(int index) {
    _textControllers.removeAt(index).dispose();
    _focusNodes.removeAt(index).dispose();
  }

  void _clearBlocks() {
    for (final controller in _textControllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    _textControllers.clear();
    _focusNodes.clear();
    _medias.clear();
  }

  @override
  void dispose() {
    _clearBlocks();
    super.dispose();
  }
}
