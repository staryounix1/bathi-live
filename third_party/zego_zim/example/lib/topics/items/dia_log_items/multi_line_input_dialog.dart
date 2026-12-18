import 'package:flutter/material.dart';

Future<String?> showMultiLineInputDialog({
  required BuildContext context,
  required String title,
  String initialValue = '',
}) {
  final TextEditingController controller = TextEditingController(
    text: initialValue,
  );

  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: Scrollbar(
            child: SingleChildScrollView(
              child: TextField(
                controller: controller,
                autofocus: true,
                maxLines: 5,
                minLines: 3,
                decoration: const InputDecoration(
                  hintText: '',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('取消', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('确认', style: TextStyle(color: Colors.blue)),
          ),
        ],
      );
    },
  );
}
