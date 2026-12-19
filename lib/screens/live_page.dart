import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

import '../config/app_keys.dart';
import '../data/cloud_recording_service.dart';
import '../data/recording_store.dart';
import '../models/recording_models.dart';

/// غرفة البث المباشر (مضيف أو مشاهد) عبر ZEGOCLOUD.
class LivePage extends StatefulWidget {
  const LivePage({
    super.key,
    required this.liveId,
    required this.userId,
    required this.userName,
    required this.isHost,
  });

  final String liveId;
  final String userId;
  final String userName;
  final bool isHost;

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  static const List<List<Color>> _palettes = [
    [Color(0xFF7B5CFF), Color(0xFFFF3D71)],
    [Color(0xFF00C6A7), Color(0xFF1E88E5)],
    [Color(0xFFFF9F43), Color(0xFFFF3D71)],
    [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    [Color(0xFF11998E), Color(0xFF38EF7D)],
    [Color(0xFFFC5C7D), Color(0xFF6A82FB)],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isHost) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (AppKeys.isZegoConfigured) {
          unawaited(
            RecordingStore.startRecording(
              liveId: widget.liveId,
              hostId: widget.userId,
              hostName: widget.userName,
            ),
          );
        }
        unawaited(CloudRecordingService.startForRoom(roomId: widget.liveId));
      });
    }
  }

  @override
  void dispose() {
    if (widget.isHost) {
      unawaited(RecordingStore.stopRecording());
      unawaited(CloudRecordingService.stopForRoom(widget.liveId));
    }
    super.dispose();
  }

  static Widget? _avatarBuilder(
    BuildContext context,
    Size size,
    ZegoUIKitUser? user,
    Map<String, dynamic> extraInfo,
  ) {
    final dimension = size.shortestSide.isFinite ? size.shortestSide : 40.0;
    final name = user?.name.trim() ?? '';
    final letter = name.isEmpty ? '؟' : String.fromCharCode(name.runes.first);
    final hash = name.runes.fold<int>(0, (sum, rune) => sum + rune);
    final colors = _palettes[hash % _palettes.length];

    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          fontFamily: 'Cairo',
          color: Colors.white,
          fontSize: dimension * 0.4,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plugins = <IZegoUIKitPlugin>[ZegoUIKitSignalingPlugin()];
    final config = widget.isHost
        ? ZegoUIKitPrebuiltLiveStreamingConfig.host(plugins: plugins)
        : ZegoUIKitPrebuiltLiveStreamingConfig.audience(plugins: plugins);
    config.avatarBuilder = _avatarBuilder;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            ZegoUIKitPrebuiltLiveStreaming(
              appID: AppKeys.zegoAppId,
              appSign: AppKeys.zegoAppSign,
              userID: widget.userId,
              userName: widget.userName,
              liveID: widget.liveId,
              config: config,
            ),
            if (widget.isHost)
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: ValueListenableBuilder<List<LiveRecording>>(
                      valueListenable: RecordingStore.recordings,
                      builder: (context, items, _) {
                        final recording = items
                            .where(
                              (r) =>
                                  r.liveId == widget.liveId &&
                                  r.status == RecordingStatus.recording,
                            )
                            .firstOrNull;
                        if (recording == null) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFFF3D71),
                              width: 1,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.fiber_manual_record,
                                color: Color(0xFFFF3D71),
                                size: 12,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'جارٍ تسجيل البث',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
