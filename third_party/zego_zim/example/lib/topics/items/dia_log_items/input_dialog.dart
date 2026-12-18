import 'package:flutter/material.dart';

/// 用法：
/// showDialog(
///   context: context,
///   builder: (context) => InputDialog(
///     title: '请输入昵称',
///     onConfirm: (value) {
///       print('用户输入：$value');
///     },
///   ),
/// );
class InputDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final void Function(String)? onConfirm;

  const InputDialog({
    Key? key,
    required this.title,
    this.initialValue = '',
    this.onConfirm,
  }) : super(key: key);

  @override
  State<InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<InputDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          hintText: '请输入内容',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(), // 关闭弹窗
          child: const Text('取消', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(); // 关闭弹窗
            if (widget.onConfirm != null) {
              widget.onConfirm!(_controller.text);
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: const Text('确认'),
        ),
      ],
    );
  }
}
