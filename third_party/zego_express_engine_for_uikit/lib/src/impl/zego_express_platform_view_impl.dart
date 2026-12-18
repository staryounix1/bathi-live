import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'zego_platform_view_callback_registry.dart';
import '../utils/zego_express_utils.dart';

/// Native implementation of [createPlatformView]
class ZegoExpressPlatformViewImpl {
  static Widget? Function(Function(int viewID))? onWindowsPlatformViewCreated;

  static const _nativeCallbackChannelName =
      'plugins.zego.im/zego_express_platform_view';
  static const MethodChannel _nativeCallbackChannel = MethodChannel(
    _nativeCallbackChannelName,
  );
  static final ZegoPlatformViewCallbackRegistry _callbackRegistry =
      ZegoPlatformViewCallbackRegistry();
  static bool _nativeCallbackHandlerInstalled = false;
  static final ZegoPlatformViewCreationCoordinator _creationCoordinator =
      ZegoPlatformViewCreationCoordinator(
    registerPendingCanvas: (canvasInstanceID) async {
      await _nativeCallbackChannel.invokeMethod<void>(
        'registerPendingPlatformViewCanvas',
        <String, dynamic>{'zegoCanvasInstanceID': canvasInstanceID},
      );
    },
    cancelPendingCanvas: (canvasInstanceID) async {
      await _nativeCallbackChannel.invokeMethod<void>(
        'cancelPendingPlatformViewCanvas',
        <String, dynamic>{'zegoCanvasInstanceID': canvasInstanceID},
      );
    },
    log: debugPrint,
  );

  static void _installNativeCallbackHandler() {
    if (_nativeCallbackHandlerInstalled) {
      return;
    }

    _nativeCallbackHandlerInstalled = true;
    debugPrint('[ZegoPlatformView][Dart] 安装 native 生命周期回调');
    _nativeCallbackChannel.setMethodCallHandler((call) async {
      if (call.method != 'onPlatformViewCreated') {
        return;
      }

      final arguments = call.arguments;
      if (arguments is! Map) {
        debugPrint(
          '[ZegoPlatformView][Dart] native 创建通知参数不是 Map：'
          '${arguments.runtimeType}',
        );
        return;
      }

      final canvasInstanceID = arguments['zegoCanvasInstanceID'];
      final rawViewID = arguments['viewID'];
      if (canvasInstanceID is! String ||
          canvasInstanceID.isEmpty ||
          rawViewID is! num) {
        debugPrint(
          '[ZegoPlatformView][Dart] 忽略无效 native 创建通知：'
          'canvasInstanceID=$canvasInstanceID, viewID=$rawViewID',
        );
        return;
      }

      final viewID = rawViewID.toInt();
      debugPrint(
        '[ZegoPlatformView][Dart] 收到 native 创建通知：'
        'canvasInstanceID=$canvasInstanceID, viewID=$viewID',
      );
      _handleViewCreated(
        canvasInstanceID,
        viewID,
        source: 'native-fallback',
      );
    });
  }

  static void _handleViewCreated(
    String canvasInstanceID,
    int viewID, {
    required String source,
  }) {
    // Flutter 官方回调与 iOS 原生补发回调可能针对同一个 ViewID 同时到达；统一走
    // registry 按 canvas/ViewID 去重，避免 UIKit 收到重复绑定。
    debugPrint(
      '[ZegoPlatformView][Dart] 分发 ViewID 回调：'
      'source=$source, canvasInstanceID=$canvasInstanceID, viewID=$viewID',
    );
    _callbackRegistry.handleNativeViewCreated(
      canvasInstanceID: canvasInstanceID,
      viewID: viewID,
    );
    _creationCoordinator.handleViewCreated(canvasInstanceID);
    _ignoreFuture(_registerCanvasForView(canvasInstanceID, viewID));
  }

  static Future<void> _registerCanvasForView(
    String canvasInstanceID,
    int viewID,
  ) async {
    try {
      await _nativeCallbackChannel.invokeMethod<void>(
        'registerPlatformViewCanvas',
        <String, dynamic>{
          'viewID': viewID,
          'zegoCanvasInstanceID': canvasInstanceID,
        },
      );
      debugPrint(
        '[ZegoPlatformView][Dart] 已登记 viewID 与 canvas：'
        'viewID=$viewID, canvasInstanceID=$canvasInstanceID',
      );
    } catch (error, stackTrace) {
      debugPrint(
        '[ZegoPlatformView][Dart] 登记 viewID 与 canvas 失败：'
        'viewID=$viewID, canvasInstanceID=$canvasInstanceID, error=$error\n'
        '$stackTrace',
      );
    }
  }

