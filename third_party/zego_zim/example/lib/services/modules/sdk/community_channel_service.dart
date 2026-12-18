import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/services/modules/community_channel_service_interface.dart';
import 'package:zego_zim_example/models/conversation/conversation_change_info_model.dart';
import 'package:zego_zim_example/services/modules/sdk/conversation_service.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

class CommunityChannelService extends ICommunityChannelService {
  static final CommunityChannelService _instance =
      CommunityChannelService._internal();
  factory CommunityChannelService() => _instance;

  CommunityChannelService._internal() {
    ZIMEventHandler.onCommunityChannelListChanged =
        _onCommunityChannelListChanged;
    ZIMEventHandler.onCommunityChannelInfoUpdated =
        _onCommunityChannelInfoUpdated;
  }

  @override
  Future<void> createCommunityChannel({
    required String communityID,
    required String channelID,
    String? channelName,
    String? channelAvatarUrl,
    String? channelNotice,
    Map<String, String>? channelAttributes,
  }) async {
    final ret = await ZIM.getInstance()!.createCommunityChannel(
          channelInfo: ZIMCommunityChannelInfo(
            communityID: communityID,
            channelID: channelID,
            channelName: channelName ?? '',
            channelAvatarUrl: channelAvatarUrl ?? '',
            channelType: ZIMCommunityChannelType.public,
          ),
          config: ZIMCommunityChannelCreateConfig(
            channelNotice: channelNotice ?? '',
            channelAttributes: channelAttributes ?? {},
          ),
        );
    return;
  }

  @override
  Future<void> dismissCommunityChannel({
    required String communityID,
    required String channelID,
  }) async {
    final ret = await ZIM.getInstance()!.dismissCommunityChannel(
          channelID: channelID,
          communityID: communityID,
        );
    return;
  }

  @override
  Future<void> updateCommunityChannelName({
    required String communityID,
    required String channelID,
    required String channelName,
  }) async {
    final ret = await ZIM.getInstance()!.updateCommunityChannelName(
          channelName: channelName,
          channelID: channelID,
          communityID: communityID,
        );
    return;
  }

  @override
  Future<void> updateCommunityChannelAvatarUrl({
    required String communityID,
    required String channelID,
    required String channelAvatarUrl,
  }) async {
    final ret = await ZIM.getInstance()!.updateCommunityChannelAvatarUrl(
          channelAvatarUrl: channelAvatarUrl,
          channelID: channelID,
          communityID: communityID,
        );
    return;
  }

  @override
  Future<void> updateCommunityChannelNotice({
    required String communityID,
    required String channelID,
    required String channelNotice,
  }) async {
    final ret = await ZIM.getInstance()!.updateCommunityChannelNotice(
          channelNotice: channelNotice,
          channelID: channelID,
          communityID: communityID,
        );
    return;
  }

  @override
  Future<void> setCommunityChannelAttributes({
    required String communityID,
    required String channelID,
    required Map<String, String> channelAttributes,
  }) async {
    final ret = await ZIM.getInstance()!.setCommunityChannelAttributes(
          channelAttributes: channelAttributes,
          channelID: channelID,
          communityID: communityID,
        );
    return;
  }

  @override
  Future<void> deleteCommunityChannelAttributes({
    required String communityID,
    required String channelID,
    required List<String> keys,
  }) async {
    final ret = await ZIM.getInstance()!.deleteCommunityChannelAttributes(
          keys: keys,
          channelID: channelID,
          communityID: communityID,
        );
    return;
  }

  @override
  Future<List<CommunityChannelFullInfoModel>> queryCommunityChannelsInfo({
    required List<String> channelIDs,
    required String communityID,
  }) async {
    final ret = await ZIM.getInstance()!.queryCommunityChannelsInfo(
          channelIDs: channelIDs,
          communityID: communityID,
        );
    List<CommunityChannelFullInfoModel> infoModelList = [];
    for (final channelInfo in ret.channelInfos) {
      print(
        '[DEMO] 查询频道禁言信息：(mode: ${channelInfo.muteInfo.mode}, expire time: ${channelInfo.muteInfo.expiredTime}, roles: ${channelInfo.muteInfo.roles})',
      );
      infoModelList.add(
        CommunityChannelFullInfoModel.fromCommunityChannelFullInfo(channelInfo),
      );
    }

    return infoModelList;
  }

  @override
  Future<Tuple2<List<ConversationModel>, int>> queryCommunityChannelList({
    required String communityID,
    required int count,
    int? nextFlag,
  }) async {
    final ret = await ZIM.getInstance()!.queryCommunityChannelList(
          communityID: communityID,
          count: count,
        );
    List<ConversationModel> channelConvModelList = [];
    for (final channel in ret.channelList) {
      channelConvModelList.add(
        ConversationModel.fromZIMCommunityChannel(channel: channel),
      );
    }

    return Tuple2(channelConvModelList, ret.nextFlag);
  }

