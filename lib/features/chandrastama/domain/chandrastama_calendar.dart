import 'dart:convert';

import 'package:flutter/services.dart';

const _istOffset = Duration(hours: 5, minutes: 30);

class RasiInfo {
  const RasiInfo({
    required this.id,
    required this.englishName,
    required this.tamilName,
    required this.symbol,
    required this.periods,
  });

  final String id;
  final String englishName;
  final String tamilName;
  final String symbol;
  final List<ChandrashtamaPeriod> periods;

  factory RasiInfo.fromJson(Map<String, dynamic> json) {
    return RasiInfo(
      id: json['id'] as String,
      englishName: json['englishName'] as String,
      tamilName: json['tamilName'] as String,
      symbol: json['symbol'] as String,
      periods: (json['periods'] as List<dynamic>)
          .map((period) => ChandrashtamaPeriod.fromJson(
                period as Map<String, dynamic>,
              ))
          .toList(growable: false),
    );
  }
}

class ChandrashtamaPeriod {
  const ChandrashtamaPeriod({required this.startUtc, required this.endUtc});

  final DateTime startUtc;
  final DateTime endUtc;

  factory ChandrashtamaPeriod.fromJson(Map<String, dynamic> json) {
    return ChandrashtamaPeriod(
      startUtc: DateTime.parse(json['start'] as String).toUtc(),
      endUtc: DateTime.parse(json['end'] as String).toUtc(),
    );
  }

  DateTime get startIst => startUtc.add(_istOffset);
  DateTime get endIst => endUtc.add(_istOffset);
}

enum ChandrashtamaStatusKind {
  activeNow,
  laterToday,
  endedToday,
  upcoming,
  noUpcoming,
}

class ChandrashtamaDayStatus {
  const ChandrashtamaDayStatus({
    required this.kind,
    this.period,
    this.nextPeriod,
  });

  final ChandrashtamaStatusKind kind;
  final ChandrashtamaPeriod? period;
  final ChandrashtamaPeriod? nextPeriod;
}

abstract final class ChandrashtamaCalendar {
  static const year = 2027;

  static Future<List<RasiInfo>> load() async {
    final content = await rootBundle.loadString(
      'assets/data/chandrastama_2027.json',
    );
    final decoded = jsonDecode(content) as Map<String, dynamic>;
    return (decoded['signs'] as List<dynamic>)
        .map((sign) => RasiInfo.fromJson(sign as Map<String, dynamic>))
        .toList(growable: false);
  }

  static ChandrashtamaDayStatus statusFor(
    RasiInfo rasi,
    DateTime nowUtc,
  ) {
    ChandrashtamaPeriod? active;
    ChandrashtamaPeriod? today;
    ChandrashtamaPeriod? next;

    final nowIst = nowUtc.add(_istOffset);
    final todayStart = DateTime.utc(nowIst.year, nowIst.month, nowIst.day);
    final tomorrowStart = todayStart.add(const Duration(days: 1));

    for (final period in rasi.periods) {
      if (!nowUtc.isBefore(period.startUtc) && nowUtc.isBefore(period.endUtc)) {
        active = period;
      }

      if (today == null &&
          period.startIst.isBefore(tomorrowStart) &&
          period.endIst.isAfter(todayStart)) {
        today = period;
      }

      if (next == null && period.startUtc.isAfter(nowUtc)) {
        next = period;
      }
    }

    if (active != null) {
      return ChandrashtamaDayStatus(
        kind: ChandrashtamaStatusKind.activeNow,
        period: active,
        nextPeriod: next,
      );
    }

    if (today != null) {
      return ChandrashtamaDayStatus(
        kind: today.startUtc.isAfter(nowUtc)
            ? ChandrashtamaStatusKind.laterToday
            : ChandrashtamaStatusKind.endedToday,
        period: today,
        nextPeriod: next,
      );
    }

    if (next != null) {
      return ChandrashtamaDayStatus(
        kind: ChandrashtamaStatusKind.upcoming,
        period: next,
      );
    }

    return const ChandrashtamaDayStatus(
      kind: ChandrashtamaStatusKind.noUpcoming,
    );
  }
}
