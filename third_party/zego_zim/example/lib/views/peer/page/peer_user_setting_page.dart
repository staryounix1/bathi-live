import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_duration.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/services/modules/conversation_service_interface.dart';
import 'package:zego_zim_example/services/modules/friend_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/views/peer/page/create_peer_conversation_page.dart';
import 'package:zego_zim_example/views/peer/view/peer_user_profile_card.dart';

class PeerUserSettingPage extends StatefulWidget {
  final ConversationModel conversation;

  const PeerUserSettingPage({super.key, required this.conversation});

  @override
  State<PeerUserSettingPage> createState() => _PeerUserSettingPageState();
}

class _PeerUserSettingPageState extends State<PeerUserSettingPage> {
  static const _destructDurationOptions = <int>[
    0,
    60,
    300,
    3600,
    86400,
    604800,
  ];

  late final IFriendService _friendService = ZIMSDKService().getFriendService();
  late final IConversationService _conversationService =
      ZIMSDKService().getConversationService();
  ZIMUserInfo? _userInfo;
  ZIMFriendInfo? _friendInfo;
  Object? _loadError;
  bool _isLoading = true;
  bool _isBusy = false;
  bool _isBlocked = false;
  ZIMUserRelationType _friendRelationType = ZIMUserRelationType.unknown;
  bool _applicationSent = false;
  late int _messageDestructDuration;

  String get _peerUserID => widget.conversation.peerUserID;

  bool get _hasFriendOnSelfSide =>
      _friendRelationType == ZIMUserRelationType.singleHave ||
      _friendRelationType == ZIMUserRelationType.bothSelfHave ||
      _friendRelationType == ZIMUserRelationType.bothAllHave;

