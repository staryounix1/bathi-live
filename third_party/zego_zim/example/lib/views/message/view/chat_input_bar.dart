import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emoji;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:video_player/video_player.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/providers/message/message_reply_provider.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/view_models/message/message_list_view_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/views/message/utils/custom_msg_factory.dart';
import 'package:zego_zim_example/views/message/utils/chat_composer_controller.dart';
import 'package:zego_zim_example/views/message/utils/screenshot_helper.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/simple_toast.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';
import 'package:zego_zim_example/views/widget/file_picker_utils.dart';
import 'package:zego_zim_example/views/message/page/combine_forward_select_target_page.dart';
import 'package:zego_zim_example/views/message/view/delete_messages_dialog.dart';
import 'package:zego_zim_example/views/message/view/reply_source_preview_bar.dart';
import 'package:zego_zim_example/views/message/view/chat_composer_field.dart';

class ChatInputBar extends ConsumerStatefulWidget {
  final ConversationKey conversationKey;
  final String? communityID;
  final String? peerUserID;
  final void Function(String text)? onSendText;
  final VoidCallback? onTapAtUsers;

  /// 用于把源消息的 senderUserID 换成展示名，取不到时回落为 userID
  final Map<String, UserInfoModel>? userInfos;

  /// 图文混排输入框的控制器。
  /// 只有会话主输入框会传；消息气泡内的编辑态不传，退化成普通文本输入框。
  final ChatComposerController? composerController;
  final bool isEditMode;
  final MessageModel? msg;
  final void Function(MessageModel, String text)? onEditTextMsg;
  final ValueChanged<MessageModel>? onCancelEdit;
  final ValueChanged<String>? onTypingText;
  final TextEditingController? controller;
  // 🔸若是自定义消息编辑模式，准备两个输入控制器
  final TextEditingController? subTypeController;
  final TextEditingController? searchedContentController;

  const ChatInputBar({
    required this.conversationKey,
    this.communityID,
    this.peerUserID,
    this.onSendText,
    this.onTapAtUsers,
    this.userInfos,
    this.composerController,
    this.isEditMode = false,
    this.onEditTextMsg,
    this.onCancelEdit,
    this.onTypingText,
    this.controller,
    this.subTypeController,
    this.searchedContentController,
    this.msg,
    super.key,
  });

