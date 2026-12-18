import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/admin_models.dart';

/// مخزن حالة الإدارة — يُحفظ أثناء تشغيل التطبيق.
class AdminStore {
  AdminStore._();

  static final ValueNotifier<List<AppUser>> users = ValueNotifier([
    const AppUser(
      id: 'u_1042',
      name: 'نور الشام',
      coins: 18400,
      followers: 48200,
      isVerified: true,
      isSuspended: false,
    ),
    const AppUser(
      id: 'u_2087',
      name: 'أبو حمزة',
      coins: 12150,
      followers: 31500,
      isVerified: true,
      isSuspended: false,
    ),
    const AppUser(
      id: 'u_3190',
      name: 'ريم',
      coins: 6420,
      followers: 9800,
      isVerified: false,
      isSuspended: false,
    ),
    const AppUser(
      id: 'u_4421',
      name: 'خالد التقني',
      coins: 2380,
      followers: 4300,
      isVerified: false,
      isSuspended: false,
    ),
    const AppUser(
      id: 'u_5533',
      name: 'سارة كوفي',
      coins: 960,
      followers: 1750,
      isVerified: false,
      isSuspended: true,
    ),
  ]);

  static final ValueNotifier<List<GiftItem>> gifts = ValueNotifier([
    const GiftItem(id: 'g1', name: 'وردة', emoji: '🌹', price: 10),
    const GiftItem(id: 'g2', name: 'قهوة', emoji: '☕', price: 25),
    const GiftItem(id: 'g3', name: 'قلب', emoji: '💖', price: 50),
    const GiftItem(id: 'g4', name: 'آيس كريم', emoji: '🍦', price: 80),
    const GiftItem(id: 'g5', name: 'جيتار', emoji: '🎸', price: 150),
    const GiftItem(id: 'g6', name: 'تاج', emoji: '👑', price: 500),
    const GiftItem(id: 'g7', name: 'صاروخ', emoji: '🚀', price: 1200),
  ]);

  static final ValueNotifier<List<GiftRecord>> giftHistory = ValueNotifier([]);
  static final ValueNotifier<List<BalanceEntry>> balanceHistory = ValueNotifier(
    [],
  );
  static final ValueNotifier<List<MatchRecord>> matches = ValueNotifier([]);

  static final ValueNotifier<PlatformSettings> settings = ValueNotifier(
    const PlatformSettings(
      allowNewStreams: true,
      allowGifting: true,
      allowMatching: true,
      autoApproveHosts: true,
      maxStreamsPerHost: 2,
    ),
  );

  static final Random _random = Random();
  static int _seq = 0;

  static String _newId(String prefix) =>
      '${prefix}_${++_seq}_${_random.nextInt(9000) + 1000}';

  static void adjustBalance(AppUser user, int delta, String reason) {
    if (delta == 0) return;
    users.value = [
      for (final item in users.value)
        if (item.id == user.id)
          item.copyWith(coins: max(0, item.coins + delta))
        else
          item,
    ];
    balanceHistory.value = [
      BalanceEntry(
        id: _newId('b'),
        userName: user.name,
        amount: delta,
        reason: reason,
        timestamp: DateTime.now(),
      ),
      ...balanceHistory.value,
    ];
  }

  static void toggleSuspend(String userId) {
    users.value = [
      for (final item in users.value)
        if (item.id == userId)
          item.copyWith(isSuspended: !item.isSuspended)
        else
          item,
    ];
  }

  static void toggleVerified(String userId) {
    users.value = [
      for (final item in users.value)
        if (item.id == userId)
          item.copyWith(isVerified: !item.isVerified)
        else
          item,
    ];
  }

  static void addGift({
    required String name,
    required String emoji,
    required int price,
  }) {
    gifts.value = [
      ...gifts.value,
      GiftItem(id: _newId('g'), name: name, emoji: emoji, price: price),
    ];
  }

  static void removeGift(String giftId) {
    gifts.value = [
      for (final item in gifts.value)
        if (item.id != giftId) item,
    ];
  }

  static bool sendGift({
    required GiftItem gift,
    required AppUser recipient,
    required String senderName,
  }) {
    if (recipient.coins < 0) return false;
    giftHistory.value = [
      GiftRecord(
        id: _newId('gh'),
        giftName: gift.name,
        emoji: gift.emoji,
        senderName: senderName,
        recipientName: recipient.name,
        price: gift.price,
        timestamp: DateTime.now(),
      ),
      ...giftHistory.value,
    ];
    users.value = [
      for (final item in users.value)
        if (item.id == recipient.id)
          item.copyWith(coins: item.coins + gift.price)
        else
          item,
    ];
    return true;
  }

  static MatchRecord createMatch({
    required String hostName,
    required String opponentName,
    required String topic,
  }) {
    final record = MatchRecord(
      id: _newId('m'),
      liveId: (100000 + _random.nextInt(900000)).toString(),
      hostName: hostName,
      opponentName: opponentName,
      topic: topic.isEmpty ? 'جلسة مطابقة مباشرة' : topic,
      status: MatchStatus.active,
      timestamp: DateTime.now(),
    );
    matches.value = [record, ...matches.value];
    return record;
  }

  static void updateMatchStatus(String matchId, MatchStatus status) {
    matches.value = [
      for (final item in matches.value)
        if (item.id == matchId) item.copyWith(status: status) else item,
    ];
  }

  static void updateSettings(PlatformSettings next) {
    settings.value = next;
  }
}
