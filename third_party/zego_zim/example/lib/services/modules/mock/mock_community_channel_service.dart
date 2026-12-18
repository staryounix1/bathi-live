import 'dart:math';

import 'package:tuple/tuple.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/services/modules/community_channel_service_interface.dart';
import 'package:zego_zim/zego_zim.dart';

class MockCommunityChannelService extends ICommunityChannelService {
  static final MockCommunityChannelService _instance =
      MockCommunityChannelService._internal();
  factory MockCommunityChannelService() => _instance;

  MockCommunityChannelService._internal() {
    // TODO: 初始化监听回调
  }

  /*final List<ConversationModel> _fakeChannelList = [
    ConversationModel(
        conversationID: 'channel_a',
        conversationType: ZIMConversationType.communityChannel,
        conversationName: '重要通知',
        conversationAvatarUrl: '',
        conversationAlias: '',
        conversationAttributes: {'a': 'A', 'b': 'B'},
        conversationCategory: 'default',
        notificationStatus: NotificationStatus.notify,
        unreadMessageCount: 99,
        isPinned: false,
        marks: [],
        draft: '',
        mentionedInfoList: [],
        lastMessage: MessageModel(
            type: MessageType.text,
            zimMessage: ZIMTextMessage(message: '欢迎加入该社群')
              ..timestamp = DateTime.now().millisecondsSinceEpoch)),
    ConversationModel(
        conversationID: 'channel_b',
        conversationType: ZIMConversationType.communityChannel,
        conversationName: '广东地区',
        conversationAvatarUrl: '',
        conversationAlias: '',
        conversationAttributes: {'a': 'A', 'b': 'B'},
        conversationCategory: 'area',
        notificationStatus: NotificationStatus.notify,
        unreadMessageCount: 20,
        isPinned: false,
        marks: [],
        draft: '',
        mentionedInfoList: [],
        lastMessage: MessageModel(
            type: MessageType.text,
            zimMessage: ZIMTextMessage(message: 'cpdd')
              ..timestamp = DateTime.now().millisecondsSinceEpoch)),
    ConversationModel(
        conversationID: 'channel_c',
        conversationType: ZIMConversationType.communityChannel,
        conversationName: '东北地区',
        conversationAvatarUrl: '',
        conversationAlias: '',
        conversationAttributes: {'a': 'A', 'b': 'B'},
        conversationCategory: 'area',
        notificationStatus: NotificationStatus.notify,
        unreadMessageCount: 50,
        isPinned: false,
        marks: [],
        draft: '',
        mentionedInfoList: [],
        lastMessage: MessageModel(
            type: MessageType.text,
            zimMessage: ZIMTextMessage(message: '收卡')
              ..timestamp = DateTime.now().millisecondsSinceEpoch)),
    ConversationModel(
        conversationID: 'channel_d',
        conversationType: ZIMConversationType.communityChannel,
        conversationName: '川渝地区',
        conversationAvatarUrl: '',
        conversationAlias: '',
        conversationAttributes: {'a': 'A', 'b': 'B'},
        conversationCategory: 'area',
        notificationStatus: NotificationStatus.notify,
        unreadMessageCount: 130,
        isPinned: false,
        marks: [],
        draft: '',
        mentionedInfoList: [],
        lastMessage: MessageModel(
            type: MessageType.text,
            zimMessage: ZIMTextMessage(message: '？？？')
              ..timestamp = DateTime.now().millisecondsSinceEpoch)),
  ];*/
  final List<ConversationModel> _fakeChannelList = [
    ConversationModel(
      conversationID: 'lzpchn5',
      conversationType: ZIMConversationType.communityChannel,
      conversationName: '重要通知',
      conversationAvatarUrl: '',
      conversationAlias: '',
      conversationAttributes: {'a': 'A', 'b': 'B'},
      conversationCategory: 'default',
      notificationStatus: ZIMConversationNotificationStatus.notify,
      unreadMessageCount: 0,
      isPinned: false,
      marks: [],
      draft: '',
      mentionedInfoList: [],
      lastMessage: null,
      orderKey: 0,
    ),
  ];

