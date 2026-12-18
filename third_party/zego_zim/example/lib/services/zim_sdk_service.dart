import 'package:faker/faker.dart';
import 'dart:math';
import 'package:zego_zim/zego_zim.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/services/modules/community_channel_service_interface.dart';

import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/modules/conversation_service_interface.dart';
import 'package:zego_zim_example/services/modules/friend_service_interface.dart';
import 'package:zego_zim_example/services/modules/group_service_interface.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/modules/user_service_interface.dart';
import 'package:zego_zim_example/services/modules/mock/mock_community_channel_service.dart';
import 'package:zego_zim_example/services/modules/mock/mock_message_service.dart';
import 'package:zego_zim_example/services/modules/mock/mock_community_service.dart';
import 'package:zego_zim_example/services/modules/sdk/community_service.dart';
import 'package:zego_zim_example/services/modules/sdk/conversation_service.dart';
import 'package:zego_zim_example/services/modules/sdk/friend_service.dart';
import 'package:zego_zim_example/services/modules/sdk/message_service.dart';
import 'package:zego_zim_example/services/modules/sdk/user_service.dart';
import 'package:zego_zim_example/services/modules/sdk/community_channel_service.dart';
import 'package:zego_zim_example/services/modules/sdk/group_service.dart';

// 通过编译前改变该变量来明确哪个模块需要走 mock
// Provider 每一次拿到的都是 Service 的单例，不会因无人引用而被意外析构
final ZIMSDKServiceProvider = Provider<ZIMSDKService>((ref) => ZIMSDKService());

// SDK 调用和数据回调并转为 model 的交互层，在 SDK 还没实现完的情况下可以 mock 返回假数据
class ZIMSDKService {
  //late final IConversationService _conversationService;
  late final IUserService _userService;
  late final ICommunityService _communityService;
  late final ICommunityChannelService _communityChannelService;
  late final IMessageService _messageService;
  late final IConversationService _conversationService;
  late final IFriendService _friendService;
  late final IGroupService _groupService;

  static final ZIMSDKService _instance = ZIMSDKService._internal();
  factory ZIMSDKService() => _instance;
  ZIMSDKService._internal() {
    // 触发每个业务模块 service 的构造方法
    // 通过编译前改变该变量来明确哪个模块需要走 mock
    _userService = UserService();
    _communityService = CommunityService();
    _communityChannelService = CommunityChannelService();
    _messageService = MessageService();
    _conversationService = ConversationService();
    _friendService = FriendService();
    _groupService = GroupService();
  }

  IUserService getUserService() {
    return _userService;
  }

  ICommunityService getCommunityService() {
    return _communityService;
  }

  ICommunityChannelService getCommunityChannelService() {
    return _communityChannelService;
  }

  IMessageService getMessageService() {
    return _messageService;
  }

  IConversationService getConversationService() {
    return _conversationService;
  }

  IFriendService getFriendService() {
    return _friendService;
  }

  IGroupService getGroupService() {
    return _groupService;
  }
}
