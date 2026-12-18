import 'package:flutter/scheduler.dart';

typedef ZegoPlatformViewCreatedCallback = void Function(int viewID);

/// 将原生 PlatformView 生命周期事件路由到对应的 Flutter canvas。
///
/// iOS 在页面或 PiP 重组时可能为同一 canvas 重建 UIView，因此按 canvasInstanceID 和
/// viewID 去重，不根据全局创建顺序猜测回调归属。
class ZegoPlatformViewCallbackRegistry {
  final Map<String, _CanvasCallback> _callbacks = <String, _CanvasCallback>{};

  void register(
    String canvasInstanceID,
    ZegoPlatformViewCreatedCallback callback,
  ) {
    _callbacks[canvasInstanceID] = _CanvasCallback(callback);
  }

  void unregister(String canvasInstanceID) {
    _callbacks.remove(canvasInstanceID);
  }

  void handleNativeViewCreated({
    required String canvasInstanceID,
    required int viewID,
  }) {
    final canvas = _callbacks[canvasInstanceID];
    if (canvas == null || !canvas.handledViewIDs.add(viewID)) {
      return;
    }

    // 等当前 Flutter 帧结束后再交给 UIKit 绑定逻辑，避免在同一帧的 PlatformView
    // 合成过程中启动渲染。这里只保证 Flutter 调度顺序，不代表 UIView 已进入 window、
    // 尺寸非零或已经能显示视频。
    final scheduler = SchedulerBinding.instance;
    scheduler.addPostFrameCallback((_) {
      if (identical(_callbacks[canvasInstanceID], canvas)) {
        canvas.callback(viewID);
      }
    });
    scheduler.ensureVisualUpdate();
  }
}

class _CanvasCallback {
  _CanvasCallback(this.callback);

  final ZegoPlatformViewCreatedCallback callback;
  final Set<int> handledViewIDs = <int>{};
}
