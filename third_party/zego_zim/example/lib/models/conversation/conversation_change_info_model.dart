import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';

class ConversationChangeInfoModel {
  ListChangeEvent event;
  ConversationModel conversation;
  // 当会话为频道会话时携带
  String? communityID;

  ConversationChangeInfoModel({
    required this.event,
    required this.conversation,
    required this.communityID,
  });
}
