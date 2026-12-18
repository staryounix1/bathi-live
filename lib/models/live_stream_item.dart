import 'package:material_ui/material_ui.dart';

class LiveStreamItem {
  const LiveStreamItem({
    required this.id,
    required this.hostName,
    required this.title,
    required this.category,
    required this.viewers,
    required this.gradient,
    required this.emoji,
    this.verified = false,
  });

  final String id;
  final String hostName;
  final String title;
  final String category;
  final int viewers;
  final List<Color> gradient;
  final String emoji;
  final bool verified;
}

String formatViewers(int count) {
  if (count >= 1000000) {
    return '${(count / 1000000).toStringAsFixed(1)} مليون';
  }
  if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(1)} ألف';
  }
  return '$count';
}
