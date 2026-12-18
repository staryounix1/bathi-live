// 文件路径: lib/app_wrapper.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/theme/app_theme.dart';
import 'package:zego_zim_example/topics/splash/splash_page.dart';

late void Function() restartAppCallback;

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  late ProviderContainer _container;

  void _initContainer() {
    _container = ProviderContainer();
  }

  void restartApp() {
    _container.dispose();
    setState(() {
      _initContainer();
    });
  }

  @override
  void initState() {
    super.initState();
    _initContainer();
    restartAppCallback = restartApp;
  }

  @override
  void dispose() {
    _container.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UncontrolledProviderScope(
      container: _container,
      child: MaterialApp(
        title: 'ZIM',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: SplashPage(),
      ),
    );
  }
}
