import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/message/typing_command_model.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

/// 每个 TypingCommandModel 表示一个正在输入的用户
final commandMessageListProvider = StateNotifierProvider.autoDispose.family<
  CommandMessageListViewModel,
  List<TypingCommandModel>,
  ConversationKey
>((ref, key) => CommandMessageListViewModel(ref, key));

class CommandMessageListViewModel
    extends StateNotifier<List<TypingCommandModel>> {
  final Ref ref;
  final ConversationKey conversationKey;
  late final IMessageService _messageService;
  Timer? _timer;

  CommandMessageListViewModel(this.ref, this.conversationKey) : super([]) {
    _messageService = ref.read(ZIMSDKServiceProvider).getMessageService();
    _messageService.addMessageReceivedListener(_onMessageReceived);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _messageService.removeMessageReceivedListener(_onMessageReceived);
    super.dispose();
    print('[VM dispose] CommandMessageListViewModel dispose.');
  }

  void addTypingUser({
    required String fromUserID,
    required String displayName,
    required String conversationID,
    required ZIMConversationType conversationType,
    int durationSec = 5,
  }) {
    final expiredTime =
        DateTime.now().millisecondsSinceEpoch + durationSec * 1000;

    // 已存在则更新过期时间
    final existingIndex = state.indexWhere((e) => e.fromUserID == fromUserID);
    if (existingIndex != -1) {
      final updated = [...state];
      updated[existingIndex] = TypingCommandModel(
        fromUserID: fromUserID,
        conversationID: conversationID,
        conversationType: conversationType,
        displayName: displayName,
        expiredTime: expiredTime,
      );
      state = updated;
    } else {
      // 最多保留 5 个
      final newList = [
        ...state,
        TypingCommandModel(
          fromUserID: fromUserID,
          conversationID: conversationID,
          conversationType: conversationType,
          displayName: displayName,
          expiredTime: expiredTime,
        ),
      ];
      if (newList.length > 5) newList.removeAt(0);
      state = newList;
    }

    _ensureTimer();
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final filtered = state.where((e) => e.expiredTime > now).toList();
      if (filtered.length != state.length) {
        state = filtered;
      }

      if (state.isEmpty) {
        _timer?.cancel();
        _timer = null;
      }
    });
  }

  void _onMessageReceived(
    List<MessageModel> messageList,
    String conversationID,
    ZIMConversationType conversationType,
    bool isOfflineMessage,
  ) {
    print(
      '[TypingSignal][RECV][event] '
      'conversationID=$conversationID, conversationType=$conversationType, '
      'expectedConversationID=${conversationKey.item1}, '
      'expectedConversationType=${conversationKey.item2}, '
      'isOffline=$isOfflineMessage, messageCount=${messageList.length}',
    );
    if (conversationID != conversationKey.item1 ||
        conversationType != conversationKey.item2) {
      print(
        '[TypingSignal][RECV][drop] event conversation does not match '
        'the current CommandMessageListViewModel',
      );
      return;
    }
    // 正在输入属于实时瞬时状态，离线补投的 command 不应恢复成正在输入。
    if (isOfflineMessage) {
      print('[TypingSignal][RECV][drop] offline typing signal');
      return;
    }
    //print('[DEMO] onMessageReceived2. messageList size: ${messageList.length}');

    for (final msg in messageList) {
      //print('[DEMO] handle msg type: ${msg.type}');
      // 我们只处理 ZIMCommandMessage
      if (msg.zimMessage is ZIMCommandMessage) {
        final cmdMsg = msg.zimMessage as ZIMCommandMessage;
        try {
          final jsonStr = utf8.decode(cmdMsg.message);
          final data = jsonDecode(jsonStr);
          print(
            '[TypingSignal][RECV][raw] bytes=${cmdMsg.message.length}, '
            'payload=$jsonStr',
          );
          // 协议安全校验
          if (data is! Map<String, dynamic>) {
            print(
              '[TypingSignal][RECV][drop] payload is not a JSON object: '
              '${data.runtimeType}',
            );
            continue;
          }
          _printTypingProtocolFields(data);
          if (data['cmd'] != 'typing') {
            print(
              '[TypingSignal][RECV][drop] cmd is not typing: ${data['cmd']}',
            );
            continue;
          }

          final action = data['action'] as int? ?? -1;
          final fromUserID = data['sender_id'] as String? ?? '';
          final displayName = data['display_name'] as String? ?? fromUserID;
          final expireSec = (data['expire_sec'] as num?)?.toInt() ?? 5;

          if (action < 0 || fromUserID.isEmpty || displayName.isEmpty) {
            print(
              '[TypingSignal][RECV][drop] invalid required field: '
              'action=$action, senderID=$fromUserID, '
              'displayName=$displayName',
            );
            continue;
          }

          if (action == 0) {
            print(
              '[TypingSignal][RECV][accepted] typing started: '
              'senderID=$fromUserID, conversationID=$conversationID, '
              'expireSec=$expireSec',
            );
            addTypingUser(
              fromUserID: fromUserID,
              displayName: displayName,
              // 会话信息以 onMessageReceived 回调为准，不信任 command payload。
              conversationID: conversationID,
              conversationType: conversationType,
              durationSec: expireSec,
            );
          } else if (action == 1) {
            print(
              '[TypingSignal][RECV][accepted] typing ended: '
              'senderID=$fromUserID, conversationID=$conversationID',
            );
            // 移除该用户的 typing 状态
            final updated =
                state.where((e) => e.fromUserID != fromUserID).toList();
            state = updated;
          }
        } catch (e, st) {
          print('⚠️ [TypingCommand] parse error: $e\n$st');
        }
      }
    }
  }

  void _printTypingProtocolFields(Map<String, dynamic> data) {
    const fields = ['cmd', 'action', 'sender_id', 'display_name', 'expire_sec'];
    for (final field in fields) {
      final exists = data.containsKey(field);
      final value = exists ? data[field] : '<missing>';
      final valueType = exists ? value.runtimeType : 'missing';
      print(
        '[TypingSignal][RECV][field] '
        '$field=$value (type=$valueType)',
      );
    }
  }
}
