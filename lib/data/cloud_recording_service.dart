import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// يستدعي دالة الخادم التي توقّع طلبات التسجيل السحابي عبر Server Secret.
/// لا يُخزَّن Server Secret في التطبيق إطلاقاً.
class CloudRecordingService {
  CloudRecordingService._();

  static const String _urlDefine = String.fromEnvironment(
    'CLOUD_RECORDING_URL',
  );
  static const String _keyDefine = String.fromEnvironment(
    'CLOUD_RECORDING_KEY',
  );
  static const String _anonDefine = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String? debugUrlOverride;
  static String? debugKeyOverride;
  static String? debugAnonKeyOverride;

  static final Map<String, String> _tasks = {};

  static String get endpoint => debugUrlOverride ?? _urlDefine;
  static String get appKey => debugKeyOverride ?? _keyDefine;
  static String get anonKey => debugAnonKeyOverride ?? _anonDefine;

  static bool get isEnabled => endpoint.isNotEmpty && appKey.isNotEmpty;

  static Future<Map<String, dynamic>?> _post(Map<String, dynamic> body) async {
    if (!isEnabled) return null;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client
          .postUrl(Uri.parse(endpoint))
          .timeout(const Duration(seconds: 8));
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('x-app-key', appKey);
      if (anonKey.isNotEmpty) {
        request.headers.set('apikey', anonKey);
        request.headers.set('Authorization', 'Bearer $anonKey');
      }
      request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final text = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return {'ok': false, 'code': response.statusCode, 'message': text};
      }
      final decoded = jsonDecode(text);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static Future<String?> startForRoom({
    required String roomId,
    String? clientTaskId,
  }) async {
    if (_tasks.containsKey(roomId)) return _tasks[roomId];
    final result = await _post({
      'action': 'start',
      'roomId': roomId,
      'clientTaskId': ?clientTaskId,
    });
    if (result == null || result['ok'] != true) return null;
    final taskId = result['taskId']?.toString();
    if (taskId != null && taskId.isNotEmpty) {
      _tasks[roomId] = taskId;
    }
    return taskId;
  }

  static Future<bool> stopForRoom(String roomId) async {
    final taskId = _tasks.remove(roomId);
    if (taskId == null) return false;
    final result = await _post({'action': 'stop', 'taskId': taskId});
    return result != null && result['ok'] == true;
  }

  static void resetForTesting() => _tasks.clear();
}
