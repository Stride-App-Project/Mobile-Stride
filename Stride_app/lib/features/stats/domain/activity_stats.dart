import '../../activity/domain/activity.dart';

class PeriodTotals {
  const PeriodTotals({
    required this.distanceKm,
    required this.durationSec,
    required this.calories,
    required this.count,
  });

  final double distanceKm;
  final int durationSec;
  final int calories;
  final int count;
}

class ActivityStats {
  ActivityStats._();

  /// Senin pukul 00.00 pada minggu tanggal [d]
  static DateTime weekStart(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - 1));

  /// Aktivitas dengan waktu mulai di [start] sampai sebelum [endExclusive]
  static List<Activity> between(
      List<Activity> all,
      DateTime start,
      DateTime endExclusive,
      ) =>
      all
          .where((a) =>
      !a.startedAt.isBefore(start) && a.startedAt.isBefore(endExclusive))
          .toList();

  static PeriodTotals totals(List<Activity> items) {
    var km = 0.0, sec = 0, kcal = 0;
    for (final a in items) {
      km += a.distanceKm;
      sec += a.durationSec;
      kcal += a.calories;
    }
    return PeriodTotals(
      distanceKm: km,
      durationSec: sec,
      calories: kcal,
      count: items.length,
    );
  }

  /// 7 angka jarak (km), Senin sampai Minggu
  static List<double> dailyDistance(List<Activity> weekItems, DateTime start) {
    final out = List<double>.filled(7, 0);
    for (final a in weekItems) {
      final day = DateTime(a.startedAt.year, a.startedAt.month, a.startedAt.day);
      final i = day.difference(DateTime(start.year, start.month, start.day)).inDays;
      if (i >= 0 && i < 7) out[i] += a.distanceKm;
    }
    return out;
  }

  /// Jarak per minggu kalender dalam satu bulan
  static List<double> weeklyDistanceInMonth(
      List<Activity> monthItems,
      DateTime monthStart,
      ) {
    final offset = monthStart.weekday - 1;
    final daysInMonth = DateTime(monthStart.year, monthStart.month + 1, 0).day;
    final weeks = ((daysInMonth - 1 + offset) ~/ 7) + 1;
    final out = List<double>.filled(weeks, 0);
    for (final a in monthItems) {
      final i = (a.startedAt.day - 1 + offset) ~/ 7;
      if (i >= 0 && i < weeks) out[i] += a.distanceKm;
    }
    return out;
  }
}