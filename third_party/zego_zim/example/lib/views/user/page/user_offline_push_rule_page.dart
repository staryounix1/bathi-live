import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/modules/user_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';

/// 离线推送规则设置页（功能测试用）。
///
/// 语义要点（与 SDK 口径一致）：
/// - updateUserOfflinePushRule 为全量覆盖：页面保持「查回 → 改 → 整份提交」，
///   platform 列表沿用最近一次查询结果，避免提交时清掉既有平台规则；
/// - repeatMode 对外仅 unknown/none/daily/custom 四值，unknown（不设置）与 none
///   都等价仅当日一次；onceEndTimestamp 只读，展示 none 模式服务端记录的结束时刻；
/// - timeZoneID 为 IANA 时区名纯透传：空串 = 未指定（服务端按 UTC 计算窗口），
///   需按当地时区生效时显式填入如 Asia/Shanghai（服务端校验合法性，含 DST）。
class UserOfflinePushRulePage extends ConsumerStatefulWidget {
  const UserOfflinePushRulePage({Key? key}) : super(key: key);

  @override
  ConsumerState<UserOfflinePushRulePage> createState() =>
      _UserOfflinePushRulePageState();
}

class _UserOfflinePushRulePageState
    extends ConsumerState<UserOfflinePushRulePage> {
  IUserService? _userService;

  /// 最近一次查询到的平台规则（提交时沿用，防止全量覆盖清掉平台列表）
  List<ZIMPlatformType> _onlinePlatforms = [];
  List<ZIMPlatformType> _notToReceivePlatforms = [];

  bool _offlinePushEnabled = true;
  bool _messageOfflinePushEnabled = true;
  bool _callOfflinePushEnabled = true;

  bool _dndEnabled = false;
  int _startHour = 22;
  int _startMinute = 0;
  int _endHour = 8;
  int _endMinute = 0;
  ZIMUserOfflinePushDoNotDisturbRepeatMode _repeatMode =
      ZIMUserOfflinePushDoNotDisturbRepeatMode.unknown;
  final List<bool> _customDays = List.filled(7, false); // bit0=周一 … bit6=周日
  final TextEditingController _tzController = TextEditingController();

  /// 只读回显
  int _onceEndTimestamp = 0;
  bool _hasQueried = false;

  final List<String> _logs = [];

  static const _weekdayLabels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

  static const _repeatModeEntries = {
    ZIMUserOfflinePushDoNotDisturbRepeatMode.unknown: '不设置（等价仅当日一次）',
    ZIMUserOfflinePushDoNotDisturbRepeatMode.none: '不重复（仅当日一次）',
    ZIMUserOfflinePushDoNotDisturbRepeatMode.daily: '每天',
    ZIMUserOfflinePushDoNotDisturbRepeatMode.custom: '自定义（位掩码）',
  };

  /// 协议值（unknown=-1 / none=1 / daily=2 / custom=3），用于日志展示；extension 未随包导出
  static const _repeatModeValues = {
    ZIMUserOfflinePushDoNotDisturbRepeatMode.unknown: -1,
    ZIMUserOfflinePushDoNotDisturbRepeatMode.none: 1,
    ZIMUserOfflinePushDoNotDisturbRepeatMode.daily: 2,
    ZIMUserOfflinePushDoNotDisturbRepeatMode.custom: 3,
  };

  @override
  void initState() {
    super.initState();
    final service = ref.read(ZIMSDKServiceProvider).getUserService();
    _userService = service;
    service.addUserRuleUpdatedListener(_onUserRuleUpdated);
    WidgetsBinding.instance.addPostFrameCallback((_) => _query());
  }

  @override
  void dispose() {
    _userService?.removeUserRuleUpdatedListener(_onUserRuleUpdated);
    _tzController.dispose();
    super.dispose();
  }

  void _log(String message) {
    setState(() {
      _logs.insert(
        0,
        '${TimeOfDay.now().format(context)} $message',
      );
      if (_logs.length > 30) _logs.removeLast();
    });
  }

  void _onUserRuleUpdated(ZIMUserRule userRule) {
    final rule = userRule.offlinePushRule;
    _log(
      '[事件] onUserRuleUpdated：开关 '
      '${rule.offlinePushEnabled}/${rule.messageOfflinePushEnabled}/${rule.callOfflinePushEnabled}，'
      'DND ${rule.doNotDisturbRule.enabled} '
      '${rule.doNotDisturbRule.startHour}:${rule.doNotDisturbRule.startMinute}'
      '-${rule.doNotDisturbRule.endHour}:${rule.doNotDisturbRule.endMinute}，'
      'repeat=${_repeatModeValues[rule.doNotDisturbRule.repeatMode]}，'
      'mask=${rule.doNotDisturbRule.customRepeatDays}，'
      'onceEnd=${rule.doNotDisturbRule.onceEndTimestamp}，'
      'tzID=${rule.doNotDisturbRule.timeZoneID.isEmpty ? '(空=UTC)' : rule.doNotDisturbRule.timeZoneID}',
    );
  }

  Future<void> _query() async {
    try {
      final rule = await _userService!.queryOfflinePushRule();
      setState(() {
        _hasQueried = true;
        _onlinePlatforms = List.of(rule.onlinePlatforms);
        _notToReceivePlatforms = List.of(rule.notToReceiveOfflinePushPlatforms);
        _offlinePushEnabled = rule.offlinePushEnabled;
        _messageOfflinePushEnabled = rule.messageOfflinePushEnabled;
        _callOfflinePushEnabled = rule.callOfflinePushEnabled;
        final dnd = rule.doNotDisturbRule;
        _dndEnabled = dnd.enabled;
        _startHour = dnd.startHour;
        _startMinute = dnd.startMinute;
        _endHour = dnd.endHour;
        _endMinute = dnd.endMinute;
        _repeatMode = dnd.repeatMode;
        for (var i = 0; i < 7; i++) {
          _customDays[i] = (dnd.customRepeatDays & (1 << i)) != 0;
        }
        _tzController.text = dnd.timeZoneID;
        _onceEndTimestamp = dnd.onceEndTimestamp;
      });
      _log('[查询] 回读成功（平台列表已缓存，提交时沿用）');
      APIErrorDialog.handleAPICallSuccess();
    } catch (e) {
      _log('[查询] 失败：$e');
      APIErrorDialog.handleAPICallFailed(e);
    }
  }

  Future<void> _submit() async {
    final tzID = _tzController.text.trim();
    if (tzID.contains(' ')) {
      _log('[提交] 时区名不能包含空格');
      APIErrorDialog.handleAPICallFailed(
        Exception('timeZoneID 不能包含空格'),
      );
      return;
    }
    var customRepeatDays = 0;
    for (var i = 0; i < 7; i++) {
      if (_customDays[i]) customRepeatDays |= (1 << i);
    }
    final rule = ZIMUserOfflinePushRule()
      ..onlinePlatforms = _onlinePlatforms
      ..notToReceiveOfflinePushPlatforms = _notToReceivePlatforms
      ..offlinePushEnabled = _offlinePushEnabled
      ..messageOfflinePushEnabled = _messageOfflinePushEnabled
      ..callOfflinePushEnabled = _callOfflinePushEnabled
      ..doNotDisturbRule.enabled = _dndEnabled
      ..doNotDisturbRule.startHour = _startHour
      ..doNotDisturbRule.startMinute = _startMinute
      ..doNotDisturbRule.endHour = _endHour
      ..doNotDisturbRule.endMinute = _endMinute
      ..doNotDisturbRule.repeatMode = _repeatMode
      ..doNotDisturbRule.customRepeatDays = customRepeatDays
      ..doNotDisturbRule.onceEndTimestamp = 0 // 只读字段，传入被忽略
      ..doNotDisturbRule.timeZoneID = tzID;
    try {
      final echoed = await _userService!.updateUserOfflinePushRule(rule: rule);
      _log(
        '[提交] 成功：回显 repeat=${_repeatModeValues[echoed.doNotDisturbRule.repeatMode]}，'
        'onceEnd=${echoed.doNotDisturbRule.onceEndTimestamp}，'
        'tzID=${echoed.doNotDisturbRule.timeZoneID.isEmpty ? '(空=UTC)' : echoed.doNotDisturbRule.timeZoneID}',
      );
      APIErrorDialog.handleAPICallSuccess();
      await _query();
    } catch (e) {
      _log('[提交] 失败：$e');
      APIErrorDialog.handleAPICallFailed(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('离线推送规则')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildSection('推送开关'),
          SwitchListTile(
            title: const Text('offlinePushEnabled 总开关'),
            value: _offlinePushEnabled,
            onChanged: (v) => setState(() => _offlinePushEnabled = v),
          ),
          SwitchListTile(
            title: const Text('messageOfflinePushEnabled 消息类'),
            value: _messageOfflinePushEnabled,
            onChanged: (v) => setState(() => _messageOfflinePushEnabled = v),
          ),
          SwitchListTile(
            title: const Text('callOfflinePushEnabled 来电类'),
            value: _callOfflinePushEnabled,
            onChanged: (v) => setState(() => _callOfflinePushEnabled = v),
          ),
          _buildSection('免打扰时段'),
          SwitchListTile(
            title: const Text('doNotDisturbRule.enabled'),
            value: _dndEnabled,
            onChanged: (v) => setState(() => _dndEnabled = v),
          ),
          ListTile(
            title: const Text('开始时间'),
            trailing: _buildTimePicker(
              _startHour,
              _startMinute,
              (h, m) => setState(() {
                _startHour = h;
                _startMinute = m;
              }),
            ),
          ),
          ListTile(
            title: const Text('结束时间（早于开始 = 跨零点）'),
            trailing: _buildTimePicker(
              _endHour,
              _endMinute,
              (h, m) => setState(() {
                _endHour = h;
                _endMinute = m;
              }),
            ),
          ),
          ListTile(
            title: const Text('repeatMode'),
            trailing: DropdownButton<
              ZIMUserOfflinePushDoNotDisturbRepeatMode
            >(
              value: _repeatMode,
              items: _repeatModeEntries.entries
                  .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  )
                  .toList(),
              onChanged: (v) =>
                  setState(() => _repeatMode = v ?? _repeatMode),
            ),
          ),
          if (_repeatMode == ZIMUserOfflinePushDoNotDisturbRepeatMode.custom)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 4,
                children: [
                  for (var i = 0; i < 7; i++)
                    FilterChip(
                      label: Text(_weekdayLabels[i]),
                      selected: _customDays[i],
                      onSelected: (v) =>
                          setState(() => _customDays[i] = v),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _tzController,
              decoration: const InputDecoration(
                labelText: 'timeZoneID（IANA 时区名）',
                helperText: '纯透传：空=未指定（服务端按 UTC 计算）；东八区填 Asia/Shanghai；非法名服务端报错',
              ),
            ),
          ),
          ListTile(
            title: const Text('onceEndTimestamp（只读）'),
            subtitle: Text(
              _onceEndTimestamp == 0
                  ? '未记录（0）'
                  : '$_onceEndTimestamp（none 模式服务端记录的时段结束时刻，Unix 秒）',
            ),
          ),
          _buildSection('操作'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _query,
                    child: const Text('查询回读'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('整份提交'),
                  ),
                ),
              ],
            ),
          ),
          if (!_hasQueried)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '提示：接口为全量覆盖语义。提交沿用最近一次查询缓存的平台列表'
                '（onlinePlatforms / notToReceiveOfflinePushPlatforms）。',
                style: TextStyle(color: Colors.orange, fontSize: 12),
              ),
            ),
          _buildSection('日志（含 onUserRuleUpdated 多端同步）'),
          for (final log in _logs)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Text(log, style: const TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _buildSection(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );

  Widget _buildTimePicker(
    int hour,
    int minute,
    void Function(int hour, int minute) onChanged,
  ) => TextButton(
    onPressed: () async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: hour, minute: minute),
      );
      if (picked != null) onChanged(picked.hour, picked.minute);
    },
    child: Text(
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );
}
