import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zego_express_engine_for_uikit/zego_express_engine.dart';

import '../models/recording_models.dart';

/// أرشيف تسجيلات البثوث المحفوظة في مجلد خاص داخل مساحة التطبيق.
class RecordingStore {
  RecordingStore._();

  static const String folderName = 'bathi_live_recordings';

  static final ValueNotifier<List<LiveRecording>> recordings = ValueNotifier(
    [],
  );

  static Directory? _directoryOverride;
  static Directory? _directory;
  static bool _initialized = false;
  static bool _callbacksRegistered = false;
  static LiveRecording? _active;
  static Timer? _retryTimer;
  static int _retryCount = 0;

  static LiveRecording? get active => _active;

  @visibleForTesting
  static set directoryOverride(Directory? directory) {
    _directoryOverride = directory;
    _directory = null;
    _initialized = false;
  }

  static Future<Directory> _ensureDirectory() async {
    final cached = _directory;
    if (cached != null) return cached;
    final base = _directoryOverride ?? await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}$folderName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _directory = dir;
    return dir;
  }

  static File _indexFile(Directory dir) =>
      File('${dir.path}${Platform.pathSeparator}index.json');

  static Future<void> init({bool force = false}) async {
    if (_initialized && !force) return;
    try {
      await _load();
      _initialized = true;
    } catch (error) {
      debugPrint('RecordingStore.init: $error');
    }
  }

  static Future<void> refresh() async {
    try {
      await _load();
    } catch (error) {
      debugPrint('RecordingStore.refresh: $error');
    }
  }

  static Future<void> _load() async {
    final dir = await _ensureDirectory();
    final loaded = <LiveRecording>[];
    final index = _indexFile(dir);
    if (await index.exists()) {
      try {
        final raw = jsonDecode(await index.readAsString());
        if (raw is List) {
          for (final item in raw) {
            if (item is Map<String, dynamic>) {
              loaded.add(LiveRecording.fromJson(item));
            }
          }
        }
      } catch (error) {
        debugPrint('RecordingStore._load index: $error');
      }
    }

    final knownPaths = <String>{};
    final result = <LiveRecording>[];
    for (final item in loaded) {
      knownPaths.add(item.filePath);
      final isLiveActive =
          item.status == RecordingStatus.recording &&
          item.filePath == _active?.filePath;
      if (isLiveActive) continue;
      final file = File(item.filePath);
      if (!await file.exists()) continue;
      final size = await file.length();
      final wasInterrupted = item.status == RecordingStatus.recording;
      result.add(
        item.copyWith(
          sizeBytes: size,
          status: wasInterrupted
              ? (size > 0 ? RecordingStatus.completed : RecordingStatus.failed)
              : null,
        ),
      );
    }

    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final lower = entity.path.toLowerCase();
      if (!lower.endsWith('.mp4') && !lower.endsWith('.flv')) continue;
      if (knownPaths.contains(entity.path)) continue;
      if (_active?.filePath == entity.path) continue;
      final stat = await entity.stat();
      final name = entity.uri.pathSegments.last;
      final withoutExt = name.contains('.')
          ? name.substring(0, name.lastIndexOf('.'))
          : name;
      final liveId = withoutExt.startsWith('live_')
          ? withoutExt.split('_')[1]
          : '';
      result.add(
        LiveRecording(
          id: withoutExt,
          liveId: liveId,
          hostId: '',
          hostName: 'تسجيل مستعاد',
          filePath: entity.path,
          startedAt: stat.modified,
          sizeBytes: stat.size,
          status: RecordingStatus.completed,
        ),
      );
    }

    result.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final active = _active;
    if (active != null) {
      result.removeWhere((r) => r.id == active.id);
      result.insert(0, active);
    }
    recordings.value = result;
    await _persist(dir);
  }

  static Future<void> _persist([Directory? dir]) async {
    try {
      final target = dir ?? await _ensureDirectory();
      final items = [
        ?_active,
        ...recordings.value.where((r) => r.id != _active?.id),
      ];
      await _indexFile(target).writeAsString(
        jsonEncode(items.map((r) => r.toJson()).toList()),
        flush: true,
      );
    } catch (error) {
      debugPrint('RecordingStore._persist: $error');
    }
  }

  static void _upsert(LiveRecording updated) {
    final exists = recordings.value.any((r) => r.id == updated.id);
    recordings.value = exists
        ? [
            for (final item in recordings.value)
              if (item.id == updated.id) updated else item,
          ]
        : [updated, ...recordings.value];
  }

  static void _registerCallbacks() {
    if (_callbacksRegistered) return;
    _callbacksRegistered = true;

    ZegoExpressEngine.onCapturedDataRecordStateUpdate =
        (state, errorCode, config, channel) {
          final active = _active;
          if (active == null || config.filePath != active.filePath) return;
          if (state == ZegoDataRecordState.Recording) {
            _retryTimer?.cancel();
            _retryTimer = null;
            _retryCount = 0;
            _upsert(active.copyWith(status: RecordingStatus.recording));
          } else if (state == ZegoDataRecordState.Success) {
            _retryTimer?.cancel();
            _retryTimer = null;
            unawaited(_finalize(active));
          } else if (state == ZegoDataRecordState.NoRecord) {
            if (errorCode != 0) {
              _scheduleRetry(active, errorCode);
            }
          }
        };

    ZegoExpressEngine.onCapturedDataRecordProgressUpdate =
        (progress, config, channel) {
          final active = _active;
          if (active == null || config.filePath != active.filePath) return;
          _upsert(
            active.copyWith(
              durationMs: progress.duration,
              sizeBytes: progress.currentFileSize,
            ),
          );
        };
  }

  static Future<bool> startRecording({
    required String liveId,
    required String hostId,
    required String hostName,
  }) async {
    if (_active != null) return false;
    final Directory dir;
    try {
      dir = await _ensureDirectory();
    } catch (error) {
      debugPrint('RecordingStore.startRecording dir: $error');
      return false;
    }

    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}${two(now.second)}';
    final safeLive = liveId.replaceAll(RegExp(r'[^0-9A-Za-z_-]'), '_');
    final id = 'live_${safeLive}_$stamp';
    final path = '${dir.path}${Platform.pathSeparator}$id.mp4';

    final recording = LiveRecording(
      id: id,
      liveId: liveId,
      hostId: hostId,
      hostName: hostName,
      filePath: path,
      startedAt: now,
    );
    _active = recording;
    recordings.value = [
      recording,
      ...recordings.value.where((r) => r.id != recording.id),
    ];
    await _persist(dir);
    _registerCallbacks();
    _retryCount = 0;
    await _attemptStart(recording);
    return true;
  }

  static Future<void> _attemptStart(LiveRecording active) async {
    if (_active?.id != active.id) return;
    try {
      await ZegoExpressEngine.instance.startRecordingCapturedData(
        ZegoDataRecordConfig(active.filePath, ZegoDataRecordType.AudioAndVideo),
      );
    } catch (error) {
      debugPrint('RecordingStore.startRecording: $error');
      _scheduleRetry(active, null);
    }
  }

  static void _scheduleRetry(LiveRecording active, int? errorCode) {
    if (_active?.id != active.id) return;
    _retryTimer?.cancel();
    if (_retryCount >= 40) {
      unawaited(_markFailed(active, errorCode));
      return;
    }
    _retryCount++;
    _retryTimer = Timer(const Duration(milliseconds: 700), () {
      _retryTimer = null;
      unawaited(_attemptStart(active));
    });
  }

  static Future<void> _markFailed(LiveRecording active, int? errorCode) async {
    if (_active?.id != active.id) return;
    final file = File(active.filePath);
    int size = 0;
    if (await file.exists()) size = await file.length();
    final failed = active.copyWith(
      status: size > 0 ? RecordingStatus.completed : RecordingStatus.failed,
      sizeBytes: size,
      error: errorCode == null ? 'تعذر بدء التسجيل' : 'خطأ $errorCode',
    );
    _active = null;
    _upsert(failed);
    await _persist();
  }

  static Future<void> _finalize(LiveRecording active) async {
    final file = File(active.filePath);
    int size = 0;
    if (await file.exists()) size = await file.length();
    if (_active?.id == active.id) _active = null;
    final finalRecord = active.copyWith(
      status: size > 0 ? RecordingStatus.completed : RecordingStatus.failed,
      sizeBytes: size,
      error: size > 0 ? null : 'لم يُحفظ ملف التسجيل',
    );
    _upsert(finalRecord);
    await _persist();
  }

  static Future<void> stopRecording() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    final active = _active;
    if (active == null) return;
    try {
      await ZegoExpressEngine.instance.stopRecordingCapturedData();
    } catch (error) {
      debugPrint('RecordingStore.stopRecording: $error');
    }
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (_active?.id == active.id) {
      await _finalize(active);
    }
  }

  static Future<void> deleteRecording(String id) async {
    final target = recordings.value.where((r) => r.id == id).firstOrNull;
    if (target == null) return;
    if (_active?.id == id) {
      _retryTimer?.cancel();
      _retryTimer = null;
      try {
        await ZegoExpressEngine.instance.stopRecordingCapturedData();
      } catch (_) {}
      _active = null;
    }
    try {
      final file = File(target.filePath);
      if (await file.exists()) await file.delete();
    } catch (error) {
      debugPrint('RecordingStore.deleteRecording: $error');
    }
    recordings.value = recordings.value.where((r) => r.id != id).toList();
    await _persist();
  }

  static Future<void> clearAll() async {
    if (_active != null) await stopRecording();
    for (final item in List<LiveRecording>.from(recordings.value)) {
      try {
        final file = File(item.filePath);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
    recordings.value = [];
    await _persist();
  }
}
