import 'package:material_ui/material_ui.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ZegoUIKit().initLog();
  runApp(const BathiApp());
}

class BathiApp extends StatelessWidget {
  const BathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'بثّي',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: AppTheme.dark,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const ZegoUIKitPrebuiltLiveStreamingMiniPopScope(
        child: SplashScreen(),
      ),
      builder: (context, child) => Stack(
        children: [
          ?child,
          ZegoUIKitPrebuiltLiveStreamingMiniOverlayPage(
            contextQuery: () => _navigatorKey.currentState!.context,
          ),
        ],
      ),
    );
  }
}
