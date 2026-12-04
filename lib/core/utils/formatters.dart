class Formatters {
  Formatters._();

  /// 5.2 -> "5,20"
  static String distance(double km) =>
      km.toStringAsFixed(2).replaceAll('.', ',');

  /// 1925 detik -> "32:05", 3725 detik -> "1:02:05"
  static String duration(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  /// 369 detik/km -> "6:09"
  static String pace(int secondsPerKm) {
    final m = secondsPerKm ~/ 60;
    final s = secondsPerKm % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// 243 detik/km -> "14,8" (km/jam)
  static String speed(int secondsPerKm) =>
      (3600 / secondsPerKm).toStringAsFixed(1).replaceAll('.', ',');
}