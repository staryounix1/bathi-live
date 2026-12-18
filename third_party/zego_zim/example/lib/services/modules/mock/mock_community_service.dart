import 'dart:math';

import 'package:tuple/tuple.dart';
import 'package:zego_zim_example/models/community/community_change_info_model.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/models/community/self_joined_community_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim/zego_zim.dart';

import '../../../models/user/user_info_model.dart';

//typedef SelfJoinedCommunityChanged = void Function(List<CommunityChangeInfoModel> changedCommunityList);
//typedef CommunityFullInfoChanged = void Function(List<CommunityFullInfoModel> changedCommunityFullInfoList);

class MockCommunityService extends ICommunityService {
  static final MockCommunityService _instance =
      MockCommunityService._internal();
  factory MockCommunityService() => _instance;

  MockCommunityService._internal() {
    // TODO: 初始化监听回调
  }

  final Map<String, CommunityFullInfoModel> _fakeCommunitys = {
    'lzpcmt5': CommunityFullInfoModel(
      communityID: 'lzpcmt5',
      communityName: '游戏王',
      communityAvatarUrl: '',
      communityNotice: '欢迎加入游戏王 OCG 讨论天地',
      communityAttributes: {'a': 'A', 'b': 'B'},
      createTime: DateTime.now().millisecondsSinceEpoch,
      creatorUserID: 'lzp1',
      currentMemberCount: 990000,
      isDoNotDisturb: false,
    ),
    /*'2': CommunityFullInfoModel(
        communityID: '2',
        communityName: '宝可梦',
        communityAvatarUrl: 'b',
        communityNotice: '欢迎加入宝可梦 PTCG 讨论天地',
        communityAttributes: {'a': 'A', 'b': 'B'},
        createTime: DateTime.now().millisecondsSinceEpoch,
        creatorUserID: 'lzp1',
        currentMemberCount: 770000),
    '3': CommunityFullInfoModel(
        communityID: '3',
        communityName: '符文战场',
        communityAvatarUrl: 'c',
        communityNotice: '欢迎加入英雄联盟符文战场讨论天地',
        communityAttributes: {'a': 'A', 'b': 'B'},
        createTime: DateTime.now().millisecondsSinceEpoch,
        creatorUserID: 'lzp1',
        currentMemberCount: 230000)*/
  };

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
      unreadMessageCount: 99,
      isPinned: false,
      marks: [],
      draft: '',
      mentionedInfoList: [],
      orderKey: 1,
      lastMessage: MessageModel(
        type: MessageType.text,
        zimMessage: ZIMTextMessage(message: '欢迎加入该社群')
          ..timestamp = DateTime.now().millisecondsSinceEpoch,
      ),
    ),
    /*ConversationModel(
        conversationID: 'channel_b',
        conversationType: ZIMConversationType.communityChannel,
        conversationName: '广东地区',
        conversationAvatarUrl: '',
        conversationAlias: '',
        conversationAttributes: {'a': 'A', 'b': 'B'},
        conversationCategory: 'area',
        notificationStatus: ZIMConversationNotificationStatus.notify,
        unreadMessageCount: 20,
        isPinned: false,
        marks: [],
        draft: '',
        mentionedInfoList: [],
        orderKey: 2,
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
        notificationStatus: ZIMConversationNotificationStatus.notify,
        unreadMessageCount: 50,
        isPinned: false,
        marks: [],
        draft: '',
        mentionedInfoList: [],
        orderKey: 3,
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
        notificationStatus: ZIMConversationNotificationStatus.notify,
        unreadMessageCount: 130,
        isPinned: false,
        marks: [],
        draft: '',
        mentionedInfoList: [],
        orderKey: 4,
        lastMessage: MessageModel(
            type: MessageType.text,
            zimMessage: ZIMTextMessage(message: '？？？')
              ..timestamp = DateTime.now().millisecondsSinceEpoch)),*/
  ];

  CommunityFullInfoModel _getFakeCommunityFullInfo(String communityID) {
    var fakeInfo = _fakeCommunitys[communityID];
    if (fakeInfo != null) {
      return fakeInfo;
    } else {
      return CommunityFullInfoModel(
        communityID: '',
        communityName: '未知社群',
        communityAvatarUrl: '',
        communityNotice: '',
        communityAttributes: {},
        createTime: 0,
        creatorUserID: '',
        currentMemberCount: 0,
        isDoNotDisturb: true,
      );
    }
  }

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
  Future<CommunityFullInfoModel> createCommunity({
    required String communityID,
    String? communityName,
    String? communityAvatarUrl,
    String? communityNotice,
    Map<String, String>? communityAttributes,
    ZIMCommunityJoinMode? joinMode,
  }) async {
    var fullInfo = CommunityFullInfoModel(
      communityID: communityID,
      communityName: communityName ?? '',
      communityAvatarUrl: communityAvatarUrl ?? '',
      communityNotice: communityNotice ?? '',
      communityAttributes: {},
      createTime: DateTime.now().millisecond,
      creatorUserID: 'lzp1',
      currentMemberCount: 10,
      isDoNotDisturb: false,
      joinMode: joinMode ?? ZIMCommunityJoinMode.any,
    );
    Future.delayed(const Duration(milliseconds: 500)).then((value) {
      // 模仿 create 之后给出 communityList add 的回调事件
      for (final listener in selfJoinedCommunityChangedListeners) {
        listener([
          CommunityChangeInfoModel(
            event: ZIMCommunityListChangeAction.added,
            changedCommunity: SelfJoinedCommunityModel.fromCommunityFullInfo(
              fullInfo,
            ),
          ),
        ]);
      }
    });
    _fakeCommunitys[communityID] = fullInfo;
    return fullInfo;
  }

  @override
  Future<CommunityFullInfoModel> joinCommunity({
    required String communityID,
    bool? isDoNotNotify,
  }) async {
    var fullInfo = CommunityFullInfoModel(
      communityID: communityID,
      communityName: getRandomChinese(3) + '交流论坛',
      communityAvatarUrl: '',
      communityNotice: '欢迎刚加入的新人！！！',
      communityAttributes: {},
      createTime: DateTime.now().millisecond,
      creatorUserID: 'lzp1',
      currentMemberCount: 99,
      isDoNotDisturb: false,
    );
    Future.delayed(const Duration(milliseconds: 500)).then((value) {
      // 模仿 join 之后给出 communityList add 的回调事件
      for (final listener in selfJoinedCommunityChangedListeners) {
        listener([
          CommunityChangeInfoModel(
            event: ZIMCommunityListChangeAction.added,
            changedCommunity: SelfJoinedCommunityModel.fromCommunityFullInfo(
              fullInfo,
            ),
          ),
        ]);
      }
    });
    _fakeCommunitys[communityID] = fullInfo;
    return fullInfo;
  }

  @override
  Future<void> leaveCommunity({required String communityID}) async {
    var fullInfo = _getFakeCommunityFullInfo(communityID);
    Future.delayed(const Duration(milliseconds: 500)).then((value) {
      // 模仿 leave 之后给出 communityList del 的回调事件
      for (final listener in selfJoinedCommunityChangedListeners) {
        listener([
          CommunityChangeInfoModel(
            event: ZIMCommunityListChangeAction.deleted,
            changedCommunity: SelfJoinedCommunityModel.fromCommunityFullInfo(
              fullInfo,
            ),
          ),
        ]);
      }
    });
    _fakeCommunitys.remove(communityID);
  }

  @override
  Future<void> dismissCommunity({required String communityID}) async {
    var fullInfo = _getFakeCommunityFullInfo(communityID);
    Future.delayed(const Duration(milliseconds: 500)).then((value) {
      // 模仿 dismiss 之后给出 communityList del 的回调事件
      for (final listener in selfJoinedCommunityChangedListeners) {
        listener([
          CommunityChangeInfoModel(
            event: ZIMCommunityListChangeAction.deleted,
            changedCommunity: SelfJoinedCommunityModel.fromCommunityFullInfo(
              fullInfo,
            ),
          ),
        ]);
      }
    });
    _fakeCommunitys.remove(communityID);
  }

  @override
  Future<List<SelfJoinedCommunityModel>> queryJoinedCommunityList({
    required int count,
    int? nextFlag,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    List<SelfJoinedCommunityModel> fakeCommunityList = [];
    for (final fakeInfo in _fakeCommunitys.values) {
      fakeCommunityList.add(
        SelfJoinedCommunityModel.fromCommunityFullInfo(fakeInfo)
          ..totalUnreadMessageCount = 299,
      );
    }
    return fakeCommunityList;
  }

  @override
  Future<CommunityFullInfoModel> queryCommunityFullInfo({
    required String communityID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _getFakeCommunityFullInfo(communityID);
  }

  @override
  Future<void> updateCommunityName({
    required String communityName,
    required String communityID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    var info = _getFakeCommunityFullInfo(communityID);
    final int randomThreeDigit = 100 + Random().nextInt(900);
    info.communityName = communityName;
    for (final listener in communityFullInfoChangedListeners) {
      listener([info]);
    }
  }

  @override
  Future<void> updateCommunityAvatarUrl({
    required String communityAvatarUrl,
    required String communityID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    var info = _getFakeCommunityFullInfo(communityID);
    info.communityAvatarUrl = communityAvatarUrl;
    for (final listener in communityFullInfoChangedListeners) {
      listener([info]);
    }
  }

  @override
  Future<void> updateCommunityNotice({
    required String communityNotice,
    required String communityID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    var info = _getFakeCommunityFullInfo(communityID);
    info.communityNotice = communityNotice;
    for (final listener in communityFullInfoChangedListeners) {
      listener([info]);
    }
  }

  @override
  Future<void> updateCommunityJoinMode({
    required ZIMCommunityJoinMode joinMode,
    required String communityID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    var info = _getFakeCommunityFullInfo(communityID);
    info.joinMode = joinMode;
    for (final listener in communityFullInfoChangedListeners) {
      listener([info]);
    }
  }

  @override
  Future<void> sendCommunityJoinApplication({
    required String communityID,
    String wording = '',
  }) async {
    // 模拟场景下没有审批流程，仅模拟接口耗时
    await Future.delayed(const Duration(milliseconds: 100));

    // 模拟申请产生 added 变更事件
    var info = _getFakeCommunityFullInfo(communityID);
    var applicationInfo = ZIMCommunityApplicationInfo(
      applyID: ++_nextFakeApplyId,
      type: ZIMCommunityApplicationType.join,
      state: ZIMCommunityApplicationState.waiting,
      communityInfo: ZIMCommunityInfo(communityID: communityID, communityName: info.communityName, communityAvatarUrl: info.communityAvatarUrl),
      wording: wording,
      createTime: DateTime.now().millisecondsSinceEpoch,
      updateTime: DateTime.now().millisecondsSinceEpoch,
    );
    _fakeSelfApplications.removeWhere(
      (e) => _selfApplicationKey(e) == _selfApplicationKey(applicationInfo),
    );
    _fakeSelfApplications.insert(0, applicationInfo);
    _notifySelfApplicationChanged(
      ZIMCommunityApplicationListAction.added,
      applicationInfo,
    );
  }

  @override
  Future<void> cancelCommunityJoinApplication({
    required String communityID,
    required int applyID,
  }) async {
    // 模拟场景下撤销立即生效，仅模拟接口耗时
    await Future.delayed(const Duration(milliseconds: 100));

    var index = _fakeSelfApplications.indexWhere(
      (e) => e.communityInfo.communityID == communityID && e.applyID == applyID,
    );
    if (index < 0) {
      return;
    }
    // 服务端语义：撤销后记录保留，状态置为已取消，并广播 updated 变更
    var info = _fakeSelfApplications[index];
    var cancelledInfo = ZIMCommunityApplicationInfo(
      applyID: info.applyID,
      type: info.type,
      state: ZIMCommunityApplicationState.cancelled,
      communityInfo: ZIMCommunityInfo(communityID: info.communityInfo.communityID, communityName: info.communityInfo.communityName, communityAvatarUrl: info.communityInfo.communityAvatarUrl),
      applyUser: info.applyUser,
      operatedUserID: info.operatedUserID,
      wording: info.wording,
      createTime: info.createTime,
      updateTime: DateTime.now().millisecondsSinceEpoch,
    );
    _fakeSelfApplications[index] = cancelledInfo;
    _notifySelfApplicationChanged(
      ZIMCommunityApplicationListAction.updated,
      cancelledInfo,
    );
  }

  final List<ZIMCommunityApplicationInfo> _fakeSelfApplications = [];

  int _nextFakeApplyId = 0;

  String _selfApplicationKey(ZIMCommunityApplicationInfo info) =>
      '${info.communityInfo.communityID}-${info.type.value}';

  void _notifySelfApplicationChanged(
    ZIMCommunityApplicationListAction action,
    ZIMCommunityApplicationInfo applicationInfo,
  ) {
    var changeInfo = ZIMCommunityApplicationChangeInfo(
      action: action,
      applicationInfo: applicationInfo,
    );
    for (final listener in communitySelfApplicationListChangedListeners) {
      listener([changeInfo]);
    }
  }

  @override
  Future<Tuple2<List<ZIMCommunityApplicationInfo>, int?>>
      queryCommunitySelfApplicationList({
        required int count,
        int nextFlag = 0,
      }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // 模拟服务端分页：按申请时间从新到旧，nextFlag 充当偏移量
    final sorted = List<ZIMCommunityApplicationInfo>.from(_fakeSelfApplications)
      ..sort((a, b) => b.createTime.compareTo(a.createTime));
    final start = nextFlag.clamp(0, sorted.length);
    final page = sorted.skip(start).take(count).toList();
    final next = start + page.length;
    return Tuple2(page, next < sorted.length ? next : null);
  }

  // ---------------- 管理员审核列表（无事件推送，仅查询 + 审批改动本地状态） ----------------

  /// 首次查询时为社群生成一批假申请（45 条，超过一页 30 条，便于验证分页）
  static const int _fakeAdminApplicationCount = 45;

  final Map<String, List<ZIMCommunityApplicationInfo>>
      _fakeCommunityApplications = {};

  int _nextFakeAdminApplyId = 100000;

  List<ZIMCommunityApplicationInfo> _ensureFakeApplications(String communityID) {
    return _fakeCommunityApplications.putIfAbsent(communityID, () {
      var info = _getFakeCommunityFullInfo(communityID);
      var now = DateTime.now().millisecondsSinceEpoch;
      return List.generate(_fakeAdminApplicationCount, (i) {
        // 前一半待审核，后面混入已通过/已拒绝/已过期/已取消/已入群/已禁用
        var state = ZIMCommunityApplicationState.waiting;
        if (i >= 20 && i % 6 == 1) {
          state = ZIMCommunityApplicationState.accepted;
        } else if (i >= 20 && i % 6 == 2) {
          state = ZIMCommunityApplicationState.rejected;
        } else if (i >= 20 && i % 6 == 3) {
          state = ZIMCommunityApplicationState.expired;
        } else if (i >= 20 && i % 6 == 4) {
          state = ZIMCommunityApplicationState.cancelled;
        } else if (i >= 20 && i % 6 == 5) {
          state = ZIMCommunityApplicationState.joined;
        } else if (i >= 40) {
          state = ZIMCommunityApplicationState.disabled;
        }
        var createTime = now - i * 60 * 1000;
        return ZIMCommunityApplicationInfo(
          applyID: ++_nextFakeAdminApplyId,
          type: ZIMCommunityApplicationType.join,
          state: state,
          communityInfo: ZIMCommunityInfo(communityID: communityID, communityName: info.communityName, communityAvatarUrl: info.communityAvatarUrl),
          applyUser: ZIMUserInfo(
            userID: 'applicant_${(i + 1).toString().padLeft(2, '0')}',
            userName: '申请用户${i + 1}',
          ),
          wording: i % 3 == 0 ? '大家好，我想加入社群交流学习' : '',
          createTime: createTime,
          updateTime: createTime,
        );
      });
    });
  }

  @override
  Future<Tuple2<List<ZIMCommunityApplicationInfo>, int?>>
      queryCommunityApplicationList({
        required String communityID,
        required int count,
        int nextFlag = 0,
      }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // 模拟服务端分页：按申请时间从新到旧，nextFlag 充当偏移量
    final applications = _ensureFakeApplications(communityID);
    final sorted = List<ZIMCommunityApplicationInfo>.from(applications)
      ..sort((a, b) => b.createTime.compareTo(a.createTime));
    final start = nextFlag.clamp(0, sorted.length);
    final page = sorted.skip(start).take(count).toList();
    final next = start + page.length;
    return Tuple2(page, next < sorted.length ? next : null);
  }

  @override
  Future<void> acceptCommunityJoinApplication({
    required String userID,
    required String communityID,
    required int applyID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _reviewFakeApplication(communityID, applyID,
        ZIMCommunityApplicationState.accepted);
  }

  @override
  Future<void> rejectCommunityJoinApplication({
    required String userID,
    required String communityID,
    required int applyID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _reviewFakeApplication(communityID, applyID,
        ZIMCommunityApplicationState.rejected);
  }

  void _notifyCommunityApplicationChanged(
    String communityID,
    ZIMCommunityApplicationListAction action,
    ZIMCommunityApplicationInfo applicationInfo,
  ) {
    var changeInfo = ZIMCommunityApplicationChangeInfo(
      action: action,
      applicationInfo: applicationInfo,
    );
    for (final listener in communityApplicationListChangedListeners) {
      listener(communityID, [changeInfo]);
    }
  }

  void _reviewFakeApplication(
    String communityID,
    int applyID,
    ZIMCommunityApplicationState newState,
  ) {
    var applications = _fakeCommunityApplications[communityID];
    if (applications == null) {
      return;
    }
    var index = applications.indexWhere((e) => e.applyID == applyID);
    if (index < 0) {
      return;
    }
    var info = applications[index];
    var reviewedInfo = ZIMCommunityApplicationInfo(
      applyID: info.applyID,
      type: info.type,
      state: newState,
      communityInfo: ZIMCommunityInfo(communityID: info.communityInfo.communityID, communityName: info.communityInfo.communityName, communityAvatarUrl: info.communityInfo.communityAvatarUrl),
      applyUser: info.applyUser,
      operatedUserID: 'mock_admin',
      wording: info.wording,
      createTime: info.createTime,
      updateTime: DateTime.now().millisecondsSinceEpoch,
    );
    applications[index] = reviewedInfo;
    // 模拟审批产生 updated 变更事件
    _notifyCommunityApplicationChanged(
      communityID,
      ZIMCommunityApplicationListAction.updated,
      reviewedInfo,
    );
  }

  @override
  Future<void> setCommunityAttributes({
    required Map<String, String> communityAttributes,
    required String communityID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    var info = _getFakeCommunityFullInfo(communityID);
    for (final attr in communityAttributes.entries) {
      info.communityAttributes[attr.key] = attr.value;
    }
    for (final listener in communityFullInfoChangedListeners) {
      listener([info]);
    }
    return;
  }

  @override
  Future<void> deleteCommunityAttributes({
    required List<String> keys,
    required String communityID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    var info = _getFakeCommunityFullInfo(communityID);
    for (final key in keys) {
      info.communityAttributes.remove(key);
    }
    for (final listener in communityFullInfoChangedListeners) {
      listener([info]);
    }
    return;
  }

  @override
  Future<void> inviteUsersIntoCommunity({
    required List<String> userIDs,
    required String communityID,
  }) {
    // TODO: implement inviteUsersIntoCommunity
    throw UnimplementedError();
  }

  @override
  Future<void> kickCommunityMembers({
    required List<String> userIDs,
    required String communityID,
  }) {
    // TODO: implement kickCommunityMembers
    throw UnimplementedError();
  }

  @override
  Future<Tuple2<List<UserInfoModel>, int?>> queryCommunityMemberList({
    required String communityID,
    required int count,
    int? nextFlag,
    String? channelID,
    bool? isMutedMember,
  }) {
    // TODO: implement queryCommunityMemberList
    throw UnimplementedError();
  }

  @override
  Future<void> transferCommunityOwner({
    required String toUserID,
    required String communityID,
  }) {
    // TODO: implement transferCommunityOwner
    throw UnimplementedError();
  }

  @override
  Future<void> updateCommunityMemberRole({
    required int memberRole,
    required String forUserID,
    required String communityID,
  }) {
    // TODO: implement updateCommunityMemberRole
    throw UnimplementedError();
  }

  @override
  Future<List<UserInfoModel>> queryCommunityMembers({
    required String communityID,
    required List<String> userIDs,
  }) {
    // TODO: implement queryCommunityMembers
    throw UnimplementedError();
  }

  @override
  Future<void> setCommunityNotificationStatus({
    required ZIMCommunityMessageNotificationStatus status,
    required String communityID,
  }) {
    // TODO: implement setCommunityNotificationStatus
    throw UnimplementedError();
  }

  @override
  Future<void> muteCommunityMembers({
    required bool isMute,
    required List<String> userIDs,
    required String communityID,
    ZIMCommunityMemberMuteConfig? config,
  }) {
    // TODO: implement muteCommunityMembers
    throw UnimplementedError();
  }

  @override
  Future<CommunityFullInfoModel> enterCommunityAsVisitor({
    required String communityID,
  }) {
    // TODO: implement enterCommunityAsVisitor
    throw UnimplementedError();
  }

  @override
  Future<void> quitCommunityAsVisitor({required String communityID}) {
    // TODO: implement quitCommunityAsVisitor
    throw UnimplementedError();
  }

  @override
  Future<void> updateCommunityVisitorFetchMessageCount({
    required String communityID,
    required int count,
  }) {
    // TODO: implement updateCommunityVisitorFetchMessageCount
    throw UnimplementedError();
  }

  @override
  Future<void> updateCommunityVisitorFetchMessageDuration({
    required String communityID,
    required int duration,
  }) {
    // TODO: implement updateCommunityVisitorFetchMessageDuration
    throw UnimplementedError();
  }
}
