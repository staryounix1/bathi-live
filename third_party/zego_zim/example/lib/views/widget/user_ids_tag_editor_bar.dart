import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class UserIDsTagEditorBar extends StatefulWidget {
  final String title;
  final void Function(List<String>) onSubmit;
  final VoidCallback onCancel;

  const UserIDsTagEditorBar({
    super.key,
    required this.title,
    required this.onSubmit,
    required this.onCancel,
  });

  @override
  State<UserIDsTagEditorBar> createState() => _UserIDsTagEditorBarState();
}

class _UserIDsTagEditorBarState extends State<UserIDsTagEditorBar> {
  final List<String> _userIDs = [];

  /// 添加 userID
  void _addUserID() async {
    String input = '';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("添加 UserID"),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: "输入 userID"),
          onChanged: (v) => input = v.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), // ✔ 必须 pop 自身 dialog
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("确认"),
          ),
        ],
      ),
    );

    if (input.isNotEmpty) {
      setState(() {
        _userIDs.add(input);
      });
    }
  }

  void _deleteUserID(String id) {
    setState(() {
      _userIDs.remove(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 标题
          Text(
            widget.title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          /// userID Chips 区域
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ..._userIDs.map(
                  (id) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Chip(
                      label: Text(id),
                      deleteIcon: const Icon(Icons.close),
                      onDeleted: () => _deleteUserID(id),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _addUserID,
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          /// 按钮区（取消 永远显示；提交 仅当 userIDs 非空）
          Row(
            children: [
              const Spacer(),

              /// 永远显示取消按钮
              TextButton.icon(
                onPressed: widget.onCancel,
                icon: const Icon(Icons.cancel),
                label: const Text("取消"),
              ),

              /// 只有有 userID 时，才显示提交按钮
              if (_userIDs.isNotEmpty) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () {
                    widget.onSubmit(_userIDs);
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text("提交"),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
