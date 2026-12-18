import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NameAndIDSwitcher extends StatefulWidget {
  final String name;
  final String id;

  const NameAndIDSwitcher({Key? key, required this.name, required this.id})
      : super(key: key);

  @override
  State<NameAndIDSwitcher> createState() => _NameAndIDSwitcherState();
}

class _NameAndIDSwitcherState extends State<NameAndIDSwitcher> {
  bool _showID = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: () {
        setState(() {
          _showID = !_showID;
        });
      },
      child: _showID
          ? InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: widget.id));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("已复制 ID")));
              },
              child: Text(
                widget.id,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                ),
              ),
            )
          : Text(
              widget.name,
              style: const TextStyle(color: Colors.white, fontSize: 20),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
    );
  }
}
