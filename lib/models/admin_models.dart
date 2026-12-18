class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.coins,
    required this.followers,
    required this.isVerified,
    required this.isSuspended,
  });

  final String id;
  final String name;
  final int coins;
  final int followers;
  final bool isVerified;
  final bool isSuspended;

  AppUser copyWith({
    String? name,
    int? coins,
    int? followers,
    bool? isVerified,
    bool? isSuspended,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      coins: coins ?? this.coins,
      followers: followers ?? this.followers,
      isVerified: isVerified ?? this.isVerified,
      isSuspended: isSuspended ?? this.isSuspended,
    );
  }
}

class GiftItem {
  const GiftItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
  });

  final String id;
  final String name;
  final String emoji;
  final int price;
}

class GiftRecord {
  const GiftRecord({
    required this.id,
    required this.giftName,
    required this.emoji,
    required this.senderName,
    required this.recipientName,
    required this.price,
    required this.timestamp,
  });

  final String id;
  final String giftName;
  final String emoji;
  final String senderName;
  final String recipientName;
  final int price;
  final DateTime timestamp;
}

class BalanceEntry {
  const BalanceEntry({
    required this.id,
    required this.userName,
    required this.amount,
    required this.reason,
    required this.timestamp,
  });

  final String id;
  final String userName;
  final int amount;
  final String reason;
  final DateTime timestamp;
}

enum MatchStatus { waiting, active, ended }

class MatchRecord {
  const MatchRecord({
    required this.id,
    required this.liveId,
    required this.hostName,
    required this.opponentName,
    required this.topic,
    required this.status,
    required this.timestamp,
  });

  final String id;
  final String liveId;
  final String hostName;
  final String opponentName;
  final String topic;
  final MatchStatus status;
  final DateTime timestamp;

  MatchRecord copyWith({MatchStatus? status}) {
    return MatchRecord(
      id: id,
      liveId: liveId,
      hostName: hostName,
      opponentName: opponentName,
      topic: topic,
      status: status ?? this.status,
      timestamp: timestamp,
    );
  }
}

class PlatformSettings {
  const PlatformSettings({
    required this.allowNewStreams,
    required this.allowGifting,
    required this.allowMatching,
    required this.autoApproveHosts,
    required this.maxStreamsPerHost,
  });

  final bool allowNewStreams;
  final bool allowGifting;
  final bool allowMatching;
  final bool autoApproveHosts;
  final int maxStreamsPerHost;

  PlatformSettings copyWith({
    bool? allowNewStreams,
    bool? allowGifting,
    bool? allowMatching,
    bool? autoApproveHosts,
    int? maxStreamsPerHost,
  }) {
    return PlatformSettings(
      allowNewStreams: allowNewStreams ?? this.allowNewStreams,
      allowGifting: allowGifting ?? this.allowGifting,
      allowMatching: allowMatching ?? this.allowMatching,
      autoApproveHosts: autoApproveHosts ?? this.autoApproveHosts,
      maxStreamsPerHost: maxStreamsPerHost ?? this.maxStreamsPerHost,
    );
  }
}
