class Formatters {
  Formatters._();

  static const _days = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];
  static const _monthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  static const _monthsFull = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// 5.2 -> "5,20"
  static String distance(double km) =>
      km.toStringAsFixed(2).replaceAll('.', ',');

  /// 5.2 -> "5,2 km"
  static String distanceShort(double km) =>
      '${km.toStringAsFixed(1).replaceAll('.', ',')} km';

  /// 1925 detik -> "32:05", 3725 detik -> "1:02:05"
  static String duration(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    return h > 0 ? '$h:${_two(m)}:${_two(s)}' : '${_two(m)}:${_two(s)}';
  }

  /// 1920 detik -> "32m", 3900 detik -> "1j 05m"
  static String durationShort(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    return h > 0 ? '${h}j ${_two(m)}m' : '${m}m';
  }

  /// 369 detik/km -> "6:09"
  static String pace(int secondsPerKm) {
    if (secondsPerKm <= 0) return '0:00';
    final m = secondsPerKm ~/ 60;
    final s = secondsPerKm % 60;
    return '$m:${_two(s)}';
  }

  /// 243 detik/km -> "14,8" (km/jam)
  static String speed(int secondsPerKm) {
    if (secondsPerKm <= 0) return '0,0';
    return (3600 / secondsPerKm).toStringAsFixed(1).replaceAll('.', ',');
  }

  /// "06.12"
  static String time(DateTime d) => '${_two(d.hour)}.${_two(d.minute)}';

  /// "Hari ini · 06.12", "Kemarin · 07.05", "Jumat, 23 Okt · 16.30"
  static String relativeDate(DateTime d, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Hari ini · ${time(d)}';
    if (diff == 1) return 'Kemarin · ${time(d)}';
    return '${_days[d.weekday - 1]}, ${d.day} ${_monthsShort[d.month - 1]} · ${time(d)}';
  }

  /// "Minggu, 25 Oktober 2026 · 06.12"
  static String fullDate(DateTime d) =>
      '${_days[d.weekday - 1]}, ${d.day} ${_monthsFull[d.month - 1]} ${d.year} · ${time(d)}';

  /// "25 Okt 2026 · 06.12"
  static String shortDate(DateTime d) =>
      '${d.day} ${_monthsShort[d.month - 1]} ${d.year} · ${time(d)}';

  /// "25 Okt 2026"
  static String dayMonthYear(DateTime d) =>
      '${d.day} ${_monthsShort[d.month - 1]} ${d.year}';

  /// "Oktober 2026"
  static String monthYear(DateTime d) => '${_monthsFull[d.month - 1]} ${d.year}';

  /// pagi / siang / sore / malam
  static String partOfDay(DateTime d) {
    if (d.hour < 11) return 'pagi';
    if (d.hour < 15) return 'siang';
    if (d.hour < 18) return 'sore';
    return 'malam';
  }


  static const weekdayShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  /// "19–25 Okt 2026" atau "26 Okt–1 Nov 2026"
  static String dateRange(DateTime start, DateTime end) {
    if (start.month == end.month && start.year == end.year) {
      return '${start.day}–${end.day} ${_monthsShort[end.month - 1]} ${end.year}';
    }
    return '${start.day} ${_monthsShort[start.month - 1]}–'
        '${end.day} ${_monthsShort[end.month - 1]} ${end.year}';
  }

  /// "30 Oktober 2026"
  static String longDate(DateTime d) =>
      '${d.day} ${_monthsFull[d.month - 1]} ${d.year}';

  /// 12.0 -> "12", 5.2 -> "5,2"
  static String compact(double v) => v == v.roundToDouble()
      ? v.toInt().toString()
      : v.toStringAsFixed(1).replaceAll('.', ',');

  /// Dibulatkan 1 desimal lalu dipadatkan: 7.9999 -> "8", 12.04 -> "12"
  static String compactKm(double v) => compact(double.parse(v.toStringAsFixed(1)));
}