  @override
  void initState() {
    super.initState();
    _messageDestructDuration = widget.conversation.messageDestructDuration;
    _loadUserAndRelations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('单聊设置')),
      backgroundColor: const Color(0xFFF5F6F8),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null || _userInfo == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('资料加载失败：$_loadError'),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loadUserAndRelations,
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }

    final user = _userInfo!;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        PeerUserProfileCard(
          userInfo: user,
          friendInfo: _friendInfo,
          conversationID: widget.conversation.conversationID,
        ),
        const SizedBox(height: 12),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: ListTile(
            enabled: !_isBusy,
            leading: const Icon(Icons.timer_outlined),
            title: const Text('消息定时销毁'),
            subtitle: Text(
              _messageDestructDuration == 0
                  ? '当前已关闭'
                  : '发送后 ${formatMessageDestructDuration(_messageDestructDuration)} 自动销毁',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _setMessageDestructDuration,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.block),
                title: const Text('加入黑名单'),
                subtitle: Text(_isBlocked ? '对方当前已在黑名单中' : '对方当前不在黑名单中'),
                value: _isBlocked,
                onChanged: _isBusy ? null : _setBlocked,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(_friendRelationIcon, color: _friendRelationColor),
                title: Text(_friendRelationTitle),
                subtitle: Text(_friendRelationDescription),
              ),
              const Divider(height: 1),
              if (_hasFriendOnSelfSide) ...[
                ListTile(
                  enabled: !_isBusy,
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('设置好友备注'),
                  subtitle: Text(
                    _friendInfo?.friendAlias.isNotEmpty == true
                        ? _friendInfo!.friendAlias
                        : '暂无备注',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _editFriendAlias,
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !_isBusy,
                  leading: const Icon(Icons.tune),
                  title: const Text('设置好友属性'),
                  subtitle: Text(
                    _friendInfo?.friendAttributes.isNotEmpty == true
                        ? formatFriendAttributes(_friendInfo!.friendAttributes)
                        : '暂无好友属性',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _editFriendAttributes,
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !_isBusy,
                  leading: const Icon(Icons.person_remove_outlined),
                  title: const Text('删除好友'),
                  subtitle: const Text('可选择单向删除或双向解除好友关系'),
                  trailing: const Icon(Icons.chevron_right),
                  iconColor: Colors.red,
                  textColor: Colors.red,
                  onTap: _deleteFriend,
                ),
              ] else ...[
                ListTile(
                  enabled: !_isBusy,
                  leading: const Icon(Icons.person_add),
                  title: const Text('直接添加好友'),
                  subtitle: const Text('无需等待对方同意'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _addFriendDirectly,
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !_isBusy && !_applicationSent,
                  leading: const Icon(Icons.outgoing_mail),
                  title: Text(_applicationSent ? '好友申请已发送' : '发送好友申请'),
                  subtitle: const Text('等待对方接受申请'),
                  trailing:
                      _applicationSent
                          ? const Icon(Icons.check, color: Colors.green)
                          : const Icon(Icons.chevron_right),
                  onTap: _applicationSent ? null : _sendFriendApplication,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: ListTile(
            enabled: !_isBusy,
            leading: const Icon(Icons.add_comment_outlined),
            title: const Text('为该用户创建新聊天'),
            subtitle: const Text('指定新的 conversationID，建立另一个单聊'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              AppNavigator.push(
                context,
                CreatePeerConversationPage(
                  peerUserInfo: user,
                  currentConversationID: widget.conversation.conversationID,
                ),
                toRight: true,
              );
            },
          ),
        ),
        if (_isBusy)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Future<void> _loadUserAndRelations() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final zim = ZIM.getInstance()!;
      final results = await Future.wait<dynamic>([
        zim.queryUsersInfo([
          _peerUserID,
        ], ZIMUserInfoQueryConfig(isQueryFromServer: true)),
        zim.checkUserIsInBlacklist(_peerUserID),
        zim.checkFriendsRelation([
          _peerUserID,
        ], ZIMFriendRelationCheckConfig(type: ZIMFriendRelationCheckType.both)),
      ]);
      final userResult = results[0] as ZIMUsersInfoQueriedResult;
      if (userResult.userList.isEmpty) {
        throw StateError('未查询到用户 $_peerUserID');
      }
      final blacklistResult = results[1] as ZIMBlacklistCheckedResult;
      final relationResult = results[2] as ZIMFriendsRelationCheckedResult;
      _throwIfUserOperationFailed(userResult.errorUserList);
      _throwIfUserOperationFailed(relationResult.errorUserList);
      final relationType =
          relationResult.relationInfos.isEmpty
              ? ZIMUserRelationType.unknown
              : relationResult.relationInfos.first.type;
      final hasFriendOnSelfSide = _relationHasFriendOnSelfSide(relationType);
      final friendInfo =
          hasFriendOnSelfSide
              ? await _friendService.queryFriendInfo(userID: _peerUserID)
              : null;
      if (!mounted) return;
      setState(() {
        _userInfo = friendInfo ?? userResult.userList.first.baseInfo;
        _friendInfo = friendInfo;
        _isBlocked = blacklistResult.isUserInBlacklist;
        _friendRelationType = relationType;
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

  bool _relationHasFriendOnSelfSide(ZIMUserRelationType type) {
    return type == ZIMUserRelationType.singleHave ||
        type == ZIMUserRelationType.bothSelfHave ||
        type == ZIMUserRelationType.bothAllHave;
  }

  String get _friendRelationTitle {
    switch (_friendRelationType) {
      case ZIMUserRelationType.bothAllHave:
        return '双方互为好友';
      case ZIMUserRelationType.bothSelfHave:
        return '我已添加对方';
      case ZIMUserRelationType.bothOtherHave:
        return '对方已添加我';
      case ZIMUserRelationType.bothAllNo:
        return '双方暂无好友关系';
      case ZIMUserRelationType.singleHave:
        return '我已添加对方';
      case ZIMUserRelationType.singleNo:
        return '我未添加对方';
      case ZIMUserRelationType.unknown:
        return '好友关系未知';
    }
  }

  String get _friendRelationDescription {
    switch (_friendRelationType) {
      case ZIMUserRelationType.bothAllHave:
        return '我已添加对方，对方也已添加我';
      case ZIMUserRelationType.bothSelfHave:
        return '对方尚未添加我';
      case ZIMUserRelationType.bothOtherHave:
        return '我尚未添加对方';
      case ZIMUserRelationType.bothAllNo:
        return '双方均未添加对方';
      case ZIMUserRelationType.singleHave:
      case ZIMUserRelationType.singleNo:
        return '当前仅获得单向关系结果';
      case ZIMUserRelationType.unknown:
        return '暂时无法确认双方好友状态';
    }
  }

  IconData get _friendRelationIcon {
    switch (_friendRelationType) {
      case ZIMUserRelationType.bothAllHave:
        return Icons.people_alt;
      case ZIMUserRelationType.bothSelfHave:
      case ZIMUserRelationType.bothOtherHave:
      case ZIMUserRelationType.singleHave:
        return Icons.person_add_alt_1;
      case ZIMUserRelationType.bothAllNo:
      case ZIMUserRelationType.singleNo:
        return Icons.people_outline;
      case ZIMUserRelationType.unknown:
        return Icons.help_outline;
    }
  }

  Color get _friendRelationColor {
    switch (_friendRelationType) {
      case ZIMUserRelationType.bothAllHave:
        return Colors.green;
      case ZIMUserRelationType.bothSelfHave:
      case ZIMUserRelationType.bothOtherHave:
      case ZIMUserRelationType.singleHave:
        return Colors.blue;
      case ZIMUserRelationType.bothAllNo:
      case ZIMUserRelationType.singleNo:
        return Colors.black45;
      case ZIMUserRelationType.unknown:
        return Colors.orange;
    }
  }

  Future<void> _setBlocked(bool blocked) async {
    await _runAction(() async {
      if (blocked) {
        final result = await ZIM.getInstance()!.addUsersToBlacklist([
          _peerUserID,
        ]);
        _throwIfUserOperationFailed(result.errorUserList);
      } else {
        final result = await ZIM.getInstance()!.removeUsersFromBlacklist([
          _peerUserID,
        ]);
        _throwIfUserOperationFailed(result.errorUserList);
      }
      if (mounted) setState(() => _isBlocked = blocked);
      _showMessage(blocked ? '已加入黑名单' : '已移出黑名单');
    });
  }

  Future<void> _addFriendDirectly() async {
    final wording = await _askWording('直接添加好友', '可填写添加说明（选填）');
    if (wording == null) return;
    await _runAction(() async {
      final result = await ZIM.getInstance()!.addFriend(
        _peerUserID,
        ZIMFriendAddConfig(wording: wording),
      );
      if (mounted) {
        setState(() {
          _friendInfo = result.friendInfo;
          _userInfo = result.friendInfo;
        });
      }
      await _loadUserAndRelations();
      _showMessage('好友添加成功');
    });
  }

  Future<void> _deleteFriend() async {
    if (!_hasFriendOnSelfSide) return;
    var selectedType = ZIMFriendDeleteType.single;
    final deleteType = await showDialog<ZIMFriendDeleteType>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('删除好友'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioListTile<ZIMFriendDeleteType>(
                        value: ZIMFriendDeleteType.single,
                        groupValue: selectedType,
                        title: const Text('单向删除'),
                        subtitle: const Text('仅从我的好友列表中删除对方'),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedType = value);
                          }
                        },
                      ),
                      RadioListTile<ZIMFriendDeleteType>(
                        value: ZIMFriendDeleteType.both,
                        groupValue: selectedType,
                        title: const Text('双向删除'),
                        subtitle: const Text('同时解除双方的好友关系'),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedType = value);
                          }
                        },
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('取消'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed:
                          () => Navigator.pop(dialogContext, selectedType),
                      child: const Text('删除'),
                    ),
                  ],
                ),
          ),
    );
    if (deleteType == null) return;
    await _runAction(() async {
      await _friendService.deleteFriend(userID: _peerUserID, type: deleteType);
      await _loadUserAndRelations();
      _showMessage(
        deleteType == ZIMFriendDeleteType.both ? '已双向删除好友' : '已单向删除好友',
      );
    });
  }

  Future<void> _setMessageDestructDuration() async {
    final duration = await showDialog<int>(
      context: context,
      builder:
          (dialogContext) => SimpleDialog(
            title: const Text('消息定时销毁'),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  '新发送的消息将在设定时长后自动销毁，该设置会同步给对方。',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
              for (final option in _destructDurationOptions)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(dialogContext, option),
                  child: Row(
                    children: [
                      Icon(
                        option == 0
                            ? Icons.timer_off_outlined
                            : Icons.timer_outlined,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          option == 0
                              ? '关闭'
                              : formatMessageDestructDuration(option),
                        ),
                      ),
                      if (option == _messageDestructDuration)
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    ],
                  ),
                ),
            ],
          ),
    );
    if (duration == null || duration == _messageDestructDuration) return;

    await _runAction(() async {
      await _conversationService.setConversationMessageDestructDuration(
        duration: duration,
        conversationID: widget.conversation.conversationID,
        conversationType: widget.conversation.conversationType,
      );
      if (mounted) {
        setState(() => _messageDestructDuration = duration);
      }
      _showMessage(
        duration == 0
            ? '已关闭消息定时销毁'
            : '消息将在 ${formatMessageDestructDuration(duration)} 后自动销毁',
      );
    });
  }

  Future<void> _editFriendAlias() async {
    final friendInfo = _friendInfo;
    if (friendInfo == null) return;
    final controller = TextEditingController(text: friendInfo.friendAlias);
    final alias = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('设置好友备注'),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 256,
              decoration: const InputDecoration(
                labelText: '好友备注',
                hintText: '留空可清除备注',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed:
                    () => Navigator.pop(dialogContext, controller.text.trim()),
                child: const Text('保存'),
              ),
            ],
          ),
    );
    controller.dispose();
    if (alias == null || alias == friendInfo.friendAlias) return;
    await _runAction(() async {
      final updated = await _friendService.updateFriendAlias(
        userID: _peerUserID,
        friendAlias: alias,
      );
      _applyFriendInfo(updated);
      _showMessage('好友备注已更新');
    });
  }

  Future<void> _editFriendAttributes() async {
    final friendInfo = _friendInfo;
    if (friendInfo == null) return;
    final controllers = {
      for (var index = 0; index < 5; index++)
        'k$index': TextEditingController(
          text: friendInfo.friendAttributes['k$index'] ?? '',
        ),
    };
    final shouldSave = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('设置好友属性'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '最多 5 个属性，key 固定为 k0 至 k4。',
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                    for (final entry in controllers.entries)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextField(
                          controller: entry.value,
                          decoration: InputDecoration(labelText: entry.key),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('保存'),
              ),
            ],
          ),
    );
    if (shouldSave != true) {
      for (final controller in controllers.values) {
        controller.dispose();
      }
      return;
    }
    final attributes = {
      for (final entry in controllers.entries)
        if (entry.value.text.isNotEmpty ||
            friendInfo.friendAttributes.containsKey(entry.key))
          entry.key: entry.value.text,
    };
    for (final controller in controllers.values) {
      controller.dispose();
    }
    if (_mapsEqual(attributes, friendInfo.friendAttributes)) return;
    await _runAction(() async {
      final updated = await _friendService.updateFriendAttributes(
        userID: _peerUserID,
        friendAttributes: attributes,
      );
      _applyFriendInfo(updated);
      _showMessage('好友属性已更新');
    });
  }

  void _applyFriendInfo(ZIMFriendInfo friendInfo) {
    if (!mounted) return;
    setState(() {
      _friendInfo = friendInfo;
      _userInfo = friendInfo;
    });
  }

  Future<void> _sendFriendApplication() async {
    final wording = await _askWording('发送好友申请', '请输入申请说明（选填）');
    if (wording == null) return;
    await _runAction(() async {
      await ZIM.getInstance()!.sendFriendApplication(
        _peerUserID,
        ZIMFriendApplicationSendConfig(wording: wording),
      );
      if (mounted) setState(() => _applicationSent = true);
      _showMessage('好友申请已发送');
    });
  }

  Future<String?> _askWording(String title, String hint) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 256,
              decoration: InputDecoration(hintText: hint),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed:
                    () => Navigator.pop(dialogContext, controller.text.trim()),
                child: const Text('确认'),
              ),
            ],
          ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _runAction(Future<void> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await action();
    } catch (error) {
      _showMessage('操作失败：$error');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _throwIfUserOperationFailed(List<ZIMErrorUserInfo> errors) {
    if (errors.isEmpty) return;
    final error = errors.first;
    throw StateError('${error.userID} 操作失败，错误码：${error.reason}');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _mapsEqual(Map<String, String> left, Map<String, String> right) {
    if (left.length != right.length) return false;
    return left.entries.every((entry) => right[entry.key] == entry.value);
  }
}
