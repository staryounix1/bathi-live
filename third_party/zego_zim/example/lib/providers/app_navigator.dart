import 'package:flutter/material.dart';

class AppNavigator {
  static GlobalKey<NavigatorState>? leftNavigatorKey;
  static GlobalKey<NavigatorState>? rightNavigatorKey;

  /// 220（用户栏）+ 360（列表）+ 6（分隔条）+ 600（聊天区）。
  ///
  /// 布局和路由必须共用同一个断点，避免窗口处在临界宽度时，页面认为
  /// 自己是窄屏、导航器却认为自己是宽屏。
  static const double desktopBreakpoint = 1186;

  static Object? _rightCurrentPageKey;
  static VoidCallback? _onRightPageChanged;

  static final NavigatorObserver rightObserver = _RightNavigatorObserver();

  static bool get hasRightPage => _rightCurrentPageKey != null;

  static void register({
    required GlobalKey<NavigatorState> leftKey,
    required GlobalKey<NavigatorState> rightKey,
    VoidCallback? onRightPageChanged,
  }) {
    leftNavigatorKey = leftKey;
    rightNavigatorKey = rightKey;
    _onRightPageChanged = onRightPageChanged;
  }

  static void unregister({required GlobalKey<NavigatorState> leftKey}) {
    if (identical(leftNavigatorKey, leftKey)) {
      leftNavigatorKey = null;
      rightNavigatorKey = null;
      _onRightPageChanged = null;
      _rightCurrentPageKey = null;
    }
  }

  static BuildContext get rootContext {
    final preferredKey = hasRightPage ? rightNavigatorKey : leftNavigatorKey;
    final preferredContext = preferredKey?.currentState?.overlay?.context;
    if (preferredContext != null) return preferredContext;
    return leftNavigatorKey!.currentState!.overlay!.context;
  }

  static bool isWideScreen(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= desktopBreakpoint;
  }

  static void clearRightPageKey() {
    _setRightPageKey(null);
  }

  /// 打开一个会话。右侧始终保留空白根路由，只替换根路由之上的内容。
  /// 因此宽窄屏切换不会迁移或销毁会话，聊天页也始终可以返回到列表。
  static Future<T?> pushSmart<T extends Object?>(
    BuildContext context,
    Widget page, {
    bool toRight = false,
  }) {
    if (!toRight) {
      return _navigatorFor(
        context,
        toRight: false,
      ).push<T>(MaterialPageRoute(builder: (_) => page));
    }

    final navigator = rightNavigatorKey?.currentState;
    if (navigator == null) {
      return Navigator.of(
        context,
      ).push<T>(MaterialPageRoute(builder: (_) => page));
    }

    final pageKey = _extractConversationKey(page);
    if (_rightCurrentPageKey == pageKey) {
      debugPrint(
        '[AppNavigator] pushSmart skipped: same conversationKey ($pageKey)',
      );
      return Future<T?>.value(null);
    }

    _setRightPageKey(pageKey);
    return navigator.pushAndRemoveUntil<T>(
      MaterialPageRoute(
        settings: RouteSettings(
          name: _RightNavigatorObserver.conversationRouteName,
          arguments: pageKey,
        ),
        builder: (_) => page,
      ),
      (route) => route.isFirst,
    );
  }

  static Object? _extractConversationKey(Widget page) {
    try {
      final dynamic dynamicPage = page;
      return dynamicPage.conversationKey;
    } catch (_) {
      return null;
    }
  }

  static Future<T?> pushDialog<T extends Object?>(
    BuildContext context,
    Widget page,
  ) {
    if (isWideScreen(context)) {
      return showDialog<T>(context: context, builder: (_) => page);
    }
    return Navigator.of(
      context,
    ).push<T>(MaterialPageRoute(builder: (_) => page));
  }

  static Future<T?> push<T extends Object?>(
    BuildContext context,
    Widget page, {
    bool toRight = false,
  }) {
    RouteSettings? settings;
    if (toRight && !hasRightPage) {
      final pageToken = Object();
      _setRightPageKey(pageToken);
      settings = RouteSettings(
        name: _RightNavigatorObserver.rightPageRouteName,
        arguments: pageToken,
      );
    }
    return _navigatorFor(
      context,
      toRight: toRight,
    ).push<T>(MaterialPageRoute(settings: settings, builder: (_) => page));
  }

  static Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    BuildContext context,
    Widget page, {
    bool toRight = false,
  }) {
    return _navigatorFor(
      context,
      toRight: toRight,
    ).pushReplacement<T, TO>(MaterialPageRoute(builder: (_) => page));
  }

  static void pop<T extends Object?>(
    BuildContext context, {
    bool fromRight = false,
    T? result,
  }) {
    final navigator = _navigatorFor(context, toRight: fromRight);
    if (navigator.canPop()) {
      navigator.pop<T>(result);
    }
  }

  static NavigatorState _navigatorFor(
    BuildContext context, {
    required bool toRight,
  }) {
    final key = toRight ? rightNavigatorKey : leftNavigatorKey;
    return key?.currentState ?? Navigator.of(context);
  }

  static void _setRightPageKey(Object? pageKey) {
    if (_rightCurrentPageKey == pageKey) return;
    _rightCurrentPageKey = pageKey;
    _onRightPageChanged?.call();
  }
}

class _RightNavigatorObserver extends NavigatorObserver {
  static const String conversationRouteName = 'right-conversation';
  static const String rightPageRouteName = 'right-page';

  void _sync(Route<dynamic>? visibleRoute) {
    if (visibleRoute?.settings.name == conversationRouteName ||
        visibleRoute?.settings.name == rightPageRouteName) {
      AppNavigator._setRightPageKey(visibleRoute?.settings.arguments);
    } else if (visibleRoute?.isFirst ?? true) {
      AppNavigator._setRightPageKey(null);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _sync(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _sync(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _sync(newRoute);
  }
}
