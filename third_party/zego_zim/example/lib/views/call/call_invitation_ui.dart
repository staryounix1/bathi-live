import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';

import 'package:zego_zim_example/providers/app_navigator.dart';

/// ZIM 呼叫邀请 demo UI。
///
/// 只覆盖邀请信令链路（呼出/来电/接听/拒绝/取消），不含真实通话媒体，
/// 用于验证离线推送：
/// - 发送侧：callInvite 携带 pushConfig（接收方离线时由服务端推送）；
/// - 接收侧：是否真正推送由其免打扰规则里的 callOfflinePushEnabled 决定。
class CallInvitationUI {
  static bool _registered = false;

  /// 当前呼出中的 callID，用于呼出弹窗与用户状态回调联动
  static String? _outgoingCallID;
  static final ValueNotifier<String> _outgoingStatus =
      ValueNotifier<String>('');

  /// 全局注册事件回调（登录后来电才会触发，splash create 后调用一次即可）
  static void register() {
    if (_registered) return;
    _registered = true;

    ZIMEventHandler.onCallInvitationReceived = (zim, info, callID) {
      _showIncoming(callID, info);
    };

    ZIMEventHandler.onCallUserStateChanged = (zim, info, callID) {
      if (callID != _outgoingCallID) return;
      for (final user in info.callUserList) {
        if (user.state == ZIMCallUserState.accepted) {
          _outgoingStatus.value = '${user.userID} 已接听（demo 无真实通话）';
        } else if (user.state == ZIMCallUserState.rejected) {
          _outgoingStatus.value = '${user.userID} 已拒绝';
        }
      }
    };
  }

  /// 从单聊页发起呼叫邀请
  static Future<void> startOutgoing(
    BuildContext context,
    String peerUserID,
    String peerName,
  ) async {
    final config = ZIMCallInviteConfig()
      ..timeout = 60
      ..pushConfig = (ZIMPushConfig()
        ..title = 'ZIM 通话邀请'
        ..content = '$peerName 邀请你进行通话');

    String callID;
    try {
      final ret = await ZIM.getInstance()!.callInvite([peerUserID], config);
      callID = ret.callID;
    } catch (e) {
      _showSnackBar(context, '呼叫邀请发送失败：$e');
      return;
    }

    _outgoingCallID = callID;
    _outgoingStatus.value = '等待对方接受…（超时 60s）';

    final hangUp = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ValueListenableBuilder<String>(
        valueListenable: _outgoingStatus,
        builder: (context, status, _) => AlertDialog(
          title: const Text('呼叫中'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.phone_forwarded, size: 56),
              const SizedBox(height: 12),
              Text('对方：$peerName（$peerUserID）'),
              const SizedBox(height: 8),
              Text(status),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('挂断'),
            ),
          ],
        ),
      ),
    );

    if (hangUp == true) {
      try {
        await ZIM.getInstance()!.callCancel(
          [peerUserID],
          callID,
          ZIMCallCancelConfig()
            ..pushConfig = (ZIMPushConfig()
              ..title = 'ZIM 通话邀请'
              ..content = '对方已取消呼叫'),
        );
      } catch (e) {
        debugPrint('[CallUI] callCancel failed: $e');
      }
    }
    _outgoingCallID = null;
  }

  static bool _incomingShowing = false;

  static void _showIncoming(String callID, ZIMCallInvitationReceivedInfo info) {
    if (_incomingShowing) return;

    final overlayContext = AppNavigator.rootContext;
    _incomingShowing = true;

    showDialog<void>(
      context: overlayContext,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('来电邀请'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.phone_callback, size: 56),
            const SizedBox(height: 12),
            Text('${info.caller} 邀请你进行通话'),
            Text('模式：${info.mode == ZIMCallInvitationMode.general ? '通用' : '高级'}，'
                '超时：${info.timeout}s'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              try {
                await ZIM.getInstance()
                    ?.callReject(callID, ZIMCallRejectConfig());
              } catch (e) {
                debugPrint('[CallUI] callReject failed: $e');
              }
            },
            child: const Text('拒绝'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              try {
                await ZIM.getInstance()
                    ?.callAccept(callID, ZIMCallAcceptConfig());
                if (overlayContext.mounted) {
                  _showSnackBar(
                      overlayContext, '已接听（demo 无真实通话媒体）');
                }
              } catch (e) {
                debugPrint('[CallUI] callAccept failed: $e');
              }
            },
            child: const Text('接听'),
          ),
        ],
      ),
    ).whenComplete(() => _incomingShowing = false);
  }

  static void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }
}
