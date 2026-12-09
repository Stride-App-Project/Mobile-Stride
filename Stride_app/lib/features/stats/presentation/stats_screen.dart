import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../activity/data/activity_repository.dart';
import '../../goals/data/goal_repository.dart';
import '../../goals/presentation/goal_screen.dart';
import '../domain/activity_stats.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _month = false;
  int _offset = 0; // 0 = sekarang, -1 = sebelumnya, dst.

  static final _statsListenable = Listenable.merge([
    ActivityRepository.instance,
    GoalRepository.instance,
  ]);

  DateTime get _start {
    final now = DateTime.now();
    if (_month) return DateTime(now.year, now.month + _offset);
    final base = ActivityStats.weekStart(now);
    return DateTime(base.year, base.month, base.day + 7 * _offset);
  }

  DateTime get _endExclusive => _month
      ? DateTime(_start.year, _start.month + 1)
      : DateTime(_start.year, _start.month, _start.day + 7);

  String get _rangeLabel => _month
      ? Formatters.monthYear(_start)
      : Formatters.dateRange(
    _start,
    DateTime(_start.year, _start.month, _start.day + 6),
  );

  String get _relativeLabel {
    final unit = _month ? 'Bulan' : 'Minggu';
    if (_offset == 0) return '$unit ini';
    if (_offset == -1) return '$unit lalu';
    return '${-_offset} ${unit.toLowerCase()} lalu';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _statsListenable,
          builder: (context, _) {
            final items = ActivityStats.between(
              ActivityRepository.instance.all,
              _start,
              _endExclusive,
            );
            final t = ActivityStats.totals(items);
            final values = _month
                ? ActivityStats.weeklyDistanceInMonth(items, _start)
                : ActivityStats.dailyDistance(items, _start);
            final labels = _month
                ? [for (var i = 1; i <= values.length; i++) 'M$i']
                : Formatters.weekdayShort;

            final target = GoalRepository.instance.weeklyTargetKm;
            final pct = target > 0 ? (t.distanceKm / target) : 0.0;
            final remaining = math.max(0.0, target - t.distanceKm);
            final nounNow = _month ? 'bulan' : 'minggu';

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.arrow_back,
                            size: 20, color: AppColors.textDark),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Ringkasan aktivitas',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Segmented(
                  month: _month,
                  onChanged: (m) => setState(() {
                    _month = m;
                    _offset = 0;
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _offset--),
                      icon: const Icon(Icons.chevron_left,
                          color: AppColors.textGrey),
                    ),
                    Column(
                      children: [
                        Text(
                          _rangeLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          _relativeLabel,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed:
                      _offset == 0 ? null : () => setState(() => _offset++),
                      icon: Icon(
                        Icons.chevron_right,
                        color: _offset == 0
                            ? AppColors.border
                            : AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _month ? 'Jarak per minggu' : 'Jarak per hari',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const Text(
                            'km',
                            style: TextStyle(
                                fontSize: 10, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _BarChart(values: values, labels: labels),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Semua jenis aktivitas',
                            style: TextStyle(
                                fontSize: 10, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _offset == 0
                            ? '${_month ? 'Bulan' : 'Minggu'} ini dalam angka'
                            : 'Dalam angka',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        Formatters.distanceShort(t.distanceKm),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Text(
                        'Total jarak',
                        style:
                        TextStyle(fontSize: 11, color: AppColors.textGrey),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _Number(
                            value: Formatters.durationShort(t.durationSec),
                            label: 'Total durasi',
                          ),
                          _Number(
                            value: '${t.calories} kkal',
                            label: 'Estimasi kalori',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!_month) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const GoalScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEFE6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.flag_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pct >= 1
                                      ? 'Target $nounNow tercapai'
                                      : '${(pct * 100).round()}% target $nounNow tercapai',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  pct >= 1
                                      ? '${Formatters.compactKm(t.distanceKm)} dari ${Formatters.compactKm(target)} km · Hebat!'
                                      : '${Formatters.compactKm(t.distanceKm)} dari ${Formatters.compactKm(target)} km · Sisa ${Formatters.compactKm(remaining)} km lagi',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textGrey),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              size: 18, color: AppColors.textGrey),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  '${t.count} aktivitas tercatat '
                      '${_offset == 0 ? '$nounNow ini' : 'pada periode ini'}. '
                      'Estimasi kalori berdasarkan jenis aktivitas dan berat badanmu.',
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.5,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

final _card = BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.border),
);

class _Segmented extends StatelessWidget {
  const _Segmented({required this.month, required this.onChanged});
  final bool month;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool selected, VoidCallback onTap) => Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textGrey,
            ),
          ),
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE9ECEF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          tab('Minggu', !month, () => onChanged(false)),
          tab('Bulan', month, () => onChanged(true)),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

/// Grafik batang sederhana (tanpa paket tambahan)
class _BarChart extends StatelessWidget {
  const _BarChart({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;

  static const _plotH = 120.0;
  static const _head = 18.0;
  static const _axisW = 28.0;

  static double _stepFor(double maxV) {
    const steps = [1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0, 200.0, 500.0, 1000.0];
    for (final s in steps) {
      if ((maxV / s).ceil() <= 4) return s;
    }
    return 1000;
  }

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<double>(0, (a, b) => a > b ? a : b);
    final step = _stepFor(maxV);
    final intervals = math.max(2, (maxV / step).ceil());
    final niceMax = step * intervals;

    return Column(
      children: [
        SizedBox(
          height: _plotH + _head,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _axisW,
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i <= intervals; i++)
                      Positioned(
                        left: 0,
                        bottom: i * step / niceMax * _plotH - 6,
                        child: Text(
                          Formatters.compact(i * step),
                          style: const TextStyle(
                              fontSize: 9, color: AppColors.textGrey),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    for (var i = 0; i <= intervals; i++)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: i * step / niceMax * _plotH,
                        child: Container(height: 1, color: AppColors.border),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final v in values)
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    Formatters.compact(v),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    width: 18,
                                    height: v / niceMax * _plotH,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const SizedBox(width: _axisW),
            for (final l in labels)
              Expanded(
                child: Center(
                  child: Text(
                    l,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textGrey),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}