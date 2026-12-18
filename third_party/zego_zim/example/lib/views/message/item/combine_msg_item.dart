import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'dart:convert';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/views/message/page/combine_message_detail_show_page.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

class CombineMsgItem extends StatelessWidget {
  final MessageModel msg;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
      onGetUsersInfo;

  const CombineMsgItem({super.key, required this.msg, this.onGetUsersInfo});

  List<CombinedMsgEntry>? _parseSummary(String summary) {
    try {
      final List<dynamic> jsonList = json.decode(summary);
      return jsonList.map((item) {
        return CombinedMsgEntry(
          senderName: item['n'] ?? '',
          previewText: item['t'] ?? '',
        );
      }).toList();
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final combineMessage = msg.zimMessage as ZIMCombineMessage;
    final title = combineMessage.title;
    final summary = combineMessage.summary;
    final entries = _parseSummary(summary);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CombineMessageDetailShowPage(
              combineMessage: msg,
              onGetUsersInfo: onGetUsersInfo,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFE5F1FF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFB0C4DE), width: 1),
        ),
        constraints: const BoxConstraints(minWidth: 0, maxWidth: 260),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (entries != null) ...[
              ...List.generate(entries.take(5).length, (i) {
                final entry = entries[i];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: i == entries.length - 1 ? 0 : 4,
                  ),
                  child: Text(
                    '${entry.senderName}：${entry.previewText}',
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }),
              if (entries.length > 5)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '... 共 ${entries.length} 条记录',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
            ] else ...[
              Text(
                summary,
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CombinedMsgEntry {
  final String senderName;
  final String previewText;

  CombinedMsgEntry({required this.senderName, required this.previewText});
}
