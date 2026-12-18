import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/modules/friend_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/views/peer/view/peer_user_profile_card.dart';

class PeerUserDetailPage extends StatefulWidget {
  final ZIMUserInfo initialUserInfo;

  const PeerUserDetailPage({super.key, required this.initialUserInfo});

  @override
  State<PeerUserDetailPage> createState() => _PeerUserDetailPageState();
}

class _PeerUserDetailPageState extends State<PeerUserDetailPage> {
  late final IFriendService _friendService = ZIMSDKService().getFriendService();
  late ZIMUserInfo _userInfo = widget.initialUserInfo;
  ZIMFriendInfo? _friendInfo;
  Object? _loadError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLatestUserInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('个人详情')),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
              ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('资料加载失败：$_loadError'),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _loadLatestUserInfo,
                      child: const Text('重试'),
                    ),
                  ],
                ),
              )
              : ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  PeerUserProfileCard(
                    userInfo: _userInfo,
                    friendInfo: _friendInfo,
                  ),
                ],
              ),
    );
  }

  Future<void> _loadLatestUserInfo() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final userID = widget.initialUserInfo.userID;
      final results = await Future.wait<dynamic>([
        ZIM.getInstance()!.queryUsersInfo([
          userID,
        ], ZIMUserInfoQueryConfig(isQueryFromServer: true)),
        ZIM.getInstance()!.checkFriendsRelation(
          [userID],
          ZIMFriendRelationCheckConfig(type: ZIMFriendRelationCheckType.single),
        ),
      ]);
      final userResult = results[0] as ZIMUsersInfoQueriedResult;
      final relationResult = results[1] as ZIMFriendsRelationCheckedResult;
      _throwIfUserOperationFailed(userResult.errorUserList);
      _throwIfUserOperationFailed(relationResult.errorUserList);
      if (userResult.userList.isEmpty) {
        throw StateError('未查询到用户 $userID');
      }

      final isFriend =
          relationResult.relationInfos.isNotEmpty &&
          _relationContainsFriend(relationResult.relationInfos.first.type);
      final friendInfo =
          isFriend
              ? await _friendService.queryFriendInfo(userID: userID)
              : null;
      if (!mounted) return;
      setState(() {
        _userInfo = friendInfo ?? userResult.userList.first.baseInfo;
        _friendInfo = friendInfo;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  bool _relationContainsFriend(ZIMUserRelationType type) {
    return type == ZIMUserRelationType.singleHave ||
        type == ZIMUserRelationType.bothSelfHave ||
        type == ZIMUserRelationType.bothAllHave;
  }

  void _throwIfUserOperationFailed(List<ZIMErrorUserInfo> errors) {
    if (errors.isEmpty) return;
    final error = errors.first;
    throw StateError('${error.userID} 操作失败，错误码：${error.reason}');
  }
}