  ConversationModel _getFakeChannelInfo(String conversationID) {
    final index = _fakeChannelList.indexWhere(
      (c) => c.conversationID == conversationID,
    );
    if (index != -1) {
      var fakeInfo = _fakeChannelList[index];
      return fakeInfo;
    } else {
      return ConversationModel.fromEmpty(
        const ConversationKey('', ZIMConversationType.unknown),
      );
    }
  }

  String getRandomChinese(int count) {
    // 生成随机三个汉字作为假的社群名
    final rand = Random();
    return String.fromCharCodes(
      List.generate(count, (_) => rand.nextInt(0x9FA5 - 0x4E00) + 0x4E00),
    );
  }

  @override
  Future<Tuple2<List<ConversationModel>, int>> queryCommunityChannelList({
    required String communityID,
    required int count,
    int? nextFlag,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return Tuple2(_fakeChannelList, 0);
  }

  @override
  Future<void> setChannelNotificationStatus({
    required String conversationID,
    required ZIMConversationNotificationStatus status,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    var info = _getFakeChannelInfo(conversationID);
    info.notificationStatus = status;
    for (final listener in communityChannelInfoChangedListeners) {
      listener([info], "");
    }
  }

  @override
  Future<void> createCommunityChannel({
    required String communityID,
    required String channelID,
    String? channelName,
    String? channelAvatarUrl,
    String? channelNotice,
    Map<String, String>? channelAttributes,
  }) {
    // TODO: implement createCommunityChannel
    throw UnimplementedError();
  }

  @override
  Future<void> clearChannelUnreadMessageCount({
    required String conversationID,
  }) {
    // TODO: implement clearChannelUnreadMessageCount
    throw UnimplementedError();
  }

  @override
  Future<void> deleteCommunityChannelAttributes({
    required String communityID,
    required String channelID,
    required List<String> keys,
  }) {
    // TODO: implement deleteCommunityChannelAttributes
    throw UnimplementedError();
  }

  @override
  Future<void> dismissCommunityChannel({
    required String communityID,
    required String channelID,
  }) {
    // TODO: implement dismissCommunityChannel
    throw UnimplementedError();
  }

  @override
  Future<List<CommunityChannelFullInfoModel>> queryCommunityChannelsInfo({
    required List<String> channelIDs,
    required String communityID,
  }) {
    // TODO: implement queryCommunityChannelsInfo
    throw UnimplementedError();
  }

  @override
  Future<void> setCommunityChannelAttributes({
    required String communityID,
    required String channelID,
    required Map<String, String> channelAttributes,
  }) {
    // TODO: implement setCommunityChannelAttributes
    throw UnimplementedError();
  }

  @override
  Future<void> updateCommunityChannelAvatarUrl({
    required String communityID,
    required String channelID,
    required String channelAvatarUrl,
  }) {
    // TODO: implement updateCommunityChannelAvatarUrl
    throw UnimplementedError();
  }

  @override
  Future<void> updateCommunityChannelName({
    required String communityID,
    required String channelID,
    required String channelName,
  }) {
    // TODO: implement updateCommunityChannelName
    throw UnimplementedError();
  }

  @override
  Future<void> updateCommunityChannelNotice({
    required String communityID,
    required String channelID,
    required String channelNotice,
  }) {
    // TODO: implement updateCommunityChannelNotice
    throw UnimplementedError();
  }

  @override
  Future<void> setChannelDraft({
    required String draft,
    required String conversationID,
  }) {
    // TODO: implement setChannelDraft
    throw UnimplementedError();
  }

  @override
  Future<Tuple2<List<UserInfoModel>, int?>> queryCommunityChannelMemberList({
    required String communityID,
    required String channelID,
    required int count,
    int? nextFlag,
  }) {
    // TODO: implement queryCommunityChannelMemberList
    throw UnimplementedError();
  }

  @override
  Future<void> muteCommunityChannel({
    required bool isMute,
    required String communityID,
    required String channelID,
    ZIMCommunityChannelMuteConfig? config,
  }) {
    // TODO: implement muteCommunityChannel
    throw UnimplementedError();
  }

  @override
  Future<void> muteCommunityChannelMembers({
    required bool isMute,
    required List<String> userIDs,
    required String communityID,
    ZIMCommunityMemberMuteConfig? config,
  }) {
    // TODO: implement muteCommunityChannelMembers
    throw UnimplementedError();
  }
}
