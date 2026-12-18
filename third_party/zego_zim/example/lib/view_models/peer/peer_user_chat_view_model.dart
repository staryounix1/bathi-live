import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/services/modules/conversation_service_interface.dart';
import 'package:zego_zim_example/services/modules/user_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

/*final peerUserChatViewModelProvider = AsyncNotifierProvider.autoDispose.family<
    PeerUserChatViewModel,
    UserInfoModel,
    String>(PeerUserChatViewModel.new);

class PeerUserChatViewModel extends AutoDisposeFamilyAsyncNotifier<UserInfoModel, String> {
  late final IUserService _userService;
  late final IConversationService _conversationService;
  late final String conversationID;

  @override
  Future<UserInfoModel> build(String userID) async {
    _userService = ref.read(ZIMSDKServiceProvider).getUserService();
    _conversationService = ref.read(ZIMSDKServiceProvider).getConversationService();
    ref.onDispose(() {
      print('[VM dispose] PeerUserChatViewModel dispose.');
    });
    conversationID = userID;
    // TODO: 后续可扩展成支持好友能力
    return await _userService.queryUsersInfo(userID: [conversationID], isQueryFromServer: false);
  }

  Future<void> clearUnreadMessageCount() async {
    return await _conversationService.clearConversationUnreadMessageCount(conversationID: conversationID, conversationType: ZIMConversationType.peer);
  }
}*/
