import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/simple_toast.dart';

class APIErrorDialog {
  static void handleAPICallSuccess() {
    showSimpleToast(
      AppNavigator.rootContext,
      'API 调用成功',
      duration: const Duration(seconds: 2),
    );
  }

  static void handleAPICallFailed(Object error) {
    if (error is PlatformException) {
      showSimpleToast(
        AppNavigator.rootContext,
        'API 调用失败，错误：${error.code}: ${error.message}',
        duration: const Duration(seconds: 5),
      );
    } else {
      print('未知错误: $error');
    }
  }
}
