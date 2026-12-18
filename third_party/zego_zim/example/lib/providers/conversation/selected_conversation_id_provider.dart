import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';

final selectedConversationIDProvider =
    StateProvider.autoDispose<ConversationKey>(
  (ref) => const ConversationKey('', ZIMConversationType.unknown),
);
