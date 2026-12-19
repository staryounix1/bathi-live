import 'dart:convert';
import 'dart:io';

import 'package:bathi_live/data/cloud_recording_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late List<Map<String, dynamic>> received;
  late List<String?> appKeys;

  setUp(() async {
    CloudRecordingService.resetForTesting();
    received = [];
    appKeys = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      received.add(jsonDecode(body) as Map<String, dynamic>);
      appKeys.add(request.headers.value('x-app-key'));
      request.response.headers.contentType = ContentType.json;
      if (jsonDecode(body)['action'] == 'start') {
        request.response.write(
          jsonEncode({'ok': true, 'taskId': 'task_123'}),
        );
      } else {
        request.response.write(jsonEncode({'ok': true}));
      }
      await request.response.close();
    });
    CloudRecordingService.debugUrlOverride =
        'http://127.0.0.1:${server.port}/zego-recording';
    CloudRecordingService.debugKeyOverride = 'test-shared-key';
    CloudRecordingService.debugAnonKeyOverride = '';
  });

  tearDown(() async {
    CloudRecordingService.resetForTesting();
    CloudRecordingService.debugUrlOverride = null;
    CloudRecordingService.debugKeyOverride = null;
    CloudRecordingService.debugAnonKeyOverride = null;
    await server.close(force: true);
  });

  test('يبدأ التسجيل السحابي للغرفة ثم يوقفه بنفس رقم المهمة', () async {
    final taskId = await CloudRecordingService.startForRoom(roomId: 'room9');
    expect(taskId, 'task_123');
    expect(received.first['action'], 'start');
    expect(received.first['roomId'], 'room9');
    expect(appKeys.first, 'test-shared-key');

    final stopped = await CloudRecordingService.stopForRoom('room9');
    expect(stopped, isTrue);
    expect(received.last['action'], 'stop');
    expect(received.last['taskId'], 'task_123');
  });

  test('لا يبدأ طلباً مكرراً لنفس الغرفة', () async {
    await CloudRecordingService.startForRoom(roomId: 'room9');
    await CloudRecordingService.startForRoom(roomId: 'room9');
    expect(received.length, 1);
  });
}
