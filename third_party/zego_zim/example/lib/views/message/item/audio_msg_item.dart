import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';

class AudioMsgItem extends StatelessWidget {
  final MessageModel msg;

  const AudioMsgItem({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    final m = msg.zimMessage as ZIMAudioMessage;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.volume_up),
          const SizedBox(width: 8),
          Text('${m.audioDuration}s'),
        ],
      ),
    );
  }
}
