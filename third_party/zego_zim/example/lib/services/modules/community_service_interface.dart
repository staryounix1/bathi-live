import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_change_info_model.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/community/self_joined_community_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_change_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

typedef OnSelfJoinedCommunityChanged =
    void Function(List<CommunityChangeInfoModel> changedCommunityList);
typedef OnCommunityFullInfoChanged =
    void Function(List<CommunityFullInfoModel> changedCommunityFullInfoList);
typedef OnCommunityChannelListChanged =
    void Function(List<ConversationChangeInfoModel> changedChannelList);
typedef OnCommunityChannelInfoChanged =
    void Function(List<ConversationModel> changedChannelInfoList);
typedef OnCommunityMemberJoined =
    void Function(String communityID, List<UserInfoModel> changedMemberList);
typedef OnCommunityMemberLeft =
    void Function(String communityID, List<UserInfoModel> changedMemberList);
typedef OnCommunityMemberInfoUpdated =
    void Function(String communityID, List<UserInfoModel> changedMemberList);
typedef OnCommunitySelfApplicationListChanged =
    void Function(List<ZIMCommunityApplicationChangeInfo> changeInfoList);
typedef OnCommunityApplicationListChanged =
    void Function(
      String communityID,
      List<ZIMCommunityApplicationChangeInfo> changeInfoList,
    );

abstract class ICommunityService {
  final List<OnSelfJoinedCommunityChanged> selfJoinedCommunityChangedListeners =
      [];
  final List<OnCommunityFullInfoChanged> communityFullInfoChangedListeners = [];
  final List<OnCommunityChannelListChanged>
  communityChannelListChangedListeners = [];
  final List<OnCommunityChannelInfoChanged>
  communityChannelInfoChangedListeners = [];
  final List<OnCommunityMemberJoined> communityMemberJoinedListeners = [];
  final List<OnCommunityMemberLeft> communityMemberLeftListeners = [];
  final List<OnCommunityMemberInfoUpdated> communityMemberInfoUpdatedListeners =
      [];
  final List<OnCommunitySelfApplicationListChanged>
  communitySelfApplicationListChangedListeners = [];
  final List<OnCommunityApplicationListChanged>
  communityApplicationListChangedListeners = [];

  Future<CommunityFullInfoModel> createCommunity({
    required String communityID,
    String? communityName,
    String? communityAvatarUrl,
    String? communityNotice,
    Map<String, String>? communityAttributes,
    ZIMCommunityJoinMode? joinMode,
  });

  Future<CommunityFullInfoModel> joinCommunity({
    required String communityID,
    bool? isDoNotNotify,
  });

  Future<void> sendCommunityJoinApplication({
    required String communityID,
    String wording = '',
  });

  /// 返回 Tuple2(申请列表, 下一页 flag)；flag 为 null 表示没有更多数据。
  /// 列表按申请时间从新到旧返回。
  Future<Tuple2<List<ZIMCommunityApplicationInfo>, int?>>
  queryCommunitySelfApplicationList({required int count, int nextFlag = 0});

  Future<void> cancelCommunityJoinApplication({
    required String communityID,
    required int applyID,
  });

  /// 管理员（群主/管理员）查询指定社群的入群申请列表（含待审核与已处理），
  /// 分页返回，按申请时间从新到旧。
  /// 返回 Tuple2(申请列表, 下一页 flag)；flag 为 null 表示没有更多数据。
  Future<Tuple2<List<ZIMCommunityApplicationInfo>, int?>>
  queryCommunityApplicationList({
    required String communityID,
    required int count,
    int nextFlag = 0,
  });

  Future<void> acceptCommunityJoinApplication({
    required String userID,
    required String communityID,
    required int applyID,
  });

  Future<void> rejectCommunityJoinApplication({
    required String userID,
    required String communityID,
    required int applyID,
  });

  Future<void> leaveCommunity({required String communityID});

  /// 以游客身份进入社群。
  ///
  /// 和正式加入的关键差别：SDK **不会**抛 onCommunityListChanged，
  /// 所以游客社群不会自动出现在已加入列表里，需要调用方自己记住
  /// （见 VisitorCommunityListViewModel）。
  Future<CommunityFullInfoModel> enterCommunityAsVisitor({
    required String communityID,
  });

  /// 以游客身份退出社群
  Future<void> quitCommunityAsVisitor({required String communityID});

  /// 设置游客可拉取的消息条数（群主 / 管理员）
  Future<void> updateCommunityVisitorFetchMessageCount({
    required String communityID,
    required int count,
  });

