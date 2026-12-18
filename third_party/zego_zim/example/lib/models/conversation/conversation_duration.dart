String formatMessageDestructDuration(int seconds, {bool compact = false}) {
  if (seconds <= 0) return compact ? 'Off' : '关闭';
  if (seconds < 60) return compact ? '${seconds}s' : '$seconds 秒';
  if (seconds % 86400 == 0) {
    final days = seconds ~/ 86400;
    return compact ? '${days}d' : '$days 天';
  }
  if (seconds % 3600 == 0) {
    final hours = seconds ~/ 3600;
    return compact ? '${hours}h' : '$hours 小时';
  }
  if (seconds % 60 == 0) {
    final minutes = seconds ~/ 60;
    return compact ? '${minutes}m' : '$minutes 分钟';
  }
  return compact ? '${seconds}s' : '$seconds 秒';
}