  /// Create a PlatformView and return the view ID
  static Widget? createPlatformView(
    Function(int viewID) onViewCreated, {
    Key? key,
    dynamic args,
  }) {
    if (kIsIOS || kIsMacOS) {
      if (kIsIOS) {
        _installNativeCallbackHandler();
        return _ZegoIOSPlatformView(
          key: key,
          onViewCreated: onViewCreated,
          args: args,
        );
      }

      return UiKitView(
        key: key,
        viewType: 'plugins.zego.im/zego_express_view',
        onPlatformViewCreated: (int viewID) {
          onViewCreated(viewID);
        },
      );
    } else if (kIsAndroid) {
      return AndroidView(
        key: key,
        viewType: 'plugins.zego.im/zego_express_view',
        creationParams: args,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: (int viewID) {
          onViewCreated(viewID);
        },
      );
    } else if (kIsWindows) {
      if (onWindowsPlatformViewCreated != null) {
        return onWindowsPlatformViewCreated!(onViewCreated);
      }
    }
    return null;
  }
}

class _ZegoIOSPlatformView extends StatefulWidget {
  const _ZegoIOSPlatformView({
    Key? key,
    required this.onViewCreated,
    this.args,
  }) : super(key: key);

  final Function(int viewID) onViewCreated;
  final dynamic args;

  @override
  State<_ZegoIOSPlatformView> createState() => _ZegoIOSPlatformViewState();
}

class _ZegoIOSPlatformViewState extends State<_ZegoIOSPlatformView> {
  static int _nextCanvasInstanceID = 0;
  late final String _canvasInstanceID;
  late final Future<void> _creationReady;
  final GlobalKey _platformViewKey =
      GlobalKey(debugLabel: 'ZegoExpressPlatformView');
  int? _lastCreatedViewID;
  String? _lastLoggedCreationState;

  String _renderObjectChain(BuildContext context) {
    final chain = <String>[];
    RenderObject? renderObject = context.findRenderObject();
    while (renderObject != null && chain.length < 12) {
      final size = renderObject is RenderBox
          ? (renderObject.hasSize ? '${renderObject.size}' : 'no-size')
          : 'n/a';
      final globalOrigin = renderObject is RenderBox && renderObject.hasSize
          ? renderObject.localToGlobal(Offset.zero)
          : 'n/a';
      chain.add(
        '${renderObject.runtimeType}(attached:${renderObject.attached}, '
        'size:$size, globalOrigin:$globalOrigin)',
      );
      renderObject = renderObject.parent;
    }
    return chain.isEmpty ? '(no RenderObject)' : chain.join(' <- ');
  }

  void _logRenderTree(
    BuildContext context,
    String stage, {
    int? viewID,
  }) {
    final isContextMounted = context.mounted;
    final chain =
        isContextMounted ? _renderObjectChain(context) : '(Element unmounted)';
    debugPrint(
      '[ZegoPlatformView][Dart] Flutter 渲染树状态：'
      'stage=$stage, canvasInstanceID=$_canvasInstanceID, viewID=$viewID, '
      'stateMounted=$mounted, contextMounted=$isContextMounted, '
      'renderObjects=$chain',
    );
  }

  void _logPlatformViewRenderTree(String stage, {int? viewID}) {
    final platformViewContext = _platformViewKey.currentContext;
    if (platformViewContext == null) {
      debugPrint(
        '[ZegoPlatformView][Dart] UiKitView Element 不在树中：'
        'stage=$stage, canvasInstanceID=$_canvasInstanceID, viewID=$viewID, '
        'stateMounted=$mounted',
      );
      return;
    }

    _logRenderTree(platformViewContext, stage, viewID: viewID);
  }

