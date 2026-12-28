import 'dart:convert';
import 'package:http/http.dart' as http;

class DertCoinWalletModel {
  final int userId;
  final int activeDays;
  final int coinBalance;
  final String lastVisitDate;
  final String? updatedAt;

  DertCoinWalletModel({
    required this.userId,
    required this.activeDays,
    required this.coinBalance,
    required this.lastVisitDate,
    this.updatedAt,
  });

  factory DertCoinWalletModel.fromJson(Map<String, dynamic> json) {
    return DertCoinWalletModel(
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      activeDays: (json['activeDays'] as num?)?.toInt() ?? 0,
      coinBalance: (json['coinBalance'] as num?)?.toInt() ?? 0,
      lastVisitDate: json['lastVisitDate']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString(),
    );
  }
}

class DertCoinDailyLogModel {
  final int id;
  final int userId;
  final String visitDate;
  final int coinDelta;
  final String? createdAt;

  DertCoinDailyLogModel({
    required this.id,
    required this.userId,
    required this.visitDate,
    required this.coinDelta,
    this.createdAt,
  });

  factory DertCoinDailyLogModel.fromJson(Map<String, dynamic> json) {
    return DertCoinDailyLogModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      visitDate: json['visitDate']?.toString() ?? '',
      coinDelta: (json['coinDelta'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt']?.toString(),
    );
  }
}

class DertCoinStatsResponse {
  final int userId;
  final DertCoinWalletModel? wallet;
  final List<DertCoinDailyLogModel> recentLogs;

  DertCoinStatsResponse({
    required this.userId,
    required this.wallet,
    required this.recentLogs,
  });

  factory DertCoinStatsResponse.fromJson(Map<String, dynamic> json) {
    final logsJson = json['recentLogs'] as List<dynamic>? ?? [];
    final parsedLogs = <DertCoinDailyLogModel>[];

    for (final item in logsJson) {
      if (item is Map<String, dynamic>) {
        parsedLogs.add(DertCoinDailyLogModel.fromJson(item));
      }
    }

    return DertCoinStatsResponse(
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      wallet: json['wallet'] is Map<String, dynamic>
          ? DertCoinWalletModel.fromJson(json['wallet'] as Map<String, dynamic>)
          : null,
      recentLogs: parsedLogs,
    );
  }
}

class DailyVisitResponse {
  final bool alreadyVisitedToday;
  final int earnedCoins;
  final DertCoinWalletModel? wallet;

  DailyVisitResponse({
    required this.alreadyVisitedToday,
    required this.earnedCoins,
    required this.wallet,
  });

  factory DailyVisitResponse.fromJson(Map<String, dynamic> json) {
    return DailyVisitResponse(
      alreadyVisitedToday: json['alreadyVisitedToday'] == true,
      earnedCoins: (json['earnedCoins'] as num?)?.toInt() ?? 0,
      wallet: json['wallet'] is Map<String, dynamic>
          ? DertCoinWalletModel.fromJson(json['wallet'] as Map<String, dynamic>)
          : null,
    );
  }
}

class DertCoinService {
  final String baseUrl;
  final http.Client _client;

  DertCoinService({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  Future<DertCoinStatsResponse> fetchStats(int userId) async {
    final uri = Uri.parse(
      '$baseUrl/api/dertcoin/stats',
    ).replace(queryParameters: {'userId': userId.toString()});

    final response = await _client.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return DertCoinStatsResponse.fromJson(decoded);
    }

    throw Exception(
      'DertCoin istatistikleri alınamadı (${response.statusCode}): ${response.body}',
    );
  }

  Future<DailyVisitResponse> recordDailyVisit(int userId) async {
    final uri = Uri.parse('$baseUrl/api/dertcoin/daily-visit');

    final response = await _client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'userId': userId}),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return DailyVisitResponse.fromJson(decoded);
    }

    throw Exception(
      'Günlük ziyaret kaydedilemedi (${response.statusCode}): ${response.body}',
    );
  }

  void dispose() {
    _client.close();
  }
}
