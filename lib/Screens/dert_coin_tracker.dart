import 'package:dertbuddy/services/dert_coin_service.dart';

class DertCoinStats {
  final int activeDays;
  final int coinBalance;

  const DertCoinStats({required this.activeDays, required this.coinBalance});
}

class DertCoinTracker {
  static const String baseUrl = 'http://localhost:5005';
  static const int defaultUserId = 2;

  static final DertCoinService _service = DertCoinService(baseUrl: baseUrl);

  static Future<DertCoinStats> getStats({int userId = defaultUserId}) async {
    final stats = await _service.fetchStats(userId);
    final wallet = stats.wallet;

    return DertCoinStats(
      activeDays: wallet?.activeDays ?? 1,
      coinBalance: wallet?.coinBalance ?? 1,
    );
  }

  static Future<DertCoinStats> recordDailyVisitAndGetStats({
    int userId = defaultUserId,
  }) async {
    final visitResult = await _service.recordDailyVisit(userId);
    final wallet = visitResult.wallet;

    if (wallet != null) {
      return DertCoinStats(
        activeDays: wallet.activeDays,
        coinBalance: wallet.coinBalance,
      );
    }

    return getStats(userId: userId);
  }
}
