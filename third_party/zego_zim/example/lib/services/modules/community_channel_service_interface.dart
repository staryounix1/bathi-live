import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_change_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

typedef OnCommunityChannelListChanged = void Function(
  List<ConversationChangeInfoModel> changedChannelList,
  String communityID,
);
typedef OnCommunityChannelInfoChanged = void Function(
  List<ConversationModel> changedChannelInfoList,
  String communityID,
);
typedef OnCommunityChannelFullInfoUpdated = void Function(
  List<CommunityChannelFullInfoModel> updateInfoList,
  String communityID,
);

abstract class ICommunityChannelService {
  final List<OnCommunityChannelListChanged>
      communityChannelListChangedListeners = [];
  final List<OnCommunityChannelInfoChanged>
      communityChannelInfoChangedListeners = [];
  final List<OnCommunityChannelFullInfoUpdated>
      communityChannelFullInfoUpdatedListeners = [];

  Future<void> createCommunityChannel({
    required String communityID,
    required String channelID,
    String? channelName,
    String? channelAvatarUrl,
    String? channelNotice,
    Map<String, String>? channelAttributes,
  });

  Future<void> dismissCommunityChannel({
    required String communityID,
    required String channelID,
  });

  Future<void> updateCommunityChannelName({
    required String communityID,
    required String channelID,
    required String channelName,
  });

  Future<void> updateCommunityChannelAvatarUrl({
    required String communityID,
    required String channelID,
    required String channelAvatarUrl,
  });

  Future<void> updateCommunityChannelNotice({
    required String communityID,
    required String channelID,
    required String channelNotice,
  });

  Future<void> setCommunityChannelAttributes({
    required String communityID,
    required String channelID,
    required Map<String, String> channelAttributes,
  });

  Future<void> deleteCommunityChannelAttributes({
    required String communityID,
    required String channelID,
    required List<String> keys,
  });

  Future<List<CommunityChannelFullInfoModel>> queryCommunityChannelsInfo({
    required List<String> channelIDs,
    required String communityID,
  });

  Future<Tuple2<List<ConversationModel>, int>> queryCommunityChannelList({
    required String communityID,
    required int count,
    int? nextFlag,
  });

  Future<Tuple2<List<UserInfoModel>, int?>> queryCommunityChannelMemberList({
    required String communityID,
    required String channelID,
    required int count,
    int? nextFlag,
  });

  Future<void> setChannelNotificationStatus({
    required ZIMConversationNotificationStatus status,
    required String conversationID,
  });

  Future<void> clearChannelUnreadMessageCount({required String conversationID});

  Future<void> setChannelDraft({
    required String draft,
    required String conversationID,
  });

  Future<void> muteCommunityChannel({
    required bool isMute,
    required String communityID,
    required String channelID,
    ZIMCommunityChannelMuteConfig? config,
  });

  Future<void> muteCommunityChannelMembers({
    required bool isMute,
    required List<String> userIDs,
    required String communityID,
    ZIMCommunityMemberMuteConfig? config,
  });

  void addCommunityChannelListChangedListener(
    OnCommunityChannelListChanged listener,
  ) {
    communityChannelListChangedListeners.add(listener);
  }

  void removeCommunityChannelListChangedListener(
    OnCommunityChannelListChanged listener,
  ) {
    communityChannelListChangedListeners.remove(listener);
  }

  void addCommunityChannelInfoChangedListener(
    OnCommunityChannelInfoChanged listener,
  ) {
    communityChannelInfoChangedListeners.add(listener);
  }

  void removeCommunityChannelInfoChangedListener(
    OnCommunityChannelInfoChanged listener,
  ) {
    communityChannelInfoChangedListeners.remove(listener);
  }

  void addCommunityChannelFullInfoUpdatedListener(
    OnCommunityChannelFullInfoUpdated listener,
  ) {
    communityChannelFullInfoUpdatedListeners.add(listener);
  }

  void removeCommunityChannelFullInfoUpdatedListener(
    OnCommunityChannelFullInfoUpdated listener,
  ) {
    communityChannelFullInfoUpdatedListeners.remove(listener);
  }
}
