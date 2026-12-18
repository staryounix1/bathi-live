import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/models/community/community_channel_full_info_model.dart';
import 'package:zego_zim_example/services/modules/community_channel_service_interface.dart';

// ✅ Provider 定义
final channelFullInfoViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ChannelFullInfoViewModel, CommunityChannelFullInfoModel,
        CommunityChannelKey>(ChannelFullInfoViewModel.new);

// ✅ ViewModel 实现
class ChannelFullInfoViewModel extends AutoDisposeFamilyAsyncNotifier<
    CommunityChannelFullInfoModel, CommunityChannelKey> {
  late String _communityID;
  late String _channelID;
  late ICommunityChannelService _service;

  @override
  Future<CommunityChannelFullInfoModel> build(CommunityChannelKey key) async {
    _communityID = key.item1;
    _channelID = key.item2;
    _service = ref.read(ZIMSDKServiceProvider).getCommunityChannelService();

    ref.onDispose(() {
      print('[VM dispose] ChannelFullInfoViewModel dispose.');
      _service.removeCommunityChannelFullInfoUpdatedListener(
        _onCommunityChannelFullInfoChanged,
      );
    });
    // 初始化时加载社群频道详情
    _service.addCommunityChannelFullInfoUpdatedListener(
      _onCommunityChannelFullInfoChanged,
    );

    return _queryCommunityChannelFullInfo();
  }

  Future<void> dismissCommunityChannel() async {
    return await _service.dismissCommunityChannel(
      communityID: _communityID,
      channelID: _channelID,
    );
  }

  Future<void> updateCommunityChannelName(String channelName) async {
    return await _service.updateCommunityChannelName(
      channelName: channelName,
      communityID: _communityID,
      channelID: _channelID,
    );
  }

  Future<void> updateCommunityChannelAvatarUrl(String channelAvatarUrl) async {
    return await _service.updateCommunityChannelAvatarUrl(
      channelAvatarUrl: channelAvatarUrl,
      communityID: _communityID,
      channelID: _channelID,
    );
  }

  Future<void> updateCommunityChannelNotice(String channelNotice) async {
    return await _service.updateCommunityChannelNotice(
      channelNotice: channelNotice,
      communityID: _communityID,
      channelID: _channelID,
    );
  }

  Future<void> setCommunityChannelAttributes(
    Map<String, String> channelAttributes,
  ) async {
    return await _service.setCommunityChannelAttributes(
      channelAttributes: channelAttributes,
      communityID: _communityID,
      channelID: _channelID,
    );
  }

  Future<void> deleteCommunityChannelAttributes(List<String> keys) async {
    return await _service.deleteCommunityChannelAttributes(
      keys: keys,
      communityID: _communityID,
      channelID: _channelID,
    );
  }

  Future<void> setConversationNotificationStatus(
    ZIMConversationNotificationStatus status,
  ) async {
    return await _service.setChannelNotificationStatus(
      status: status,
      conversationID: _channelID,
    );
  }

  Future<void> muteCommunityChannel(
    bool isMute,
    ZIMCommunityChannelMuteConfig config,
  ) async {
    return await _service.muteCommunityChannel(
      isMute: isMute,
      communityID: _communityID,
      channelID: _channelID,
      config: config,
    );
  }

  Future<CommunityChannelFullInfoModel> _queryCommunityChannelFullInfo() async {
    final ret = await _service.queryCommunityChannelsInfo(
      channelIDs: [_channelID],
      communityID: _communityID,
    );
    return ret.first;
  }

  void _onCommunityChannelFullInfoChanged(
    List<CommunityChannelFullInfoModel> infoList,
    String communityID,
  ) {
    print('[DEMO] 收到社群频道详细信息更新. 社群 ID：${communityID}');
    if (communityID != _communityID) {
      return;
    }

    for (final fullInfo in infoList) {
      print(
        '[DEMO] 收到频道详细信息变更：name: ${fullInfo.channelName}, mute mode: ${fullInfo.muteMode}',
      );
      if (fullInfo.channelID == _channelID) {
        state = AsyncData(fullInfo);
        break;
      }
    }
  }
}
