import 'dart:developer';
import 'package:universal_io/io.dart';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zego_zim_example/topics/items/msg_items/msg_bottom_box/msg_bottom_model.dart';

import 'msg_bottom_box_expand/msg_normal_bottom_box_expand.dart';

class MsgNormalBottomBox extends StatefulWidget {
  final void Function(String) onSendText;
  final void Function(String?) onCameraPressed;
  final void Function(String?) onImagePressed;
  final void Function(String?) onVideoPressed;
  final MsgNormalBottomBoxController controller;

  const MsgNormalBottomBox({
    Key? key,
    required this.onSendText,
    required this.onCameraPressed,
    required this.onImagePressed,
    required this.onVideoPressed,
    required this.controller,
  }) : super(key: key);

  @override
  State<MsgNormalBottomBox> createState() => _MsgNormalBottomBoxState();
}

class _MsgNormalBottomBoxState extends State<MsgNormalBottomBox> {
  late final MsgNormalBottomBoxController controller;
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = widget.controller;
    controller.addListener(() => setState(() {}));

    // 外部收起键盘或面板的统一回调
    MsgBottomModel.nonselfOnTapResponse = () {
      controller.collapseAll();
      FocusScope.of(context).unfocus();
    };
  }

  @override
  void dispose() {
    controller.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _onEmojiSelected(Emoji emoji) {
    _textController
      ..text += emoji.emoji
      ..selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
  }

  void _onBackspacePressed() {
    _textController
      ..text = _textController.text.characters.skipLast(1).toString()
      ..selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // 点击输入框外收回键盘和面板
        controller.collapseAll();
        FocusScope.of(context).unfocus();
      },
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(width: 1, color: Colors.grey.shade300),
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.grey,
                offset: Offset(0.0, 12.0),
                blurRadius: 15.0,
                spreadRadius: 4.0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 输入行
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(20, 10, 0, 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey, width: 0.5),
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: TextField(
                        controller: _textController,
                        textInputAction: TextInputAction.send,
                        onTap: () {
                          // 点击输入框只收起面板，不收回键盘
                          controller.hideAllPanels();
                        },
                        onSubmitted: (value) {
                          if (value.isNotEmpty) {
                            widget.onSendText(value);
                            _textController.clear();
                            controller.hideAllPanels();
                          }
                        },
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.only(
                            top: 0,
                            left: 15,
                            right: 15,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  IconButton(
                    icon: const Icon(Icons.emoji_emotions_outlined, size: 30),
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      controller.toggleEmojiPanel();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_sharp, size: 30),
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      controller.toggleExpandPanel();
                    },
                  ),
                ],
              ),
              // 面板区域（动画高度）
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: controller.emojiShowing || controller.expandShowing
                    ? 250
                    : 20,
                child: controller.emojiShowing
                    ? EmojiPicker(
                        onEmojiSelected: (Category? category, Emoji emoji) =>
                            _onEmojiSelected(emoji),
                        onBackspacePressed: _onBackspacePressed,
                        config: const Config(),
                      )
                    : controller.expandShowing
                        ? MsgNormalBottomBoxExpand(
                            onCameraIconButtonOnPressed: widget.onCameraPressed,
                            onImageIconButtonOnPressed: widget.onImagePressed,
                            onVideoIconButtonOnPressed: widget.onVideoPressed,
                          )
                        : const SizedBox(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 控制器，管理面板状态
class MsgNormalBottomBoxController extends ChangeNotifier {
  bool emojiShowing = false;
  bool expandShowing = false;

  void toggleEmojiPanel() {
    emojiShowing = !emojiShowing;
    if (emojiShowing) expandShowing = false;
    notifyListeners();
  }

  void toggleExpandPanel() {
    expandShowing = !expandShowing;
    if (expandShowing) emojiShowing = false;
    notifyListeners();
  }

  void hideAllPanels() {
    emojiShowing = false;
    expandShowing = false;
    notifyListeners();
  }

  void collapseAll() {
    hideAllPanels();
  }
}
