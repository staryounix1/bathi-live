import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';

class MessageDoSearchInfoModel {
  final ConversationKey conversationKey;
  final ZIMMessageSearchConfig config;

  MessageDoSearchInfoModel({
    required this.conversationKey,
    required this.config,
  });
}
