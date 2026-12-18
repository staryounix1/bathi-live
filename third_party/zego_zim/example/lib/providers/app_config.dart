// lib/common/app_config.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zego_zim/zego_zim.dart';

class AppConfig {
  AppConfig._internal();
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;

  static const _keyUserID = 'current_user_id';
  static const _keyAutoConversationReceiptRead =
      'enable_auto_conversation_receipt_read';
  static const _keyMessagePushResourceID = 'message_push_resource_id';
  static const _keyCallPushResourceID = 'call_push_resource_id';
  static const _keyOtherPushResourceID = 'other_push_resource_id';
  String? currentUserID;
  bool enableAutoConversationReceiptRead = false;
  String messagePushResourceID = '';
  String callPushResourceID = '';
  String otherPushResourceID = '';

  /// 初始化（App启动时调用）
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    enableAutoConversationReceiptRead =
        prefs.getBool(_keyAutoConversationReceiptRead) ?? false;
    messagePushResourceID = prefs.getString(_keyMessagePushResourceID) ?? '';
    callPushResourceID = prefs.getString(_keyCallPushResourceID) ?? '';
    otherPushResourceID = prefs.getString(_keyOtherPushResourceID) ?? '';
    //currentUserID = prefs.getString(_keyUserID);
  }

  Future<void> setAutoConversationReceiptRead(bool enabled) async {
    final previousValue = enableAutoConversationReceiptRead;
    enableAutoConversationReceiptRead = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.setBool(
        _keyAutoConversationReceiptRead,
        enabled,
      );
      if (!success) {
        throw StateError('保存一键会话已读配置失败');
      }
    } catch (_) {
      enableAutoConversationReceiptRead = previousValue;
      rethrow;
    }
  }

  /// 设置用户ID并保存
  Future<void> setUserID(String userID) async {
    currentUserID = userID;
    //final prefs = await SharedPreferences.getInstance();
    //await prefs.setString(_keyUserID, userID);
  }

  /// 设置消息推送策略 ID 并保存
  Future<void> setMessagePushResourceID(String resourceID) async {
    final previousValue = messagePushResourceID;
    messagePushResourceID = resourceID;
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.setString(
        _keyMessagePushResourceID,
        resourceID,
      );
      if (!success) {
        throw StateError('保存消息推送策略 ID 失败');
      }
    } catch (_) {
      messagePushResourceID = previousValue;
      rethrow;
    }
  }

  /// 设置呼叫推送策略 ID 并保存
  Future<void> setCallPushResourceID(String resourceID) async {
    final previousValue = callPushResourceID;
    callPushResourceID = resourceID;
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.setString(_keyCallPushResourceID, resourceID);
      if (!success) {
        throw StateError('保存呼叫推送策略 ID 失败');
      }
    } catch (_) {
      callPushResourceID = previousValue;
      rethrow;
    }
  }

  /// 设置其他通知类的推送策略 ID 并保存
  Future<void> setOtherPushResourceID(String resourceID) async {
    final previousValue = otherPushResourceID;
    otherPushResourceID = resourceID;
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.setString(
        _keyOtherPushResourceID,
        resourceID,
      );
      if (!success) {
        throw StateError('保存其他通知类推送策略 ID 失败');
      }
    } catch (_) {
      otherPushResourceID = previousValue;
      rethrow;
    }
  }

  /// sendMessage 时使用的离线推送配置，未设置策略 ID 时返回 null
  ZIMPushConfig? buildMessagePushConfig({String title = '', String content = ''}) {
    if (messagePushResourceID.isEmpty) return null;
    return ZIMPushConfig(
      resourcesID: messagePushResourceID,
      title: title,
      content: content,
    );
  }

  /// callInvite 时使用的离线推送配置，未设置策略 ID 时返回 null
  ZIMPushConfig? buildCallPushConfig() {
    if (callPushResourceID.isEmpty) return null;
    return ZIMPushConfig(resourcesID: callPushResourceID);
  }

  /// group / community application 等其他通知类接口使用的离线推送配置，
  /// 未设置策略 ID 时返回 null
  ZIMPushConfig? buildOtherPushConfig() {
    if (otherPushResourceID.isEmpty) return null;
    return ZIMPushConfig(resourcesID: otherPushResourceID);
  }

  bool get isLoggedIn => currentUserID != null && currentUserID!.isNotEmpty;

  Future<void> clear() async {
    currentUserID = null;
    //final prefs = await SharedPreferences.getInstance();
    //await prefs.remove(_keyUserID);
  }
}