  @override
  ConsumerState<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends ConsumerState<ChatInputBar> {
  /// 编辑态（气泡内）用的普通输入控制器
  late TextEditingController _plainController;
  TextEditingController? _subTypeController;
  TextEditingController? _searchedContentController;

  final FocusNode _focusNode = FocusNode();
  final FocusNode _textFieldFocusNode = FocusNode();

  late MessageListViewModel vm;

  bool _sendTypingSignalEnabled = false;
  bool _sendMessageReceiptEnabled = false;
  Timer? _typingTimer;
  bool _isTyping = false;
  DateTime _lastTypingSentTime = DateTime.fromMillisecondsSinceEpoch(0);

  /// 上一次文本变更时那个块的内容。
  /// 换块编辑时必须跟着换，否则拿 A 块的旧内容去和 B 块的新内容比长短，
  /// 会被误判成「删除」而触发 @ 移除逻辑。
  String _previousText = '';
  int? _previousTextBlockIndex;
  bool _isAtAll = false;

  bool _isInitializing = false;

  /// 图文混排只在会话主输入框上启用；消息气泡内的编辑态不传 composer，
  /// 相关入口（截图、贴图、插入媒体）会自动隐藏
  ChatComposerController? get _composer =>
      widget.isEditMode ? null : widget.composerController;

  /// 当前正在编辑的那个文本输入控制器。
  ///
  /// 复合编辑器下是「有焦点的那个文本块」，所以插表情、插 @ 这些
  /// 原本作用在 _controller 上的逻辑不用改，自然就落到光标所在的块上。
  TextEditingController get _controller =>
      _composer?.activeTextController ?? _plainController;

  /// 输入框是否为空：复合编辑器要把媒体也算进去
  bool get _isInputEmpty {
    final composer = _composer;
    if (composer != null) return composer.isEmpty;
    return _plainController.text.trim().isEmpty;
  }

  /// 输入框内容的最大高度，超出后在框内滚动
  static const double _kInputMaxHeight = 220;

  static const Duration typingDebounceDuration = Duration(seconds: 3);
  static const Duration typingExpireDuration = Duration(seconds: 5);

  void _toggleEmojiPicker() {
    /// 处理多个编辑框的表情框弹出的唯一性
    final curMsgLocalMsgIDStr =
        widget.msg?.zimMessage.localMessageID.toString() ?? '';
    final oldState = ref.read(chatInputVisibleProvider);
    if (oldState.item1 == curMsgLocalMsgIDStr) {
      ref.read(chatInputVisibleProvider.notifier).state = Tuple2(
        oldState.item1,
        !oldState.item2,
      );
    } else {
      ref.read(chatInputVisibleProvider.notifier).state = Tuple2(
        curMsgLocalMsgIDStr,
        true,
      );
    }
  }

  void _onEmojiSelected(emoji.Category? category, emoji.Emoji emoji) {
    final selection = _controller.selection;

    if (!selection.isValid || !selection.isCollapsed) {
      // 光标无效或者无插入点（选中了一段文本）时，不执行替换
      return;
    }

    final oldText = _controller.text;
    final newText = oldText.replaceRange(
      selection.start,
      selection.end,
      emoji.emoji,
    );

    final newCursorPosition = selection.start + emoji.emoji.length;

    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursorPosition),
    );
  }

  void _sendMessage({Map<String, UserInfoModel>? atUserInfos}) {
    // 输入框里可能是「纯文字」「纯图片」「图文混排」三种形态，
    // 先统一拆成段落再决定用哪种消息类型发
    final segments = _buildSendSegments();
    if (segments.isEmpty) return;

    final text = segments
        .whereType<ChatInputTextSegment>()
        .map((segment) => segment.text)
        .join('\n');
    final extendedData =
        atUserInfos != null
            ? jsonEncode({
              "at_user_list":
                  atUserInfos.entries
                      .map(
                        (user) => {
                          "user_id": user.key,
                          "display_name":
                              user.value.userName.isNotEmpty
                                  ? user.value.userName
                                  : user.value.userID,
                        },
                      )
                      .toList(),
            })
            : null;

    final atUserIDs =
        atUserInfos?.entries.map((user) => user.key).toList() ?? [];

    // 输入栏上挂着源消息时，这条消息要以「回复」的方式发出去
    final replyToMessage = _takeReplyToMessage();

    _sendSegments(
      segments,
      text: text,
      atUserIDs: atUserIDs,
      extendedData: extendedData,
      replyToMessage: replyToMessage,
    ).catchError((error) => APIErrorDialog.handleAPICallFailed(error));

    widget.onSendText?.call(text);
    _clearInput();
    _previousText = '';

    if (_isTyping && _sendTypingSignalEnabled) {
      _isTyping = false;
      _sendTypingCommandMessage(TypingAction.ended);
    }
    _typingTimer?.cancel();
  }

  /// 把输入框内容拆成待发送的段落
  List<ChatInputSegment> _buildSendSegments() {
    final composer = _composer;
    if (composer != null) return composer.buildSegments();

    final text = _plainController.text.trim();
    return text.isEmpty ? const [] : [ChatInputTextSegment(text)];
  }

  /// 按段落形态选择消息类型：
  ///   - 只有一段文字 → ZIMTextMessage
  ///   - 只有一张图片 → ZIMImageMessage
  ///   - 其余（图文混排、多图）→ ZIMMultipleMessage，一段一个 item
  Future<void> _sendSegments(
    List<ChatInputSegment> segments, {
    required String text,
    required List<String> atUserIDs,
    required String? extendedData,
    required ZIMMessage? replyToMessage,
  }) {
    if (segments.length == 1) {
      final segment = segments.first;
      if (segment is ChatInputTextSegment) {
        return vm.sendTextMessage(
          segment.text,
          communityID: widget.communityID,
          peerUserID: widget.peerUserID,
          atUserIDs: atUserIDs,
          isAtAll: _isAtAll,
          extendedData: extendedData,
          hasReceipt: _sendMessageReceiptEnabled,
          replyToMessage: replyToMessage,
        );
      }
      if (segment is ChatInputMediaSegment) {
        // 只有一块媒体、没有文字时退化成它自己的原生消息类型，
        // 接收端可以直接复用现成的图片 / 视频 / 文件气泡
        final media = segment.media;
        return vm.sendMediaMessage(
          media.localPath,
          media.zimMessageType,
          communityID: widget.communityID,
          peerUserID: widget.peerUserID,
          imageWidth: media.width,
          imageHeight: media.height,
          videoWidth: media.width,
          videoHeight: media.height,
          fileName: media.fileName,
          hasReceipt: _sendMessageReceiptEnabled,
          replyToMessage: replyToMessage,
        );
      }
    }

    return vm.sendMultipleMessage(
      _buildMultipleMessageInfoList(segments),
      communityID: widget.communityID,
      peerUserID: widget.peerUserID,
      atUserIDs: atUserIDs,
      isAtAll: _isAtAll,
      extendedData: extendedData,
      hasReceipt: _sendMessageReceiptEnabled,
      replyToMessage: replyToMessage,
    );
  }

  List<ZIMMessageLiteInfo> _buildMultipleMessageInfoList(
    List<ChatInputSegment> segments,
  ) {
    return segments.map<ZIMMessageLiteInfo>((segment) {
      switch (segment) {
        case ChatInputTextSegment():
          return ZIMTextMessageLiteInfo(message: segment.text);
        case ChatInputMediaSegment():
          // 媒体 item 只要本地路径，SDK 会自己上传并回填 URL；
          // 宽高、时长先给上，接收端不用等下载完就能按比例占位
          return segment.media.toLiteInfo();
      }
    }).toList();
  }

  void _clearInput() {
    final composer = _composer;
    if (composer != null) {
      composer.clearAll();
    } else {
      _plainController.clear();
    }
  }

  /// 截图：拉起系统框选，用户框完直接进剪贴板，同时贴进输入框
  Future<void> _onScreenshotPressed() async {
    final composer = _composer;
    if (composer == null) return;

    try {
      final hasAccess = await ScreenshotHelper.ensureScreenCaptureAccess();
      if (!hasAccess) {
        if (mounted) {
          showSimpleToast(context, '请先在系统设置里授予「屏幕录制」权限，然后重试');
        }
        return;
      }

      final result = await ScreenshotHelper.captureRegion();
      // 用户按 Esc 取消了框选，什么都不做
      if (result == null) return;
      if (!mounted) return;

      composer.insertMedia(
        ChatInputMedia(
          type: ChatInputMediaType.image,
          localPath: result.filePath,
          width: result.width,
          height: result.height,
        ),
      );
    } catch (error) {
      debugPrint('[Screenshot] capture failed: $error');
      if (mounted) showSimpleToast(context, '截图失败：$error');
    }
  }

  /// Ctrl/Cmd + V：把剪贴板里的图片贴进输入框
  Future<void> _tryPasteImageFromClipboard() async {
    final composer = _composer;
    if (composer == null) return;

    try {
      final result = await ScreenshotHelper.readImageFromClipboard();
      // 剪贴板里没有图片（比如只复制了文字），交还给 TextField 走正常的文本粘贴
      if (result == null) return;
      if (!mounted) return;

      composer.insertMedia(
        ChatInputMedia(
          type: ChatInputMediaType.image,
          localPath: result.filePath,
          width: result.width,
          height: result.height,
        ),
      );
    } catch (error) {
      debugPrint('[Screenshot] read clipboard image failed: $error');
    }
  }

  void _sendTypingCommandMessage(TypingAction action) {
    final selfUser =
        ref.read(ZIMSDKServiceProvider).getUserService().getSelfUserInfo();
    final userID = selfUser?.userID ?? '';
    if (userID.isEmpty) return;
    final displayName =
        selfUser!.userName.trim().isNotEmpty ? selfUser.userName : userID;
    final Map<String, dynamic> typingData = {
      "cmd": "typing",
      "action": action.index,
      "sender_id": userID,
      "display_name": displayName,
      "expire_sec": typingExpireDuration.inSeconds,
    };

    final jsonPayload = jsonEncode(typingData);
    final bytes = Uint8List.fromList(utf8.encode(jsonPayload));
    print(
      '[TypingSignal][SEND][route] '
      'conversationID=${widget.conversationKey.item1}, '
      'conversationType=${widget.conversationKey.item2}, '
      'peerUserID=${widget.peerUserID}, communityID=${widget.communityID}, '
      'bytes=${bytes.length}',
    );
    print('[TypingSignal][SEND][raw] $jsonPayload');
    _printTypingProtocolFields('SEND', typingData);
    vm
        .sendCommandMessage(
          bytes,
          communityID: widget.communityID,
          peerUserID: widget.peerUserID,
        )
        .then(
          (_) => print(
            '[TypingSignal][SEND][success] '
            'action=${action.name}, conversationID=${widget.conversationKey.item1}',
          ),
        )
        .catchError((error) {
          print(
            '[TypingSignal][SEND][failed] '
            'action=${action.name}, error=$error',
          );
          APIErrorDialog.handleAPICallFailed(error);
        });
  }

  void _printTypingProtocolFields(String direction, Map<String, dynamic> data) {
    const fields = ['cmd', 'action', 'sender_id', 'display_name', 'expire_sec'];
    for (final field in fields) {
      final exists = data.containsKey(field);
      final value = exists ? data[field] : '<missing>';
      final valueType = exists ? value.runtimeType : 'missing';
      print(
        '[TypingSignal][$direction][field] '
        '$field=$value (type=$valueType)',
      );
    }
  }

  void _toggleTypingSignal() {
    setState(() {
      _sendTypingSignalEnabled = !_sendTypingSignalEnabled;
    });
    if (!_sendTypingSignalEnabled) {
      _typingTimer?.cancel();
      if (_isTyping) {
        _isTyping = false;
        _sendTypingCommandMessage(TypingAction.ended);
      }
    }
  }

  void _sendCombineMessage(
    List<ZIMMessage> messageList,
    String title,
    String summary,
    ConversationModel toConversation,
  ) {
    var realSummary = summary;
    if (realSummary.isEmpty) {
      realSummary = generateCombineSummary(messageList);
    }
    var readTitle = title;
    if (readTitle.isEmpty) {
      readTitle = '来自<${toConversation.conversationName}>会话的合并消息';
    }
    final targetVM = ref.read(
      messageListViewModelProvider(
        ConversationKey(
          toConversation.conversationID,
          toConversation.conversationType,
        ),
      ).notifier,
    );
    targetVM
        .sendCombineMessage(
          messageList,
          readTitle,
          realSummary,
          communityID: widget.communityID,
          peerUserID:
              toConversation.conversationType == ZIMConversationType.peer
                  ? toConversation.messageTargetPeerUserID
                  : null,
          hasReceipt: _sendMessageReceiptEnabled,
        )
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  void _editMessage({Map<String, UserInfoModel>? atUserInfos}) {
    final text = _controller.text.trim();
    final atUserIDs = atUserInfos?.entries.map((user) => user.key).toList();

    String? editedExtendedData;
    List<String>? editedAtUserIDs;
    bool? editedAtAll =
        widget.msg!.zimMessage.isMentionAll != _isAtAll ? _isAtAll : null;
    if ((atUserIDs != null &&
            !areListsEqualIgnoreOrder(
              atUserIDs,
              widget.msg!.zimMessage.mentionedUserIDs,
            )) ||
        (atUserIDs == null &&
            widget.msg!.zimMessage.mentionedUserIDs.isNotEmpty)) {
      editedAtUserIDs = atUserIDs ?? [];
      editedExtendedData =
          atUserInfos != null
              ? jsonEncode({
                "at_user_list":
                    atUserInfos.entries
                        .map(
                          (user) => {
                            "user_id": user.key,
                            "display_name":
                                user.value.userName.isNotEmpty
                                    ? user.value.userName
                                    : user.value.userID,
                          },
                        )
                        .toList(),
              })
              : '';
    }

    print('[DEMO] edited extendedData: ${editedExtendedData}');

    if (widget.msg != null) {
      if (widget.msg!.type == MessageType.text) {
        vm
            .editTextMessage(
              widget.msg!,
              text,
              atUserIDs: editedAtUserIDs,
              isAtAll: editedAtAll,
              extendedData: editedExtendedData,
            )
            .then((ret) {
              widget.onEditTextMsg?.call(widget.msg!, text);
            })
            .catchError((error) {
              APIErrorDialog.handleAPICallFailed(error);
            })
            .whenComplete(() {
              _controller.clear();
              _cancelInputBar();
            });
      } else if (widget.msg!.type == MessageType.custom) {
        final searchedContent = _searchedContentController!.text.trim();
        final subType = _subTypeController!.text.trim();

        String minifyJsonText = text;
        try {
          final decoded = jsonDecode(text);
          minifyJsonText = jsonEncode(decoded);
        } catch (_) {}
        vm
            .editCustomMessage(
              widget.msg!,
              message: minifyJsonText,
              subType: int.tryParse(subType),
              searchedContent: searchedContent,
            )
            .then((ret) {
              widget.onEditTextMsg?.call(widget.msg!, text);
            })
            .catchError((error) {
              APIErrorDialog.handleAPICallFailed(error);
            })
            .whenComplete(() {
              _controller.clear();
              _subTypeController?.clear();
              _searchedContentController?.clear();
              _cancelInputBar();
            });
      }
    }
  }

  void _onNeedSendCustomMsgPressed() {
    final selfUser =
        ref.read(ZIMSDKServiceProvider).getUserService().getSelfUserInfo();
    final randomCustomMsg = CustomMsgFactory.random(
      senderName: selfUser?.userName ?? '',
    );
    vm
        .sendCustomMessage(
          message: randomCustomMsg.message,
          subType: randomCustomMsg.subType,
          searchedContent: randomCustomMsg.searchedContent,
          communityID: widget.communityID,
          peerUserID: widget.peerUserID,
          hasReceipt: _sendMessageReceiptEnabled,
          replyToMessage: _takeReplyToMessage(),
        )
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  void _onImagePressed() async {
    final files = await FilePickerUtils.pickImages();
    if (files == null || files.isEmpty) return;

    final file = files.first;
    final bytes = await File(file).readAsBytes();
    final decodedImage = await decodeImageFromList(bytes);
    print('选中图片宽高：${decodedImage.width}x${decodedImage.height}');

    // 不再直接发送，而是插到光标处，可以和文字、其它媒体一起组成混排消息
    _insertMediaOrSend(
      ChatInputMedia(
        type: ChatInputMediaType.image,
        localPath: file,
        fileSize: bytes.length,
        width: decodedImage.width,
        height: decodedImage.height,
      ),
    );
  }

  void _onVideoPressed() async {
    final files = await FilePickerUtils.pickVideos();
    if (files == null || files.isEmpty) return;

    final file = files.first;
    final controller = VideoPlayerController.file(File(file));
    await controller.initialize();

    final width = controller.value.size.width.toInt();
    final height = controller.value.size.height.toInt();
    final duration = controller.value.duration.inSeconds;
    print('选中视频宽高：${width}x$height，时长：${duration}s');
    controller.dispose();

    _insertMediaOrSend(
      ChatInputMedia(
        type: ChatInputMediaType.video,
        localPath: file,
        width: width,
        height: height,
        duration: duration,
      ),
    );
  }

  void _onFilePressed() async {
    final files = await FilePickerUtils.pickFiles();
    if (files == null || files.isEmpty) return;

    final file = files.first;
    final fileSize = await File(file).length();

    _insertMediaOrSend(
      ChatInputMedia(
        type: ChatInputMediaType.file,
        localPath: file,
        fileSize: fileSize,
      ),
    );
  }

  /// 有复合编辑器就插到光标处，等用户点发送时再决定发什么类型；
  /// 没有（气泡内编辑态）则维持原来的行为，选完直接发出去
  void _insertMediaOrSend(ChatInputMedia media) {
    final composer = _composer;
    if (composer != null) {
      composer.insertMedia(media);
      return;
    }

    vm
        .sendMediaMessage(
          media.localPath,
          media.zimMessageType,
          communityID: widget.communityID,
          peerUserID: widget.peerUserID,
          imageWidth: media.width,
          imageHeight: media.height,
          videoWidth: media.width,
          videoHeight: media.height,
          fileName: media.fileName,
          hasReceipt: _sendMessageReceiptEnabled,
        )
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  void _onAtSomebodyPressed() async {
    widget.onTapAtUsers?.call();
  }

  /// 找出 newValue 与 oldValue 不同的第一个下标
  int _findDiffIndex(String oldValue, String newValue) {
    final minLen =
        oldValue.length < newValue.length ? oldValue.length : newValue.length;
    for (int i = 0; i < minLen; i++) {
      if (oldValue[i] != newValue[i]) return i;
    }
    return minLen;
  }

  bool areListsEqualIgnoreOrder(List<String> a, List<String> b) {
    return Set<String>.from(a).difference(Set<String>.from(b)).isEmpty &&
        Set<String>.from(b).difference(Set<String>.from(a)).isEmpty;
  }

  // 用于判断哪些情况下输入框不要自动增加或删除文本内容（如 @xxx）
  bool _isTextEditable() {
    return (widget.msg == null) ||
        (widget.msg != null && widget.msg!.type == MessageType.text);
  }

  /// [newValue] 是「正在编辑的那个文本块」的内容，不是所有块拼起来的结果。
  /// 需要整体内容的地方（草稿、正在输入信令、@所有人 判定）走 plainText。
  void _onTextInputing(String newValue) {
    final wholeText = _composer?.plainText ?? newValue;
    // 草稿和「正在输入」信令只关心文字，图片占位符要摘掉
    widget.onTypingText?.call(wholeText);

    final activeIndex = _composer?.activeIndex;
    if (activeIndex != _previousTextBlockIndex) {
      // 刚换了文本块，没有同一个块的上一次内容可比，这次不做删除判定
      _previousTextBlockIndex = activeIndex;
      _previousText = newValue;
      return;
    }

    if (_isInitializing) {
      _previousText = newValue;
      return;
    }

    final atUserInfos = ref.read(
      chatInputAtSomebodyProvider(widget.msg?.getKey()),
    );
    final oldValue = _previousText;

    // 🧠 1️⃣ 检测是否删除字符（长度变短）
    if (newValue.length < oldValue.length && _isTextEditable()) {
      final diffIndex = _findDiffIndex(oldValue, newValue);
      final deletePos = diffIndex;

      // 遍历 Map<String, UserInfoModel>
      for (final entry in atUserInfos.entries.toList()) {
        final userID = entry.key;
        final userInfo = entry.value;

        // 展示名优先 userName，空则用 userID
        final displayName =
            (userInfo.userName.isNotEmpty) ? userInfo.userName : userID;

        // 生成 @xxx 的匹配正则（\b 保证匹配完整用户）
        //final atPattern =
        //RegExp(r'@' + RegExp.escape(displayName) + r'\b\s*');
        final atPattern = RegExp(
          '@' + RegExp.escape(displayName) + r'(?=\s+|$|@)',
          multiLine: false,
        );

        final match = atPattern.firstMatch(oldValue);
        if (match != null) {
          final startIndex = match.start;
          int endIndex = match.end;

          // 🔹 向后吃掉紧跟着的空格（但不要吃到下一个 @ 或其它文字）
          while (endIndex < oldValue.length && oldValue[endIndex] == ' ') {
            endIndex++;
          }

          if (deletePos >= startIndex && deletePos < endIndex) {
            final updatedText = oldValue.replaceRange(startIndex, endIndex, '');

            _controller.text = updatedText;
            _controller.selection = TextSelection.collapsed(
              offset: startIndex.clamp(0, updatedText.length),
            );

            final notifier = ref.read(
              chatInputAtSomebodyProvider(widget.msg?.getKey()).notifier,
            );
            notifier.state = {...atUserInfos}..remove(userID);

            _previousText = updatedText;
            return;
          }
        }
      }

      // 🧩 检测是否删除了 "@所有人"
      if (_isAtAll && !wholeText.contains('@所有人')) {
        setState(() {
          _isAtAll = false;
        });
        _previousText = newValue;
        return;
      }
    }

    // 🧠 2️⃣ 正常输入逻辑
    setState(() {});
    _previousText = newValue;

    // 不在编辑文本 或 未开启 typing 信令 → 不发送信令
    if (!_sendTypingSignalEnabled || widget.msg != null) return;

    // 🧠 3️⃣ Typing 信令逻辑保持不变
    final now = DateTime.now();

    if (newValue.isNotEmpty) {
      if (!_isTyping ||
          now.difference(_lastTypingSentTime) > typingDebounceDuration) {
        _isTyping = true;
        _lastTypingSentTime = now;
        _sendTypingCommandMessage(TypingAction.started);
      }

      _typingTimer?.cancel();
      _typingTimer = Timer(typingExpireDuration, () {
        _isTyping = false;
        _sendTypingCommandMessage(TypingAction.ended);
      });
    } else {
      if (_isTyping) {
        _isTyping = false;
        _sendTypingCommandMessage(TypingAction.ended);
      }
      _typingTimer?.cancel();
    }
  }

  //bool get _isEmojiVisible => _showEmojiPicker;
  void _onSendPressed() {
    final atUserInfos = ref.read(
      chatInputAtSomebodyProvider(widget.msg?.getKey()),
    );
    _sendMessage(atUserInfos: atUserInfos);
    setState(() {
      ref
          .read(chatInputAtSomebodyProvider(widget.msg?.getKey()).notifier)
          .state = {};
      _isAtAll = false;
    }); // 触发重建以刷新按钮状态
  }

  void _onSaveEditPressed() {
    final atUserInfos = ref.read(
      chatInputAtSomebodyProvider(widget.msg!.getKey()),
    );
    _editMessage(atUserInfos: atUserInfos);
    setState(() {
      ref
          .read(chatInputAtSomebodyProvider(widget.msg!.getKey()).notifier)
          .state = {};
      _isAtAll = false;
    }); // 触发重建以刷新按钮状态
  }

  void _cancelInputBar() {
    vm.enableEditMode(widget.msg!, false);
  }

  void _atAllPressed() {
    {
      setState(() {
        _isAtAll = !_isAtAll;
      });

      // ✅ 插入 @所有人 文本
      if (_isTextEditable()) {
        if (_isAtAll) {
          final text = _controller.text;
          if (!text.contains('@所有人')) {
            const insertText = '@所有人 ';
            final selection = _controller.selection;
            if (selection.isValid) {
              final newText = text.replaceRange(
                selection.start,
                selection.end,
                insertText,
              );
              _controller.value = TextEditingValue(
                text: newText,
                selection: TextSelection.collapsed(
                  offset: selection.start + insertText.length,
                ),
              );
            } else {
              _controller.text = '$text$insertText';
              _controller.selection = TextSelection.collapsed(
                offset: _controller.text.length,
              );
            }
          }
        } else {
          // ✅ 取消时删除文本
          final newText = _controller.text.replaceAll('@所有人 ', '');
          _controller.text = newText;
          _controller.selection = TextSelection.collapsed(
            offset: _controller.text.length,
          );
        }
      }
    }
  }

  String generateCombineSummary(List<ZIMMessage> messageList) {
    final List<Map<String, String>> summaryItems = [];

    for (final message in messageList) {
      String text = '';
      switch (message.type) {
        case ZIMMessageType.text:
          final textMsg = message as ZIMTextMessage;
          if (textMsg.message.length <= 10) {
            text = textMsg.message;
          } else {
            text = '${textMsg.message.substring(0, 10)}...';
          }
          break;
        case ZIMMessageType.image:
          text = '[图片]';
          break;
        case ZIMMessageType.video:
          text = '[视频]';
          break;
        case ZIMMessageType.audio:
          text = '[音频]';
          break;
        case ZIMMessageType.file:
          text = '[文件]';
          break;
        case ZIMMessageType.combine:
          text = '[合并消息]';
          break;
        default:
          text = '[未知消息]';
      }

      summaryItems.add({'n': message.senderUserID, 't': text});
    }
    return jsonEncode(summaryItems);
  }

  void _initializeMentionUsers() {
    final zimMessage = widget.msg!.zimMessage;

    Map<String, String> extNames = {};
    try {
      if (zimMessage.extendedData.isNotEmpty) {
        final ext = jsonDecode(zimMessage.extendedData);
        if (ext is Map && ext["at_user_list"] is List) {
          for (final item in ext["at_user_list"]) {
            final id = item["user_id"] ?? "";
            final name = item["display_name"] ?? "";
            if (id.isNotEmpty) extNames[id] = name;
          }
        }
      }
    } catch (_) {}

    final mentionIDs = zimMessage.mentionedUserIDs;

    Map<String, UserInfoModel> map = {};
    for (final id in mentionIDs) {
      map[id] = UserInfoModel(userID: id, userName: extNames[id] ?? "");
    }

    // 这里更新 provider 即可
    ref.read(chatInputAtSomebodyProvider(widget.msg!.getKey()).notifier).state =
        map;

    // mentionAll
    _isAtAll = zimMessage.isMentionAll;
  }

  String _tryFormatJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      const encoder = JsonEncoder.withIndent('  '); // 每层缩进两个空格
      return encoder.convert(decoded);
    } catch (_) {
      // 若解析失败则原样返回，避免破坏非法内容
      return raw;
    }
  }

  void _refreshTextEditBarFromMessage() {
    if (widget.msg == null) return;

    String text = '';
    String subType = '';
    String searchedContent = '';
    if (widget.msg!.type == MessageType.text) {
      text = (widget.msg!.zimMessage as ZIMTextMessage).message;
    } else if (widget.msg!.type == MessageType.custom) {
      text = _tryFormatJson(
        (widget.msg!.zimMessage as ZIMCustomMessage).message,
      );
      subType = (widget.msg!.zimMessage as ZIMCustomMessage).subType.toString();
      searchedContent =
          (widget.msg!.zimMessage as ZIMCustomMessage).searchedContent;
    }

    _isInitializing = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      _searchedContentController?.value = TextEditingValue(
        text: searchedContent,
        selection: TextSelection.collapsed(offset: searchedContent.length),
      );
      _subTypeController?.value = TextEditingValue(
        text: subType,
        selection: TextSelection.collapsed(offset: subType.length),
      );
      _previousText = text;

      _initializeMentionUsers();

      _isInitializing = false;
    });
  }

  /// 把 provider 增加的 atUser 插入到文本框（仅新增的部分）
  /// 注意：只处理新增加的 mention，不处理删除逻辑。
  /// 把本次选中的用户以 @xxx 的形式插到光标处。
  ///
  /// 这里不做任何「是不是新增」的判断：能走到这儿就说明用户刚在成员列表里
  /// 确认过一次，该插就插。同一个人被 @ 两次是合法的，文本里会出现两段
  /// @xxx，而发送时的 mentionedUserIDs 仍由集合去重，互不影响。
  void _insertAtUsersIntoController(Map<String, UserInfoModel> atUserInfos) {
    if (_isInitializing || !_isTextEditable() || atUserInfos.isEmpty) return;

    final insertText =
        '${atUserInfos.entries.map((entry) {
          final userName = entry.value.userName.trim();
          return '@${userName.isNotEmpty ? userName : entry.key}';
        }).join(' ')} ';

    final controller = _controller;
    final text = controller.text;
    final selection = controller.selection;

    if (selection.isValid) {
      final start = selection.start;
      controller.value = TextEditingValue(
        text: text.replaceRange(start, selection.end, insertText),
        selection: TextSelection.collapsed(offset: start + insertText.length),
      );
    } else {
      final newText = text + insertText;
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }

    // 选人是在弹出的成员列表里完成的，回来时输入框已经失焦。
    // 把焦点还给刚插入的那个文本块：光标接着 @xxx 往下打字，
    // 复合编辑器内容较多时也会把该块滚进可视区。
    _composer?.activeFocusNode.requestFocus();
  }

  @override
  void initState() {
    super.initState();
    _plainController = widget.controller ?? TextEditingController();
    _searchedContentController =
        widget.searchedContentController ?? TextEditingController();
    _subTypeController = widget.subTypeController ?? TextEditingController();

    _isInitializing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshTextEditBarFromMessage();
      _isInitializing = false;

      // 🚀 初始化结束后自动获取焦点
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) {
          _textFieldFocusNode.requestFocus();
        }
      });
    });
  }

  @override
  void didUpdateWidget(ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller &&
        widget.controller != null) {
      _plainController = widget.controller!;
    }
    if (oldWidget.subTypeController != widget.subTypeController &&
        widget.subTypeController != null) {
      _subTypeController = widget.subTypeController;
    }
    if (oldWidget.searchedContentController !=
            widget.searchedContentController &&
        widget.searchedContentController != null) {
      _searchedContentController = widget.searchedContentController;
    }

    // 🚀 当从非编辑 → 编辑模式，刷新 text
    if (!oldWidget.isEditMode && widget.isEditMode && widget.msg != null) {
      _refreshTextEditBarFromMessage();
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    // ❗ 只有当 ChatInputBar 自己创建 controller 时才 dispose
    if (widget.controller == null) {
      _plainController.dispose();
    }
    if (widget.subTypeController == null) {
      _subTypeController?.dispose();
    }
    if (widget.searchedContentController == null) {
      _searchedContentController?.dispose();
    }

    _focusNode.dispose();
    _textFieldFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    vm = ref.read(
      messageListViewModelProvider(widget.conversationKey).notifier,
    );

    final isEmojiVisibleInfo = ref.watch(chatInputVisibleProvider);
    final atUsers = ref.watch(
      chatInputAtSomebodyProvider(widget.msg?.getKey()),
    );

    // 成员列表里每确认一次就来一个插入事件。
    // 不监听 @集合的变化：同一个人被再次选中时集合不变，事件才有。
    ref.listen<ChatAtInsertRequest?>(
      chatInputAtInsertRequestProvider(widget.msg?.getKey()),
      (previous, next) {
        if (next == null) return;
        _insertAtUsersIntoController(next.users);
        // 消费掉，避免同一个请求被重复处理
        ref
            .read(
              chatInputAtInsertRequestProvider(widget.msg?.getKey()).notifier,
            )
            .state = null;
      },
    );

    final isEmojiVisible =
        widget.isEditMode
            ? (widget.msg?.zimMessage.localMessageID.toString() ==
                    isEmojiVisibleInfo.item1
                ? isEmojiVisibleInfo.item2
                : false)
            : (isEmojiVisibleInfo.item1.isEmpty
                ? isEmojiVisibleInfo.item2
                : false);

    return Consumer(
      builder: (context, ref, child) {
        final isMultiSelectMode = ref.watch(messageMultiSelectModeProvider);
        // 在 build() 的 Consumer 中，用下面这段替换原有多选模式分支
        if (isMultiSelectMode && !widget.isEditMode) {
          return _buildMultiSelectedBar();
        } else {
          // fallback to original input bar rendering
          return _buildMessageInputBar(context, isEmojiVisible, atUsers);
        }
      },
    );
  }

  Widget _buildMultiSelectedBar() {
    // 三个普通按钮（同一行）
    final normalButtons = [
      _buildActionButton(
        '合并转发',
        onPressed: () {
          final sortedSelectedMessages =
              ref.read(messageSelectedMsgProvider).toList()
                ..sort((a, b) => a.orderKey.compareTo(b.orderKey));
          print('合并转发：当前排序好的消息列表 $sortedSelectedMessages');
          AppNavigator.pushDialog(
            context,
            CombineForwardSelectTargetPage(
              communityID: widget.communityID,
              onSelected: (ConversationModel selected, title, summary) {
                print('选中了需要合并转发的会话，会话名：${selected.conversationName}');
                ref.read(messageSelectedMsgProvider.notifier).state = {};
                ref.read(messageMultiSelectModeProvider.notifier).state = false;
                _sendCombineMessage(
                  sortedSelectedMessages,
                  title,
                  summary,
                  selected,
                );
              },
            ),
          );

          // TODO: implement combined forward
        },
      ),

      _buildActionButton(
        '删除指定消息',
        onPressed: () {
          final sortedSelectedMessages =
              ref.read(messageSelectedMsgProvider).toList()
                ..sort((a, b) => a.orderKey.compareTo(b.orderKey));
          final vm = ref.read(
            messageListViewModelProvider(widget.conversationKey).notifier,
          );
          showDeleteMessagesDialog(
            context,
            vm,
            sortedSelectedMessages,
            onDeleted: () {
              // 删除成功后清空选中状态并退出多选模式
              ref.read(messageSelectedMsgProvider.notifier).state = {};
              ref.read(messageMultiSelectModeProvider.notifier).state = false;
            },
          );
        },
      ),

      /*_buildActionButton('逐条转发', onPressed: () {
        // TODO: 待 SDK 支持批量发送消息后处理
      }),*/
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 第一行：3 个等宽按钮
          Row(
            children: List.generate(normalButtons.length, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
                  child: normalButtons[index],
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          // 第二行：取消多选（红底白字，整行）
          _buildDangerButton(
            '取消多选',
            onPressed: () {
              // 清空选中状态
              ref.read(messageSelectedMsgProvider.notifier).state = {};
              // 退出多选模式
              ref.read(messageMultiSelectModeProvider.notifier).state = false;
            },
          ),
        ],
      ),
    );
  }

  /// Feishu风格的扁平简洁输入栏
  Widget _buildMessageInputBar(
    BuildContext context,
    bool isEmojiVisible,
    Map<String, UserInfoModel> atUserInfos,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildReplySourcePreviewBar(),
          _buildAtUserTagBar(atUserInfos),
          if (widget.isEditMode &&
              widget.msg?.zimMessage.type == ZIMMessageType.custom)
            _buildCustomMsgEditFields(),
          // 可选: 图片/视频预览区域（视需要插入）
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Focus(
                  focusNode: _focusNode,
                  canRequestFocus: false,
                  // 复合编辑器里每个文本块已经自己把按键转给了
                  // _handleKeyboardEvent，这里不能再挂一次：Ctrl+V 这类
                  // 返回 ignored 的事件会继续冒泡上来，导致被处理两遍
                  // （表现为一次粘贴插进两张图）
                  onKeyEvent: _composer != null ? null : _handleKeyboardEvent,
                  child: _buildTextField(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 左侧图标区域：改为横向滚动
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.emoji_emotions_outlined),
                        color: isEmojiVisible ? Colors.blue : Colors.black,
                        tooltip: '选择表情',
                        onPressed: _toggleEmojiPicker,
                      ),
                      if (!widget.isEditMode)
                        IconButton(
                          icon: const Icon(Icons.image_outlined),
                          color: Colors.black,
                          tooltip: '选择图片',
                          onPressed: _onImagePressed,
                        ),
                      if (!widget.isEditMode)
                        IconButton(
                          icon: const Icon(Icons.videocam_outlined),
                          color: Colors.black,
                          tooltip: '选择视频',
                          onPressed: _onVideoPressed,
                        ),
                      if (!widget.isEditMode)
                        IconButton(
                          icon: const Icon(Icons.upload_file_rounded),
                          color: Colors.black,
                          tooltip: '选择文件',
                          onPressed: _onFilePressed,
                        ),
                      // 截图只在 Windows / macOS 提供：移动端有系统级截图手势，
                      // 插件也只覆盖桌面平台
                      if (!widget.isEditMode &&
                          ScreenshotHelper.isScreenshotSupported &&
                          _composer != null)
                        IconButton(
                          icon: const Icon(Icons.content_cut),
                          color: Colors.black,
                          tooltip: '截图（框选后可直接粘贴到输入框）',
                          onPressed: _onScreenshotPressed,
                        ),
                      if (!widget.isEditMode)
                        IconButton(
                          icon: const Icon(Icons.help_outline),
                          color: Colors.black,
                          tooltip: '发送随机自定义消息',
                          onPressed: _onNeedSendCustomMsgPressed,
                        ),
                      IconButton(
                        icon: const Icon(Icons.alternate_email),
                        color: Colors.black,
                        tooltip: 'At 某人',
                        onPressed: _onAtSomebodyPressed,
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.campaign_outlined,
                          color: _isAtAll ? Colors.blue : Colors.black,
                        ),
                        tooltip: 'At 所有人',
                        onPressed: _atAllPressed,
                      ),
                      if (!widget.isEditMode)
                        IconButton(
                          icon: Icon(
                            Icons.bolt_outlined,
                            color:
                                _sendTypingSignalEnabled
                                    ? Colors.blue
                                    : Colors.black,
                          ),
                          tooltip: '发送正在输入信令',
                          onPressed: _toggleTypingSignal,
                        ),
                      if (!widget.isEditMode)
                        IconButton(
                          icon: Icon(
                            Icons.done_all,
                            color:
                                _sendMessageReceiptEnabled
                                    ? Colors.blue
                                    : Colors.black,
                          ),
                          tooltip:
                              _sendMessageReceiptEnabled
                                  ? '消息回执：已开启'
                                  : '消息回执：已关闭',
                          onPressed: () {
                            setState(() {
                              _sendMessageReceiptEnabled =
                                  !_sendMessageReceiptEnabled;
                            });
                          },
                        ),
                      // 👇 后续新增按钮放在这里，无需担心宽度问题
                      // IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
                    ],
                  ),
                ),
              ),

              // 右侧发送/编辑区域保持不变
              Row(
                children:
                    widget.isEditMode
                        ? [
                          TextButton(
                            onPressed: () {
                              widget.onCancelEdit?.call(widget.msg!);
                            },
                            child: const Text(
                              "取消",
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed:
                                _controller.text.trim().isEmpty
                                    ? null
                                    : _onSaveEditPressed,
                            child: const Text(
                              "保存",
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                        ]
                        : [
                          IconButton(
                            icon: const Icon(Icons.send, color: Colors.blue),
                            onPressed: _onSendPressed,
                          ),
                        ],
              ),
            ],
          ),
          if (isEmojiVisible)
            SizedBox(
              height: 300,
              child: emoji.EmojiPicker(
                onEmojiSelected: _onEmojiSelected,
                config: const emoji.Config(
                  emojiViewConfig: emoji.EmojiViewConfig(emojiSizeMax: 24),
                  categoryViewConfig: emoji.CategoryViewConfig(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 输入框本体。
  ///
  /// 会话主输入框用复合编辑器（文字块和媒体块交替排布，看起来仍是一个框）；
  /// 气泡内的编辑态没有 composer，退化成普通单行文本框。
  Widget _buildTextField() {
    final composer = _composer;
    if (composer != null) {
      return ChatComposerField(
        controller: composer,
        onChanged: _onTextInputing,
        mentionLabels: _buildMentionLabels(),
        onKeyEvent: _handleKeyboardEvent,
        maxHeight: _kInputMaxHeight,
      );
    }

    return TextField(
      controller: _plainController,
      focusNode: _textFieldFocusNode,
      minLines: 1,
      maxLines: 6,
      decoration: const InputDecoration(hintText: '说点什么吧'),
      onChanged: _onTextInputing,
    );
  }

  /// 当前输入框里需要整体高亮 / 整体移动的 @xxx 文案。
  ///
  /// 口径要和插入时、以及气泡里 TextMsgItem 的匹配口径一致（都是「@显示名」），
  /// 否则会出现「输入框里没高亮，发出去却是可点击的 @」这种对不上的情况。
  List<String> _buildMentionLabels() {
    final atUserInfos = ref.read(
      chatInputAtSomebodyProvider(widget.msg?.getKey()),
    );
    return [
      if (_isAtAll) '@所有人',
      ...atUserInfos.entries.map((entry) {
        final userName = entry.value.userName.trim();
        return '@${userName.isNotEmpty ? userName : entry.key}';
      }),
    ];
  }

  /// 取出输入栏上挂着的源消息，并把展示条摘掉。
  ///
  /// 「取出即清空」而不是等发送成功再清空：和输入框里的文本一样，点了发送
  /// 就应该立刻回到干净状态，发送失败由消息气泡上的重发入口兜底。
  ZIMMessage? _takeReplyToMessage() {
    final notifier = ref.read(
      chatInputReplyMessageProvider(widget.conversationKey).notifier,
    );
    final replyToMessage = notifier.state;
    if (replyToMessage != null) {
      notifier.state = null;
    }
    return replyToMessage;
  }

  /// 构建输入栏上方的「正在回复某条消息」展示条
  Widget _buildReplySourcePreviewBar() {
    // 消息气泡内的编辑态复用了同一个输入栏，那里不参与回复流程
    if (widget.isEditMode) return const SizedBox.shrink();

    final replyToMessage = ref.watch(
      chatInputReplyMessageProvider(widget.conversationKey),
    );
    if (replyToMessage == null) return const SizedBox.shrink();

    return ReplySourcePreviewBar(
      replyToMessage: replyToMessage,
      senderDisplayName:
          widget.userInfos?[replyToMessage.senderUserID]?.userName,
      onCancel: () {
        ref
            .read(
              chatInputReplyMessageProvider(widget.conversationKey).notifier,
            )
            .state = null;
      },
    );
  }

  /// ✅ 构建自定义消息专属的编辑字段 (subType / searchedContent)
  Widget _buildCustomMsgEditFields() {
    final zimMsg = widget.msg?.zimMessage as ZIMCustomMessage?;
    if (zimMsg == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _subTypeController,
              decoration: const InputDecoration(
                labelText: 'subType',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              keyboardType: TextInputType.number,
              onChanged: (val) {
                // 可选：实时更新 msg 数据结构
                // 例如临时保存在本地，或者在保存时读取 controller
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchedContentController,
              decoration: const InputDecoration(
                labelText: 'searchedContent',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (val) {},
            ),
          ),
        ],
      ),
    );
  }

  /// 构建 @用户 或 @所有人 的 Tag 栏
  Widget _buildAtUserTagBar(Map<String, UserInfoModel> atUserInfos) {
    if (atUserInfos.isEmpty && !_isAtAll) return const SizedBox.shrink();

    final tagWidgets = <Widget>[];

    // ===== @所有人 =====
    if (_isAtAll) {
      tagWidgets.add(
        Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.orangeAccent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '@所有人',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isAtAll = false;
                    final newText = _controller.text.replaceAll('@所有人 ', '');
                    _controller.text = newText;
                    _controller.selection = TextSelection.collapsed(
                      offset: _controller.text.length,
                    );
                  });
                },
                child: const Icon(Icons.close, size: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // ===== 普通 @用户 =====
    tagWidgets.addAll(
      atUserInfos.entries.map((entry) {
        final userID = entry.key;
        final info = entry.value;

        // 优先 userName 为空则展示 userID
        final displayName = (info.userName.isNotEmpty) ? info.userName : userID;

        return Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blueAccent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '@$displayName',
                style: const TextStyle(
                  color: Colors.blue,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  setState(() {
                    final notifier = ref.read(
                      chatInputAtSomebodyProvider(
                        widget.msg?.getKey(),
                      ).notifier,
                    );
                    notifier.state = {...notifier.state}..remove(userID);
                  });
                },
                child: const Icon(Icons.close, size: 14, color: Colors.grey),
              ),
            ],
          ),
        );
      }),
    );

    return Container(
      height: 36,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      margin: const EdgeInsets.only(bottom: 8),
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(children: tagWidgets),
      ),
    );
  }

  Widget _buildActionButton(String text, {required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white, // 白底
        foregroundColor: Colors.blue, // 文本、icon 颜色
        elevation: 0,
        side: const BorderSide(color: Colors.blueAccent, width: 1),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 14)),
    );
  }

  Widget _buildDangerButton(String text, {required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red, // 红色高亮背景
          foregroundColor: Colors.white, // 白字
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  KeyEventResult _handleKeyboardEvent(FocusNode node, KeyEvent event) {
    // 仅在桌面端（Windows / macOS / Linux）拦截
    final isDesktop =
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;

    if (!isDesktop) {
      return KeyEventResult.ignored;
    }

    // Ctrl / Cmd + V：先去剪贴板里捞图片
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.keyV) {
      final pressed = HardwareKeyboard.instance.logicalKeysPressed;
      final isPasteModifierPressed =
          pressed.contains(LogicalKeyboardKey.controlLeft) ||
          pressed.contains(LogicalKeyboardKey.controlRight) ||
          pressed.contains(LogicalKeyboardKey.metaLeft) ||
          pressed.contains(LogicalKeyboardKey.metaRight);

      if (isPasteModifierPressed && _composer != null) {
        // 读剪贴板是异步的，而这里必须同步给出 KeyEventResult，
        // 所以不拦截按键：剪贴板里是图片时文本粘贴本来就是空操作，
        // 是文字时我们这边取不到图，正好各走各的，不会重复粘贴
        unawaited(_tryPasteImageFromClipboard());
      }
      return KeyEventResult.ignored;
    }

    // Enter / 小键盘 Enter
    final isEnterKey =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;

    if (event is KeyDownEvent && isEnterKey) {
      final pressed = HardwareKeyboard.instance.logicalKeysPressed;
      final isShiftPressed =
          pressed.contains(LogicalKeyboardKey.shiftLeft) ||
          pressed.contains(LogicalKeyboardKey.shiftRight);
      final isCtrlPressed =
          pressed.contains(LogicalKeyboardKey.controlLeft) ||
          pressed.contains(LogicalKeyboardKey.controlRight);

      // 🔹 Ctrl + Enter：作为换行使用 → 不拦截，让 TextField 处理（插入 \n）
      if (isCtrlPressed) {
        return KeyEventResult.ignored;
      }

      // 🔹 单独 Enter：发送消息 / 保存编辑
      if (!isShiftPressed) {
        if (_isInputEmpty) {
          // 不发送空消息，同时阻止插入换行
          return KeyEventResult.handled;
        }

        if (widget.isEditMode) {
          _onSaveEditPressed();
        } else {
          _onSendPressed();
        }
        // 阻止 TextField 再处理（避免多一个换行）
        return KeyEventResult.handled;
      }

      // 🔹 Shift + Enter：换行 → 不拦截
      return KeyEventResult.ignored;
    }

    return KeyEventResult.ignored;
  }
}
