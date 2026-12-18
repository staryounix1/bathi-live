import 'package:zego_zim/zego_zim.dart';

class MsgWrapper {
  ZIMMessage message;
  String name;
  String avatar;
  MsgWrapper({
    required this.name,
    required this.avatar,
    required this.message,
  }) {}
}