  /// 设置游客可拉取的消息时间区间，单位秒（群主 / 管理员）
  Future<void> updateCommunityVisitorFetchMessageDuration({
    required String communityID,
    required int duration,
  });

  Future<void> dismissCommunity({required String communityID});

  Future<void> inviteUsersIntoCommunity({
    required List<String> userIDs,
    required String communityID,
  });

  Future<void> kickCommunityMembers({
    required List<String> userIDs,
    required String communityID,
  });

  Future<void> updateCommunityMemberRole({
    required int memberRole,
    required String forUserID,
    required String communityID,
  });

  Future<void> transferCommunityOwner({
    required String toUserID,
    required String communityID,
  });

  Future<void> muteCommunityMembers({
    required bool isMute,
    required List<String> userIDs,
    required String communityID,
    ZIMCommunityMemberMuteConfig? config,
  });

  Future<Tuple2<List<UserInfoModel>, int?>> queryCommunityMemberList({
    required String communityID,
    required int count,
    int? nextFlag,
    String? channelID,
    bool? isMutedMember,
  });

  Future<List<UserInfoModel>> queryCommunityMembers({
    required String communityID,
    required List<String> userIDs,
  });

  Future<List<SelfJoinedCommunityModel>> queryJoinedCommunityList({
    required int count,
    int? nextFlag,
  });

  Future<CommunityFullInfoModel> queryCommunityFullInfo({
    required String communityID,
  });

  Future<void> updateCommunityName({
    required String communityName,
    required String communityID,
  });

  Future<void> updateCommunityAvatarUrl({
    required String communityAvatarUrl,
    required String communityID,
  });

  Future<void> updateCommunityNotice({
    required String communityNotice,
    required String communityID,
  });

  Future<void> updateCommunityJoinMode({
    required ZIMCommunityJoinMode joinMode,
    required String communityID,
  });

  Future<void> setCommunityAttributes({
    required Map<String, String> communityAttributes,
    required String communityID,
  });

  Future<void> deleteCommunityAttributes({
    required List<String> keys,
    required String communityID,
  });

  Future<void> setCommunityNotificationStatus({
    required ZIMCommunityMessageNotificationStatus status,
    required String communityID,
  });

  // Listeners 的数组增删实现直接在接口文件编写，因为实现都一样
  void addSelfCommunityChangedListener(OnSelfJoinedCommunityChanged listener) {
    selfJoinedCommunityChangedListeners.add(listener);
  }

  void removeSelfCommunityChangedListener(
    OnSelfJoinedCommunityChanged listener,
  ) {
    selfJoinedCommunityChangedListeners.remove(listener);
  }

  void addCommunityFullInfoChangedListener(
    OnCommunityFullInfoChanged listener,
  ) {
    communityFullInfoChangedListeners.add(listener);
  }

  void removeCommunityFullInfoChangedListener(
    OnCommunityFullInfoChanged listener,
  ) {
    communityFullInfoChangedListeners.remove(listener);
  }

  void addCommunityMemberJoinedListener(OnCommunityMemberJoined listener) {
    communityMemberJoinedListeners.add(listener);
  }

  void removeCommunityMemberJoinedListener(OnCommunityMemberJoined listener) {
    communityMemberJoinedListeners.remove(listener);
  }

  void addCommunityMemberLeftListener(OnCommunityMemberLeft listener) {
    communityMemberLeftListeners.add(listener);
  }

  void removeCommunityMemberLeftListener(OnCommunityMemberLeft listener) {
    communityMemberLeftListeners.remove(listener);
  }

  void addCommunityMemberInfoUpdatedListener(
    OnCommunityMemberInfoUpdated listener,
  ) {
    communityMemberInfoUpdatedListeners.add(listener);
  }

  void removeCommunityMemberInfoUpdatedListener(
    OnCommunityMemberInfoUpdated listener,
  ) {
    communityMemberInfoUpdatedListeners.remove(listener);
  }

  void addCommunitySelfApplicationListChangedListener(
    OnCommunitySelfApplicationListChanged listener,
  ) {
    communitySelfApplicationListChangedListeners.add(listener);
  }

  void removeCommunitySelfApplicationListChangedListener(
    OnCommunitySelfApplicationListChanged listener,
  ) {
    communitySelfApplicationListChangedListeners.remove(listener);
  }

  void addCommunityApplicationListChangedListener(
    OnCommunityApplicationListChanged listener,
  ) {
    communityApplicationListChangedListeners.add(listener);
  }

  void removeCommunityApplicationListChangedListener(
    OnCommunityApplicationListChanged listener,
  ) {
    communityApplicationListChangedListeners.remove(listener);
  }
}
