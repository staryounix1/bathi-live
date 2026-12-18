import 'package:material_ui/material_ui.dart';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

import '../config/app_keys.dart';

/// غرفة البث المباشر (مضيف أو مشاهد) عبر ZEGOCLOUD.
class LivePage extends StatelessWidget {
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

  static const List<List<Color>> _palettes = [
    [Color(0xFF7B5CFF), Color(0xFFFF3D71)],
    [Color(0xFF00C6A7), Color(0xFF1E88E5)],
    [Color(0xFFFF9F43), Color(0xFFFF3D71)],
    [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    [Color(0xFF11998E), Color(0xFF38EF7D)],
    [Color(0xFFFC5C7D), Color(0xFF6A82FB)],
  ];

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
    final config = isHost
        ? ZegoUIKitPrebuiltLiveStreamingConfig.host(plugins: plugins)
        : ZegoUIKitPrebuiltLiveStreamingConfig.audience(plugins: plugins);
    config.avatarBuilder = _avatarBuilder;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ZegoUIKitPrebuiltLiveStreaming(
          appID: AppKeys.zegoAppId,
          appSign: AppKeys.zegoAppSign,
          userID: userId,
          userName: userName,
          liveID: liveId,
          config: config,
        ),
      ),
    );
  }
}
