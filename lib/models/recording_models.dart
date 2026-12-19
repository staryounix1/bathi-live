enum RecordingStatus { recording, completed, failed }

class LiveRecording {
  const LiveRecording({
    required this.id,
    required this.liveId,
    required this.hostId,
    required this.hostName,
    required this.filePath,
    required this.startedAt,
    this.durationMs = 0,
    this.sizeBytes = 0,
    this.status = RecordingStatus.recording,
    this.error,
  });

  final String id;
  final String liveId;
  final String hostId;
  final String hostName;
  final String filePath;
  final DateTime startedAt;
  final int durationMs;
  final int sizeBytes;
  final RecordingStatus status;
  final String? error;

  LiveRecording copyWith({
    int? durationMs,
    int? sizeBytes,
    RecordingStatus? status,
    String? error,
  }) {
    return LiveRecording(
      id: id,
      liveId: liveId,
      hostId: hostId,
      hostName: hostName,
      filePath: filePath,
      startedAt: startedAt,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'liveId': liveId,
    'hostId': hostId,
    'hostName': hostName,
    'filePath': filePath,
    'startedAt': startedAt.toIso8601String(),
    'durationMs': durationMs,
    'sizeBytes': sizeBytes,
    'status': status.name,
    'error': error,
  };

  factory LiveRecording.fromJson(Map<String, dynamic> json) {
    return LiveRecording(
      id: json['id'] as String? ?? '',
      liveId: json['liveId'] as String? ?? '',
      hostId: json['hostId'] as String? ?? '',
      hostName: json['hostName'] as String? ?? 'مضيف',
      filePath: json['filePath'] as String? ?? '',
      startedAt:
          DateTime.tryParse(json['startedAt'] as String? ?? '') ??
          DateTime.now(),
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      status: RecordingStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => RecordingStatus.completed,
      ),
      error: json['error'] as String?,
    );
  }
}
