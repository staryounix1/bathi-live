import 'package:zego_zim/zego_zim.dart';

class GroupFullInfoModel {
  // 群 ID
  String groupID;
  // 群名
  String groupName;
  // 群头像
  String groupAvatarUrl;
  // 群公告
  String groupNotice;
  // 群备注，仅自己可见
  String groupAlias;
  // 群自定义 KV 属性
  Map<String, String> groupAttributes;
  // 群消息通知状态
  ZIMGroupMessageNotificationStatus notificationStatus;
  // 当前禁言模式
  ZIMGroupMuteMode muteMode;
  // 当前禁言模式下的禁言过期时间，单位为秒。0 表示未禁言，-1 表示永久禁言
  int mutedExpiredTime;
  // 自定义禁言模式下的角色列表
  List<int> mutedRoles;
  // 群创建时间
  int createTime;
  // 群成员数量上限
  int maxMemberCount;
  // 当前登录用户在该群的角色。非 ZIMGroupFullInfo 字段，由 VM 查询群成员信息后填充，
  // 用于决定「解散群组」还是「离开群组」等按角色区分的能力
  int selfMemberRole;

  GroupFullInfoModel({
    required this.groupID,
    required this.groupName,
    required this.groupAvatarUrl,
    required this.groupNotice,
    required this.groupAlias,
    required this.groupAttributes,
    required this.notificationStatus,
    required this.muteMode,
    required this.mutedExpiredTime,
    required this.mutedRoles,
    required this.createTime,
    required this.maxMemberCount,
    this.selfMemberRole = GroupMemberRole.member,
  });

  factory GroupFullInfoModel.fromZIMGroupFullInfo(ZIMGroupFullInfo info) {
    return GroupFullInfoModel(
      groupID: info.baseInfo.groupID,
      groupName: info.baseInfo.groupName,
      groupAvatarUrl: info.baseInfo.groupAvatarUrl,
      groupNotice: info.groupNotice,
      groupAlias: info.groupAlias,
      groupAttributes: info.groupAttributes,
      notificationStatus: info.notificationStatus,
      muteMode: info.mutedInfo.mode,
      mutedExpiredTime: info.mutedInfo.expiredTime,
      mutedRoles: info.mutedInfo.roles,
      createTime: info.createTime,
      maxMemberCount: info.maxMemberCount,
    );
  }

  GroupFullInfoModel copyWith({
    String? groupName,
    String? groupAvatarUrl,
    String? groupNotice,
    String? groupAlias,
    Map<String, String>? groupAttributes,
    ZIMGroupMessageNotificationStatus? notificationStatus,
    ZIMGroupMuteMode? muteMode,
    int? mutedExpiredTime,
    List<int>? mutedRoles,
    int? createTime,
    int? maxMemberCount,
    int? selfMemberRole,
  }) {
    return GroupFullInfoModel(
      groupID: groupID,
      groupName: groupName ?? this.groupName,
      groupAvatarUrl: groupAvatarUrl ?? this.groupAvatarUrl,
      groupNotice: groupNotice ?? this.groupNotice,
      groupAlias: groupAlias ?? this.groupAlias,
      groupAttributes: groupAttributes ?? this.groupAttributes,
      notificationStatus: notificationStatus ?? this.notificationStatus,
      muteMode: muteMode ?? this.muteMode,
      mutedExpiredTime: mutedExpiredTime ?? this.mutedExpiredTime,
      mutedRoles: mutedRoles ?? this.mutedRoles,
      createTime: createTime ?? this.createTime,
      maxMemberCount: maxMemberCount ?? this.maxMemberCount,
      selfMemberRole: selfMemberRole ?? this.selfMemberRole,
    );
  }

  bool get isOwner => selfMemberRole == GroupMemberRole.owner;
}

/// 群成员角色取值，与社群成员列表页里用的一套保持一致
class GroupMemberRole {
  static const int owner = 1;
  static const int admin = 2;
  static const int member = 3;

  static String label(int role) {
    switch (role) {
      case owner:
        return '群主';
      case admin:
        return '管理员';
      case member:
        return '普通成员';
      default:
        return '未知角色($role)';
    }
  }
}
