import 'activity.dart';

/// Estimasi kalori = MET x berat badan (kg) x durasi (jam).
/// Angka MET adalah nilai rata-rata umum, bukan pengukuran.
class CalorieEstimator {
  CalorieEstimator._();

  static int estimate({
    required ActivityType type,
    required int durationSec,
    required double weightKg,
  }) {
    final met = switch (type) {
      ActivityType.lari => 9.8,
      ActivityType.jalan => 3.8,
      ActivityType.sepeda => 7.5,
    };
    return (met * weightKg * durationSec / 3600).round();
  }
}