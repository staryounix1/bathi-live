import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

class EmojiReactionPopup extends StatelessWidget {
  final void Function(String emoji) onEmojiSelected;
  final VoidCallback? onDismiss;

  const EmojiReactionPopup({
    Key? key,
    required this.onEmojiSelected,
    this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onDismiss,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
          ),
          width: 200,
          height: 300,
          child: EmojiPicker(
            onEmojiSelected: (category, emoji) {
              onEmojiSelected(emoji.emoji);
            },
            config: const Config(
              emojiViewConfig: EmojiViewConfig(emojiSizeMax: 24),
              categoryViewConfig: CategoryViewConfig(),
            ),
          ),
        ),
      ),
    );
  }
}
