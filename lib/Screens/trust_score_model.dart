class TrustRecord {
  final String peerName;
  final Duration chatDuration;
  final int? givenScore; // null olabilmesi için int? yapıldı
  final int receivedScore;

  const TrustRecord({
    required this.peerName,
    required this.chatDuration,
    this.givenScore,
    this.receivedScore = 0,
  });

  bool get canRate => chatDuration.inDays >= 3;

  Duration get remainingTime {
    const required = Duration(days: 3);
    if (chatDuration >= required) return Duration.zero;
    return required - chatDuration;
  }

  TrustRecord copyWith({
    String? peerName,
    Duration? chatDuration,
    int? givenScore,
    int? receivedScore,
  }) {
    return TrustRecord(
      peerName: peerName ?? this.peerName,
      chatDuration: chatDuration ?? this.chatDuration,
      givenScore: givenScore ?? this.givenScore,
      receivedScore: receivedScore ?? this.receivedScore,
    );
  }
}

class TrustScoreStore {
  TrustScoreStore._();
  static final TrustScoreStore instance = TrustScoreStore._();

  int baseTrustScore = 100;

  final List<TrustRecord> records = [
    const TrustRecord(
      peerName: 'Gece Kuşu',
      chatDuration: Duration(days: 4, hours: 6),
      receivedScore: 5,
    ),
    const TrustRecord(
      peerName: 'Sessiz Liman',
      chatDuration: Duration(days: 1, hours: 14),
      receivedScore: 3,
    ),
  ];

  int get totalTrustScore {
    int sum = baseTrustScore;
    for (final r in records) {
      sum += r.receivedScore;
      if (r.givenScore != null) {
        sum += r.givenScore!;
      }
    }
    return sum;
  }

  void ratePeer(String peerName, int score) {
    final index = records.indexWhere((r) => r.peerName == peerName);
    if (index == -1) return;
    if (!records[index].canRate) return;

    records[index] = records[index].copyWith(givenScore: score);
  }
}