  void _logCreationState(
    AsyncSnapshot<void> snapshot, {
    required String stage,
    required BuildContext context,
  }) {
    final state = '$stage:${snapshot.connectionState}:${snapshot.hasError}';
    if (_lastLoggedCreationState == state) {
      return;
    }
    _lastLoggedCreationState = state;
    debugPrint(
      '[ZegoPlatformView][Dart] UiKitView 创建状态：'
      'stage=$stage, canvasInstanceID=$_canvasInstanceID, '
      'viewID=$_lastCreatedViewID, connection=${snapshot.connectionState}, '
      'hasError=${snapshot.hasError}, '
      'error=${snapshot.error ?? '(none)'}, '
      'ancestorRenderObjects=${_renderObjectChain(context)}',
    );
  }

  @override
  void initState() {
    super.initState();
    _canvasInstanceID =
        'zego-canvas-${++_nextCanvasInstanceID}-${identityHashCode(this)}';
    debugPrint(
      '[ZegoPlatformView][Dart] PlatformView State 初始化：'
      'canvasInstanceID=$_canvasInstanceID, state=${identityHashCode(this)}, '
      'key=${widget.key}, argsType=${widget.args.runtimeType}',
    );
    ZegoExpressPlatformViewImpl._callbackRegistry.register(
      _canvasInstanceID,
      (viewID) {
        _lastCreatedViewID = viewID;
        debugPrint(
          '[ZegoPlatformView][Dart] 创建回调已交付给 Express canvas：'
          'canvasInstanceID=$_canvasInstanceID, viewID=$viewID, '
          'state=${identityHashCode(this)}, mounted=$mounted',
        );
        widget.onViewCreated(viewID);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _logPlatformViewRenderTree(
            'post-frame-after-view-created-callback',
            viewID: viewID,
          );
        });
      },
    );
    _creationReady = ZegoExpressPlatformViewImpl._creationCoordinator
        .prepare(_canvasInstanceID);
  }

  @override
  void didUpdateWidget(covariant _ZegoIOSPlatformView oldWidget) {
    super.didUpdateWidget(oldWidget);
    debugPrint(
      '[ZegoPlatformView][Dart] PlatformView Widget 更新：'
      'canvasInstanceID=$_canvasInstanceID, state=${identityHashCode(this)}, '
      'oldKey=${oldWidget.key}, newKey=${widget.key}, '
      'oldArgsType=${oldWidget.args.runtimeType}, '
      'newArgsType=${widget.args.runtimeType}, viewID=$_lastCreatedViewID',
    );
  }

  @override
  void dispose() {
    debugPrint(
      '[ZegoPlatformView][Dart] PlatformView State 销毁：'
      'canvasInstanceID=$_canvasInstanceID, state=${identityHashCode(this)}, '
      'viewID=$_lastCreatedViewID, mounted=$mounted',
    );
    _logPlatformViewRenderTree('dispose', viewID: _lastCreatedViewID);
    ZegoExpressPlatformViewImpl._callbackRegistry.unregister(
      _canvasInstanceID,
    );
    _ignoreFuture(
      ZegoExpressPlatformViewImpl._creationCoordinator.cancel(
        _canvasInstanceID,
      ),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final creationParams = <String, dynamic>{
      if (widget.args is Map<String, dynamic>)
        ...widget.args as Map<String, dynamic>,
      'zegoCanvasInstanceID': _canvasInstanceID,
    };
    return FutureBuilder<void>(
      future: _creationReady,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          _logCreationState(snapshot, stage: 'error', context: context);
          return ErrorWidget.withDetails(
            message: 'iOS PlatformView 登记失败：${snapshot.error}',
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          _logCreationState(snapshot, stage: 'waiting', context: context);
          return const SizedBox();
        }

        _logCreationState(snapshot, stage: 'ready', context: context);
        ZegoExpressPlatformViewImpl._creationCoordinator
            .markViewCreationStarted(_canvasInstanceID);
        return UiKitView(
          key: _platformViewKey,
          viewType: 'plugins.zego.im/zego_express_view',
          creationParams: creationParams,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: (int viewID) {
            _lastCreatedViewID = viewID;
            debugPrint(
              '[ZegoPlatformView][Dart] Flutter 创建回调：'
              'canvasInstanceID=$_canvasInstanceID, viewID=$viewID',
            );
            _ignoreFuture(
              ZegoExpressPlatformViewImpl._nativeCallbackChannel
                  .invokeMethod<void>(
                'confirmFlutterPlatformViewCreated',
                <String, dynamic>{
                  'viewID': viewID,
                  'zegoCanvasInstanceID': _canvasInstanceID,
                },
              ),
            );
            ZegoExpressPlatformViewImpl._handleViewCreated(
              _canvasInstanceID,
              viewID,
              source: 'flutter-official',
            );
          },
        );
      },
    );
  }
}

