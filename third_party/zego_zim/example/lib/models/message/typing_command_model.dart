import 'package:zego_zim/zego_zim.dart';

class TypingCommandModel {
  final String fromUserID;
  final String conversationID;
  final ZIMConversationType conversationType;
  final String displayName;
  final int expiredTime;

  TypingCommandModel({
    required this.fromUserID,
    required this.conversationID,
    required this.conversationType,
    required this.displayName,
    required this.expiredTime,
  });
}
