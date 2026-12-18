import 'package:flutter/material.dart';

typedef CommonAlertActionCallback = Future<void> Function()?;

/// 单个按钮配置
class CommonAlertAction {
  final String text;
  final CommonAlertActionCallback onTap;
  final bool isDestructive;
  final bool autoPop;
  final TextStyle? textStyle;

  const CommonAlertAction({
    required this.text,
    this.onTap,
    this.isDestructive = false,
    this.autoPop = true,
    this.textStyle,
  });
}

/// 通用弹窗
class CommonAlertDialog extends StatelessWidget {
  final String? title;
  final String? message;
  final Widget? content;
  final List<CommonAlertAction> actions;

  const CommonAlertDialog({
    super.key,
    this.title,
    this.message,
    this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360, minWidth: 260),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if ((title ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    title!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (content != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: content!,
                )
              else if ((message ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    message!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(actions.length, (index) {
        final action = actions[index];
        return Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
          child: SizedBox(
            width: double.infinity,
            child: _ActionButton(
              action: action,
              onPressed: () async {
                if (action.autoPop) {
                  Navigator.of(context).pop(action.text);
                }
                await action.onTap?.call();
              },
            ),
          ),
        );
      }),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final CommonAlertAction action;
  final VoidCallback onPressed;

  const _ActionButton({required this.action, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final isDestructive = action.isDestructive;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        minimumSize: const Size.fromHeight(42),
        backgroundColor:
            isDestructive ? Colors.redAccent : const Color(0xFFF3F4F6),
        foregroundColor: isDestructive ? Colors.white : const Color(0xFF111827),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        action.text,
        textAlign: TextAlign.center,
        style: action.textStyle ??
            TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDestructive ? Colors.white : const Color(0xFF111827),
            ),
      ),
    );
  }
}

/// 对外暴露的调用方法
class CommonAlert {
  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    String? message,
    Widget? content,
    required List<CommonAlertAction> actions,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => CommonAlertDialog(
        title: title,
        message: message,
        content: content,
        actions: actions,
      ),
    );
  }
}
