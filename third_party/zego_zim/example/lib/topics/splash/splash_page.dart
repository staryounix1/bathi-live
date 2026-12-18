import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zpns/zego_zpns.dart';
import 'package:zego_zim_example/key_center/key_center.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/services/ios_zimlog_server.dart';
import 'package:zego_zim_example/topics/login/login_page.dart';
import 'package:zego_zim_example/topics/menu/items/conver_list.dart';
import 'package:zego_zim_example/topics/menu/menu_page.dart';
import 'package:zego_zim_example/views/call/call_invitation_ui.dart';

import '../../key_center/04_token_plugin/04_token_plugin.dart';

class SplashPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _myState();
}

class _myState extends State<SplashPage> {
  Timer? _countTimer;
  int _countDown = 1;
  bool isResetZIM = false;
  @override
  void initState() {
    super.initState();
    _startCountDown();
  }

  //倒计时
  void _startCountDown() async {
    ZIMAppConfig appConfig = ZIMAppConfig();
    appConfig.appID = KeyCenter.appID;
    appConfig.appSign = KeyCenter.appSign;

    if(Platform.isMacOS) {
      // 将 SDK 日志/缓存输出到桌面，便于调试查看；
      // 多开实例通过 ZIM_INSTANCE 环境变量隔离目录（如 ZIM_INSTANCE=2 -> ZIMLogs_2）
      final home = Platform.environment['HOME'] ?? '';
      final instance = Platform.environment['ZIM_INSTANCE'] ?? '';
      final suffix = instance.isEmpty ? '' : '_$instance';
      final logPath = '$home/Desktop/ZIMLogs$suffix';
      Directory(logPath).createSync(recursive: true);

      ZIM.setLogConfig(ZIMLogConfig(logPath: logPath));

      final cachePath = '$home/Desktop/ZIMCaches$suffix';
      Directory(cachePath).createSync(recursive: true);
      ZIM.setCacheConfig(ZIMCacheConfig(cachePath: cachePath));
    }

    if (Platform.isIOS) {
      // SDK 日志固定写到 Documents/zim_logs，并启动本机回环 HTTP 服务，
      // 供 mac 侧 iproxy USB 隧道实时拉取（zimlog_web.py 展示）
      final docs = await getApplicationDocumentsDirectory();
      final logDir = '${docs.path}/zim_logs';
      Directory(logDir).createSync(recursive: true);
      ZIM.setLogConfig(ZIMLogConfig(logPath: logDir));
      IosZimlogServer.start(logDir);
    }

    // 切换 IM-alpha 环境（内部高级配置键，须在 create 前生效）；
    // 鉴权保持 appSign 方式（2.3.0+ 默认），appID/AppSign 见 key_center
    ZIM.setAdvancedConfig('agent_env', 'alpha');

    ZIM zim = ZIM.create(appConfig)!;

    // 呼叫邀请事件回调（来电弹窗），来电仅登录后触发
    CallInvitationUI.register();

    if (Platform.isIOS) {
      // ZPNs 离线推送（iOS）：通知权限仅首次调用生效；证书为 development 签名，
      // 故 iOSEnvironment 显式 Development。PushID 与 ZIM 用户的绑定由 SDK 内部完成。
      ZPNsEventHandler.onRegistered = (registerMessage) {
        log('[ZPNs] onRegistered: code=${registerMessage.errorCode}, '
            'msg=${registerMessage.errorMessage}, pushID=${registerMessage.pushID}');
      };
      ZPNs.getInstance().applyNotificationPermission();
      ZPNs.getInstance()
          .registerPush(
        iOSEnvironment: ZPNsIOSEnvironment.Development,
        iOSNotificationArrivedConfig: ZPNsIOSNotificationArrivedConfig()
          ..isPresentBadge = true
          ..isPresentSound = true
          ..isPresentAlert = true,
      )
          .catchError((onError) {
        log('[ZPNs] registerPush failed: $onError');
      });
    }

    log('create');
    final prefs = await SharedPreferences.getInstance();
    String? userID = prefs.getString('userID');
    String? userName = prefs.getString('userName');

    // 探针覆盖：设置 ZIM_SENDER（或 ZIM_SEND_TO）时强制用探针账号登录
    // （不读写本机存储，规避 bundle id 变更后 prefs 为空导致无自动登录的问题；
    // 仅设 ZIM_SENDER 不设 ZIM_SEND_TO 时只登录不发探针消息）
    final bool probeLogin = Platform.isMacOS &&
        (Platform.environment['ZIM_SEND_TO'] != null ||
            Platform.environment['ZIM_SENDER'] != null);
    if (probeLogin) {
      userID = Platform.environment['ZIM_SENDER'] ?? 'probe_sender_01';
      userName = 'probe_sender';
    }
    _countTimer = Timer.periodic(
      const Duration(seconds: 10), //刷新频率
      (timer) async {
        if (_countDown < 1) {
          _countTimer?.cancel();
          _countTimer = null;

          if (userID != null && userID != '' && isResetZIM == false) {
            ZIM.getInstance()!.destroy();
            log('destory');
            ZIM.create(appConfig);
            log('create');
            isResetZIM = true;
          }
          Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(
                milliseconds: 1000,
              ), //动画时间为500毫秒
              pageBuilder: (
                BuildContext context,
                Animation animation,
                Animation secondaryAnimation,
              ) {
                return FadeTransition(
                  //使用渐隐渐入过渡,
                  opacity: animation as Animation<double>,
                  child: LoginPage(), //路由B
                );
              },
            ),
            (route) => false,
          );
        } else {
          _countDown -= 1;
        }
      },
    );
    if (userID != null && userID != '') {
      //String token = await TokenPlugin.makeToken(userID);
      ZIMLoginConfig config = ZIMLoginConfig();
      if (userName != null) {
        config.userName = userName;
      }
      log('login');
      try {
        //String token = await TokenPlugin.makeToken(userID);
        //config.token = token;

        await ZIM.getInstance()!.login(userID, config);
        final selfUserInfo =
            await ZIMSDKService().getUserService().querySelfUserInfo();
        log('success');

        // macOS 探针：ZIM_APPLY_PROBE=1 时登录后自动调两个申请表查询接口，
        // 验证「服务端优先 → 合并入库 → 本地分页返回」链路（结果只打日志）。
        // ZIM_APPLY_PROBE_GROUP 可指定真实群 ID 走完整服务端链路；不设时用
        // 占位群 ID，预期返回「群不存在」错误码——错误码能回来同样证明全链路通。
        if (Platform.isMacOS && Platform.environment['ZIM_APPLY_PROBE'] == '1') {
          Future(() async {
            const tag = '[ApplyProbe]';
            try {
              final selfRet = await ZIMSDKService()
                  .getGroupService()
                  .querySelfGroupApplicationList(count: 20);
              log('$tag self list: ${selfRet.item1.length} 条, '
                  'nextFlag=${selfRet.item2}');
              for (final app in selfRet.item1.take(10)) {
                log('$tag   - ${app.groupInfo.groupID} '
                    '${app.type.name}/${app.state.name} '
                    '${app.applyUser.userID} "${app.wording}"');
              }
            } catch (e) {
              log('$tag self list failed: $e');
            }
            final groupId =
                Platform.environment['ZIM_APPLY_PROBE_GROUP'] ?? 'probe_group_invalid';
            try {
              final ret = await ZIMSDKService()
                  .getGroupService()
                  .queryGroupApplicationListByGroupID(
                      groupID: groupId, count: 20);
              log('$tag group($groupId) list: ${ret.item1.length} 条, '
                  'nextFlag=${ret.item2}');
              for (final app in ret.item1.take(10)) {
                log('$tag   - ${app.groupInfo.groupID} '
                    '${app.type.name}/${app.state.name} '
                    '${app.applyUser.userID} "${app.wording}"');
              }
            } catch (e) {
              log('$tag group($groupId) list failed (占位群 ID 预期报错): $e');
            }
          });
        }

        // macOS 探针：ZIM_SEND_TO 指定目标则登录后自动发一条带离线推送配置的消息，
        // 重新启动 app 可再发一条（验证离线推送时用）
        final sendTo = Platform.environment['ZIM_SEND_TO'];
        if (Platform.isMacOS && sendTo != null && sendTo.isNotEmpty) {
          final message = ZIMTextMessage(
              message: 'offline push probe ${DateTime.now().toIso8601String()}');
          final sendConfig = ZIMMessageSendConfig()
            ..pushConfig = (ZIMPushConfig()
              ..title = 'ZIM 离线推送测试'
              ..content = 'probe message for offline push');
          ZIM.getInstance()!
              .sendMessage(message, sendTo, ZIMConversationType.peer, sendConfig)
              .then((ret) async {
            log('[Probe] sent to $sendTo: msgID=${ret.message.messageID}, '
                'sentStatus=${ret.message.sentStatus}');

            // 撤回推送探针：ZIM_REVOKE_PROBE=1 时发完 3s 自动撤回，验证
            // revoke 链路 pushConfig 是否最终产生离线推送
            if (Platform.environment['ZIM_REVOKE_PROBE'] == '1') {
              await Future.delayed(const Duration(seconds: 3));
              final revokeConfig = ZIMMessageRevokeConfig()
                ..pushConfig = (ZIMPushConfig()
                  ..title = 'ZIM 撤回推送测试'
                  ..content = '对方撤回了一条消息');
              try {
                await ZIM.getInstance()!
                    .revokeMessage(ret.message, revokeConfig);
                log('[Probe] revoked msgID=${ret.message.messageID} with pushConfig');
              } catch (e) {
                log('[Probe] revoke failed: $e');
              }
            }
          }).catchError((e) {
            log('[Probe] send to $sendTo failed: $e');
          });
        }
        _countTimer?.cancel();
        _countTimer = null;
        await prefs.setString('userName', selfUserInfo.userName);
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 1000), //动画时间为500毫秒
            pageBuilder: (
              BuildContext context,
              Animation animation,
              Animation secondaryAnimation,
            ) {
              return FadeTransition(
                //使用渐隐渐入过渡,
                opacity: animation as Animation<double>,
                child: MenuPage(), //路由B
              );
            },
          ),
          (route) => false,
        );
      } on PlatformException catch (onError) {
        _countTimer?.cancel();
        _countTimer = null;
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 1000), //动画时间为500毫秒
            pageBuilder: (
              BuildContext context,
              Animation animation,
              Animation secondaryAnimation,
            ) {
              return FadeTransition(
                //使用渐隐渐入过渡,
                opacity: animation as Animation<double>,
                child: LoginPage(), //路由B
              );
            },
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _countTimer?.cancel();
    _countDown = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.asset('lib/images/liaotian.png', width: 100, height: 100),
              const SizedBox(width: 30),
              const Text(
                'ZEGO IM',
                textScaleFactor: 1.8,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
