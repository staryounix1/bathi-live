import 'package:flutter/material.dart';

typedef OnWidgetSizeChange = void Function(Size size);

class MeasureSize extends StatefulWidget {
  final Widget child;
  final OnWidgetSizeChange onChange;

  const MeasureSize({required this.child, required this.onChange, super.key});

  @override
  State<MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> with WidgetsBindingObserver {
  final _key = GlobalKey();
  Size? oldSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    // 每当屏幕尺寸变化（PC 端拉窗、横竖屏切换）都会触发
    WidgetsBinding.instance.addPostFrameCallback((_) => _notifySizeChanged());
  }

  void _notifySizeChanged() {
    final context = _key.currentContext;
    if (context == null) return;
    final newSize = context.size;
    if (newSize == null || newSize == oldSize) return;

    oldSize = newSize;
    widget.onChange(newSize);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _notifySizeChanged());
    return Container(key: _key, child: widget.child);
  }
}