/// 创建 UiKitView 前先登记 canvas，并串行创建，确保原生 factory 没拿到 creationParams 时，
/// 仍能按登记顺序把新 ViewID 关联回正确的 canvas。
/// 官方回调与原生补发回调会汇入同一去重入口；帧后分发只约束 Flutter 调度顺序，不证明原生 UIView 已挂到 window。
class ZegoPlatformViewCreationCoordinator {
  ZegoPlatformViewCreationCoordinator({
    required Future<void> Function(String canvasInstanceID)
        registerPendingCanvas,
    required Future<void> Function(String canvasInstanceID) cancelPendingCanvas,
    void Function(String message)? log,
  })  : _registerPendingCanvas = registerPendingCanvas,
        _cancelPendingCanvas = cancelPendingCanvas,
        _log = log ?? debugPrint;

  final Future<void> Function(String canvasInstanceID) _registerPendingCanvas;
  final Future<void> Function(String canvasInstanceID) _cancelPendingCanvas;
  final void Function(String message) _log;
  final List<_PlatformViewCreationRequest> _queue =
      <_PlatformViewCreationRequest>[];
  _PlatformViewCreationRequest? _activeRequest;
  bool _pendingRegistrationSupported = true;
  Future<void> prepare(String canvasInstanceID) {
    if (_activeRequest?.canvasInstanceID == canvasInstanceID ||
        _queue.any((request) => request.canvasInstanceID == canvasInstanceID)) {
      return Future<void>.error(
        StateError('重复登记 PlatformView canvas：$canvasInstanceID'),
      );
    }

    final request = _PlatformViewCreationRequest(canvasInstanceID);
    _queue.add(request);
    _log('[ZegoPlatformView][Dart] canvas 进入创建队列：'
        'canvasInstanceID=$canvasInstanceID, queueLength=${_queue.length}');
    _startNextRequest();
    return request.ready.future;
  }

  void handleViewCreated(String canvasInstanceID) {
    final request = _activeRequest;
    if (request == null) {
      _log('[ZegoPlatformView][Dart] 收到创建队列外的 native view 通知：'
          'canvasInstanceID=$canvasInstanceID；仍按 canvas 回调表分发');
      return;
    }
    if (request.canvasInstanceID != canvasInstanceID) {
      _log('[ZegoPlatformView][Dart] 创建通知与当前登记不匹配：'
          'received=$canvasInstanceID, active=${request.canvasInstanceID}；'
          '不释放当前请求');
      return;
    }

    _log('[ZegoPlatformView][Dart] native view 已创建，放行下一个 canvas：'
        'canvasInstanceID=$canvasInstanceID');
    _releaseActiveRequest(request);
  }

  void markViewCreationStarted(String canvasInstanceID) {
    final request = _activeRequest;
    if (request == null || request.canvasInstanceID != canvasInstanceID) {
      _log('[ZegoPlatformView][Dart] UiKitView 挂载标记与当前登记不匹配：'
          'canvasInstanceID=$canvasInstanceID, active=${request?.canvasInstanceID}');
      return;
    }

    if (!request.viewCreationStarted) {
      request.viewCreationStarted = true;
      _log('[ZegoPlatformView][Dart] UiKitView 即将挂载：'
          'canvasInstanceID=$canvasInstanceID');
    }
  }

