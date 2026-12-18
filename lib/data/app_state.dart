import 'dart:math';

import 'package:flutter/foundation.dart';

/// حالة بسيطة تُحفظ أثناء تشغيل التطبيق فقط.
class AppState {
  AppState._();

  static final ValueNotifier<String> displayName =
      ValueNotifier<String>('ضيف بثّي');

  static final ValueNotifier<int> coins = ValueNotifier<int>(1250);

  static final String userId =
      'user_${Random().nextInt(900000) + 100000}';
}

String formatCoins(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
