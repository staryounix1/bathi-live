/// مفاتيح شركة ZEGOCLOUD — عدّل هذه القيم فقط عند توفرها.
///
/// تجدها في لوحة تحكم ZEGOCLOUD:
/// Project Management > Project Settings > AppID / AppSign
class AppKeys {
  AppKeys._();

  /// معرّف التطبيق (AppID) الخاص بشركتك.
  static const int zegoAppId = 1662006448;

  /// مفتاح التطبيق (AppSign) الخاص بشركتك.
  static const String zegoAppSign = String.fromEnvironment('ZEGO_APP_SIGN');

  /// مفتاح الخادم (Server Secret) — للخادم فقط، لا يُستخدم داخل التطبيق.
  static const String zegoServerSecret = '';

  /// هل أُضيفت مفاتيح الشركة بعد؟
  static bool get isZegoConfigured =>
      zegoAppId > 0 && zegoAppSign.trim().isNotEmpty;
}
