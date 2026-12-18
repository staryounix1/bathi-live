import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/group/group_full_info_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

typedef OnGroupMemberJoined = void Function(
    List<UserInfoModel> changedMemberList);
typedef OnGroupMemberLeft = void Function(
    List<UserInfoModel> changedMemberList);

/// 群详情发生变化（改名 / 换头像 / 改公告 / 属性变更 / 禁言变更）。
/// SDK 的这几个回调各自只带变更的那一部分，这里统一只抛 groupID，
/// 由业务侧重新查询一次完整的群详情，避免拼装出半份数据
typedef OnGroupInfoChanged = void Function(String groupID);

abstract class IGroupService {
  final List<OnGroupMemberJoined> groupMemberJoinedListeners = [];
  final List<OnGroupMemberLeft> groupMemberLeftListeners = [];
  final List<OnGroupInfoChanged> groupInfoChangedListeners = [];

  Future<Tuple2<List<UserInfoModel>, int?>> queryGroupMemberList({
    required String groupID,
    required int count,
    int? nextFlag,
  });

  /// 查询个人申请表（本人入群申请 / 被邀请 / 本人发出的邀请），服务端优先，
  /// 失败降级返回本地数据。
  Future<Tuple2<List<ZIMGroupApplicationInfo>, int?>> querySelfGroupApplicationList({
    required int count,
    int? nextFlag,
  });

  /// 查询指定群的审核表（仅该群 type=join 的入群申请），服务端优先，
  /// 失败降级返回本地数据。
  Future<Tuple2<List<ZIMGroupApplicationInfo>, int?>> queryGroupApplicationListByGroupID({
    required String groupID,
    required int count,
    int? nextFlag,
  });

  Future<List<UserInfoModel>> queryGroupMembers({
    required String groupID,
    required List<String> userIDs,
  });

  Future<void> inviteUsersIntoGroup({
    required List<String> userIDs,
    required String groupID,
  });

  Future<void> kickGroupMembers({
    required List<String> userIDs,
    required String groupID,
  });

  Future<GroupFullInfoModel> queryGroupFullInfo({required String groupID});

  Future<void> updateGroupName({
    required String groupName,
    required String groupID,
  });

  Future<void> updateGroupAvatarUrl({
    required String groupAvatarUrl,
    required String groupID,
  });

  Future<void> updateGroupNotice({
    required String groupNotice,
    required String groupID,
  });

  Future<void> setGroupAttributes({
    required Map<String, String> groupAttributes,
    required String groupID,
  });

  Future<void> deleteGroupAttributes({
    required List<String> keys,
    required String groupID,
  });

  Future<void> setGroupNotificationStatus({
    required ZIMConversationNotificationStatus status,
    required String groupID,
  });

  Future<void> muteGroup({
    required bool isMute,
    required String groupID,
    ZIMGroupMuteConfig? config,
  });

  Future<void> dismissGroup({required String groupID});

  Future<void> leaveGroup({required String groupID});

  void addGroupInfoChangedListener(OnGroupInfoChanged listener) {
    groupInfoChangedListeners.add(listener);
  }

  void removeGroupInfoChangedListener(OnGroupInfoChanged listener) {
    groupInfoChangedListeners.remove(listener);
  }
}
