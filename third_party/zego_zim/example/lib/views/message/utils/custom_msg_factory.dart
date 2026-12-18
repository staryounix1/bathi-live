import 'dart:convert';
import 'dart:math';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';

/// 🎯 自定义消息工厂类
/// 用于快速创建不同类型（subType）的 ZIMCustomMessage
class CustomMsgFactory {
  static final _random = Random();

  /// ✅ 1️⃣ 礼物消息
  static ZIMCustomMessage gift({
    String senderName = '匿名用户',
    String giftName = '跑车',
    String iconUrl = 'https://cdn.toofun.app/gifts/car.png',
  }) {
    final data = {
      "type": "gift",
      "title": "🎁 ${senderName}送出礼物",
      "desc": "$senderName 送出了 $giftName",
      //"icon": iconUrl,
      "extra": {"gift_name": giftName, "gift_id": _random.nextInt(10000)},
    };

    return ZIMCustomMessage(
      message: jsonEncode(data),
      searchedContent: "送出礼物",
      subType: 1,
    );
  }

  /// ✅ 2️⃣ 红包消息
  static ZIMCustomMessage redPacket({
    String senderName = '匿名用户',
    double amount = 88.8,
  }) {
    final packetId = "rp_${_random.nextInt(999999)}";
    final data = {
      "type": "red_packet",
      "title": "🧧 $senderName发出一个红包",
      "desc": "快来抢红包！",
      "button": "拆红包",
      //"icon": "https://cdn.toofun.app/icons/red_packet.png",
      "extra": {"packet_id": packetId, "amount": amount},
    };

    return ZIMCustomMessage(
      message: jsonEncode(data),
      searchedContent: "红包",
      subType: 2,
    );
  }

  /// ✅ 3️⃣ 游戏邀请消息
  static ZIMCustomMessage gameInvite({
    String gameName = '水果机',
    String roomId = '123456',
    String senderName = '小明',
  }) {
    final data = {
      "type": "game_invite",
      "title": "🎮 一起来玩$gameName！",
      "desc": "$senderName 的房间号 #$roomId",
      "button": "立即加入",
      //"icon": "https://cdn.toofun.app/games/fruit_machine.png",
      "extra": {"room_id": roomId},
    };

    return ZIMCustomMessage(
      message: jsonEncode(data),
      searchedContent: "游戏邀请",
      subType: 3,
    );
  }

  /// ✅ 4️⃣ 投票互动消息
  static ZIMCustomMessage vote({
    String topic = '你喜欢哪种水果？',
    List<String>? options,
  }) {
    options ??= ["苹果", "香蕉", "葡萄", "西瓜"];

    final data = {
      "type": "vote",
      "title": "📊 今日话题：$topic",
      "desc": "已有 ${_random.nextInt(500)} 人参与投票",
      "button": "去投票",
      "extra": {"options": options},
    };

    return ZIMCustomMessage(
      message: jsonEncode(data),
      searchedContent: "投票",
      subType: 4,
    );
  }

  /// ✅ 5️⃣ CP 邀请消息
  static ZIMCustomMessage cpInvite({String fromUser = '小明'}) {
    final data = {
      "type": "cp_invite",
      "title": "💖 CP 邀请",
      "desc": "$fromUser 想和你结成 CP",
      "button": "接受",
      //"icon": "https://cdn.toofun.app/icons/cp_heart.png",
      "extra": {"from_user": fromUser},
    };

    return ZIMCustomMessage(
      message: jsonEncode(data),
      searchedContent: "CP邀请",
      subType: 5,
    );
  }

  /// 🎲 随机生成一种消息
  static ZIMCustomMessage random({required String senderName}) {
    final type = _random.nextInt(5) + 1;
    switch (type) {
      case 1:
        return gift(
          senderName: senderName,
          giftName: _randomElement(["钻戒", "跑车", "游艇", "香水", "玫瑰", "火箭"]),
        );
      case 2:
        return redPacket(
          senderName: senderName,
          amount: (_random.nextInt(99) + 1).toDouble(),
        );
      case 3:
        return gameInvite(
          gameName: _randomElement(["三角洲行动", "英雄联盟", "炉石传说"]),
          roomId: "R${_random.nextInt(900000) + 100000}",
        );
      case 4:
        return vote(topic: _randomElement(["最想去的国家", "最喜欢的颜色", "最想养的宠物"]));
      case 5:
        return cpInvite(fromUser: senderName);
      default:
        return gift();
    }
  }

  /// 内部随机取元素
  static T _randomElement<T>(List<T> list) {
    return list[_random.nextInt(list.length)];
  }
}