  @override
  Future<Tuple2<List<UserInfoModel>, int?>> queryCommunityChannelMemberList({
    required String communityID,
    required String channelID,
    required int count,
    int? nextFlag,
  }) async {
    // TODO: 当前版本查询频道成员列表等同于查询社群成员列表，后续添加私密频道后调整
    final ret = await ZIM.getInstance()!.queryCommunityMemberList(
          communityID: communityID,
          count: count,
          config: ZIMCommunityMemberListQueryConfig(nextFlag: nextFlag ?? 0),
        );
    List<UserInfoModel> memberModelList = [];
    for (final member in ret.memberList) {
      memberModelList.add(UserInfoModel.fromZIMCommunityMemberInfo(member));
    }
    return Tuple2(memberModelList, ret.nextFlag == 0 ? null : ret.nextFlag);
  }

  @override
  Future<void> setChannelNotificationStatus({
    required ZIMConversationNotificationStatus status,
    required String conversationID,
  }) async {
    final ret = await ZIM.getInstance()!.setConversationNotificationStatus(
          status,
          conversationID,
          ZIMConversationType.communityChannel,
        );
    return;
  }

  @override
  Future<void> clearChannelUnreadMessageCount({
    required String conversationID,
  }) async {
    final ret = await ZIM.getInstance()!.clearConversationUnreadMessageCount(
          conversationID,
          ZIMConversationType.communityChannel,
        );
    return;
  }

  @override
  Future<void> setChannelDraft({
    required String draft,
    required String conversationID,
  }) async {
    final ret = await ZIM.getInstance()!.setConversationDraft(
          draft,
          conversationID,
          ZIMConversationType.communityChannel,
        );
    return;
  }

  @override
  Future<void> muteCommunityChannel({
    required bool isMute,
    required String communityID,
    required String channelID,
    ZIMCommunityChannelMuteConfig? config,
  }) async {
    final ret = await ZIM.getInstance()!.muteCommunityChannels(
          isMute: isMute,
          channelIDs: [channelID],
          communityID: communityID,
          config: config ?? ZIMCommunityChannelMuteConfig(),
        );
    return;
  }

  @override
  Future<void> muteCommunityChannelMembers({
    required bool isMute,
    required List<String> userIDs,
    required String communityID,
    ZIMCommunityMemberMuteConfig? config,
  }) async {
    final ret = await ZIM.getInstance()!.muteCommunityMembers(
          isMute: isMute,
          userIDs: userIDs,
          communityID: communityID,
          config: config ?? ZIMCommunityMemberMuteConfig(),
        );
    return;
  }

  void _onCommunityChannelListChanged(
    ZIM zim,
    ZIMCommunityChannelListChangedEventResult result,
  ) {
    List<ConversationChangeInfoModel> listChangeInfoModelList = [];
    List<ConversationModel> infoUpdateModelList = [];
    for (final changeInfo in result.changeInfoList) {
      print(
        '[DEMO] 当前频道列表发生变更. action: ${changeInfo.action}, channel id: ${changeInfo.channel.baseInfo.channelID}, community id:${changeInfo.channel.baseInfo.communityID}, channel name: ${changeInfo.channel.baseInfo.channelName}, channel avatar: ${changeInfo.channel.baseInfo.channelAvatarUrl}',
      );
      if (changeInfo.action == ZIMCommunityChannelListChangeAction.added ||
          changeInfo.action == ZIMCommunityChannelListChangeAction.deleted) {
        listChangeInfoModelList.add(
          ConversationChangeInfoModel(
            event:
                changeInfo.action == ZIMCommunityChannelListChangeAction.added
                    ? ListChangeEvent.added
                    : ListChangeEvent.deleted,
            conversation: ConversationModel.fromZIMCommunityChannel(
              channel: changeInfo.channel,
            ),
            communityID: changeInfo.channel.baseInfo.communityID,
          ),
        );
      } else {
        infoUpdateModelList.add(
          ConversationModel.fromZIMCommunityChannel(
            channel: changeInfo.channel,
          ),
        );
      }
    }

    if (listChangeInfoModelList.isNotEmpty) {
      for (final listener in communityChannelListChangedListeners) {
        listener(listChangeInfoModelList, result.communityID);
      }
    }
    if (infoUpdateModelList.isNotEmpty) {
      for (final listener in communityChannelInfoChangedListeners) {
        listener(infoUpdateModelList, result.communityID);
      }
    }
  }

  void _onCommunityChannelInfoUpdated(
    ZIM zim,
    ZIMCommunityChannelInfoUpdatedEventResult result,
  ) {
    List<CommunityChannelFullInfoModel> updateInfoModelList = [];
    for (final updateInfo in result.updateInfoList) {
      print(
        '[DEMO] 当前频道详细信息发生变更. name: ${updateInfo.channelInfo.baseInfo.channelName}, avatar: ${updateInfo.channelInfo.baseInfo.channelAvatarUrl}, notice:${updateInfo.channelInfo.channelNotice}, mute mode: ${updateInfo.channelInfo.muteInfo.mode}, muted expired time: ${updateInfo.channelInfo.muteInfo.expiredTime}',
      );
      updateInfoModelList.add(
        CommunityChannelFullInfoModel.fromCommunityChannelFullInfo(
          updateInfo.channelInfo,
        ),
      );
    }

    if (updateInfoModelList.isNotEmpty) {
      for (final listener in communityChannelFullInfoUpdatedListeners) {
        listener(updateInfoModelList, result.communityID);
      }
    }
  }
}