  Future<void> cancel(String canvasInstanceID) async {
    final queuedRequestIndex = _queue.indexWhere(
      (request) => request.canvasInstanceID == canvasInstanceID,
    );
    if (queuedRequestIndex >= 0) {
      final request = _queue.removeAt(queuedRequestIndex);
      if (!request.ready.isCompleted) {
        request.ready.complete();
      }
      _log('[ZegoPlatformView][Dart] 移除尚未登记的 canvas：'
          'canvasInstanceID=$canvasInstanceID');
      return;
    }

    final request = _activeRequest;
    if (request == null || request.canvasInstanceID != canvasInstanceID) {
      return;
    }

    request.cancelled = true;
    if (request.viewCreationStarted) {
      _log('[ZegoPlatformView][Dart] UiKitView 已挂载，保留登记并等待 native 创建结果：'
          'canvasInstanceID=$canvasInstanceID');
      return;
    }

    if (_pendingRegistrationSupported) {
      try {
        await _cancelPendingCanvas(canvasInstanceID);
        _log('[ZegoPlatformView][Dart] 已取消 native pending canvas：'
            'canvasInstanceID=$canvasInstanceID');
      } catch (error, stackTrace) {
        _log('[ZegoPlatformView][Dart] 取消 native pending canvas 失败：'
            'canvasInstanceID=$canvasInstanceID, error=$error\n$stackTrace');
        rethrow;
      }
    } else {
      _log('[ZegoPlatformView][Dart] native 无 pending 登记可取消：'
          'canvasInstanceID=$canvasInstanceID');
    }

    if (!request.ready.isCompleted) {
      request.ready.complete();
    }
    _releaseActiveRequest(request);
  }

  void _startNextRequest() {
    if (_activeRequest != null || _queue.isEmpty) {
      return;
    }

    final request = _queue.removeAt(0);
    _activeRequest = request;
    _log('[ZegoPlatformView][Dart] 开始 native 创建前登记：'
        'canvasInstanceID=${request.canvasInstanceID}');
    _ignoreFuture(_registerRequest(request));
  }

  Future<void> _registerRequest(_PlatformViewCreationRequest request) async {
    if (!_pendingRegistrationSupported) {
      _log('[ZegoPlatformView][Dart] native 不支持创建前登记，'
          '使用 creationParams/Flutter 回调：'
          'canvasInstanceID=${request.canvasInstanceID}');
      request.ready.complete();
      return;
    }

    try {
      await _registerPendingCanvas(request.canvasInstanceID);
    } catch (error, stackTrace) {
      if (_isMethodNotImplemented(error)) {
        _pendingRegistrationSupported = false;
        _log('[ZegoPlatformView][Dart] native 未实现创建前登记方法，'
            '降级使用 creationParams/Flutter 回调：'
            'canvasInstanceID=${request.canvasInstanceID}, error=$error');
        if (!request.ready.isCompleted) {
          request.ready.complete();
        }
        if (request.cancelled) {
          _log('[ZegoPlatformView][Dart] canvas 已销毁且 native 无创建前登记能力，'
              '释放创建队列：canvasInstanceID=${request.canvasInstanceID}');
          _releaseActiveRequest(request);
        }
        return;
      }

      _log('[ZegoPlatformView][Dart] native 创建前登记失败：'
          'canvasInstanceID=${request.canvasInstanceID}, error=$error\n$stackTrace');
      if (!request.ready.isCompleted) {
        request.ready.completeError(error, stackTrace);
      }
      return;
    }

    if (!identical(_activeRequest, request)) {
      return;
    }
    if (request.cancelled) {
      _log('[ZegoPlatformView][Dart] canvas 已销毁，等待 native 取消结果：'
          'canvasInstanceID=${request.canvasInstanceID}');
      return;
    }

    _log('[ZegoPlatformView][Dart] native 创建前登记完成：'
        'canvasInstanceID=${request.canvasInstanceID}');
    request.ready.complete();
  }

  void _releaseActiveRequest(_PlatformViewCreationRequest request) {
    if (!identical(_activeRequest, request)) {
      return;
    }
    _activeRequest = null;
    _startNextRequest();
  }

  bool _isMethodNotImplemented(Object error) {
    return error is MissingPluginException ||
        (error is PlatformException && error.code == 'unimplemented');
  }
}

class _PlatformViewCreationRequest {
  _PlatformViewCreationRequest(this.canvasInstanceID);

  final String canvasInstanceID;
  final Completer<void> ready = Completer<void>();
  bool cancelled = false;
  bool viewCreationStarted = false;
}

// 这些后台 Future 会在各自流程中记录并处理错误。
void _ignoreFuture(Future<void> future) {
  future.then<void>(
    (_) {},
    onError: (Object error, StackTrace stackTrace) {
      debugPrint('[ZegoPlatformView][Dart] 后台任务异常：$error\n$stackTrace');
    },
  );
}
