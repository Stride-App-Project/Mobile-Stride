import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/profile_store.dart';
import 'personal_target_screen.dart';

class ActivitySummaryScreen extends StatefulWidget {
  const ActivitySummaryScreen({super.key});

  @override
  State<ActivitySummaryScreen> createState() => _ActivitySummaryScreenState();
}

class _ActivitySummaryScreenState extends State<ActivitySummaryScreen> {
  bool _isMonthly = false;

  static const _monthNames = [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _shortMonthNames = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _rangeLabel(DateTime now) {
    if (_isMonthly) {
      return '${_monthNames[now.month]} ${now.year}';
    }
    final start = now.subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 6));
    if (start.month == end.month) {
      return '${start.day}–${end.day} ${_shortMonthNames[end.month]} ${end.year}';
    }
    return '${start.day} ${_shortMonthNames[start.month]}–${end.day} ${_shortMonthNames[end.month]} ${end.year}';
  }

  @override
  Widget build(BuildContext context) {
    final store = ProfileStore.instance;
    final now = DateTime.now();

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final bars = _isMonthly
            ? const [
          _BarData('M1', 0),
          _BarData('M2', 0),
          _BarData('M3', 0),
          _BarData('M4', 0),
        ]
            : const [
          _BarData('Sen', 0),
          _BarData('Sel', 0),
          _BarData('Rab', 0),
          _BarData('Kam', 0),
          _BarData('Jum', 0),
          _BarData('Sab', 0),
          _BarData('Min', 0),
        ];

        final maxVal = _isMonthly ? 20.0 : 6.0;
        final totalKm = _isMonthly ? 0.0 : store.weeklyDistanceKm;
        final target = store.weeklyTargetKm;
        final pct = target > 0 ? ((totalKm / target) * 100).clamp(0, 100).toInt() : 0;
        final remaining = (target - totalKm).clamp(0, target);
        final calories = (totalKm * store.weightKg).toInt();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Ringkasan aktivitas',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            titleSpacing: 0,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Toggle Minggu / Bulan
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.border.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentButton(
                            label: 'Minggu',
                            selected: !_isMonthly,
                            onTap: () => setState(() => _isMonthly = false),
                          ),
                        ),
                        Expanded(
                          child: _SegmentButton(
                            label: 'Bulan',
                            selected: _isMonthly,
                            onTap: () => setState(() => _isMonthly = true),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Rentang tanggal aktual
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.chevron_left, size: 20, color: AppColors.textGrey),
                      Column(
                        children: [
                          Text(
                            _rangeLabel(now),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isMonthly ? 'Bulan ini' : 'Minggu ini',
                            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                      const Icon(Icons.chevron_right, size: 20, color: AppColors.textGrey),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Kartu Grafik Batang
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isMonthly ? 'Jarak per minggu' : 'Jarak per hari',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const Text(
                              'km',
                              style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 145,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Sumbu Y
                              Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${maxVal.toInt()}',
                                      style: const TextStyle(fontSize: 10, color: AppColors.hint)),
                                  Text('${(maxVal * 2 ~/ 3)}',
                                      style: const TextStyle(fontSize: 10, color: AppColors.hint)),
                                  Text('${(maxVal ~/ 3)}',
                                      style: const TextStyle(fontSize: 10, color: AppColors.hint)),
                                  const Text('0',
                                      style: TextStyle(fontSize: 10, color: AppColors.hint)),
                                  const SizedBox(height: 16),
                                ],
                              ),
                              const SizedBox(width: 10),
                              // Batang grafik
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: bars.map((bar) {
                                    final ratio = (bar.value / maxVal).clamp(0.0, 1.0);
                                    final barHeight = bar.value == 0 ? 3.0 : (ratio * 95);
                                    return Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${bar.value}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: bar.value > 0
                                                ? FontWeight.w700
                                                : FontWeight.w400,
                                            color: bar.value > 0
                                                ? AppColors.textDark
                                                : AppColors.hint,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          width: _isMonthly ? 28 : 18,
                                          height: barHeight,
                                          decoration: BoxDecoration(
                                            color: bar.value > 0
                                                ? AppColors.primary
                                                : AppColors.border,
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          bar.label,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Semua jenis aktivitas',
                              style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Kartu Ringkasan dalam angka
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isMonthly ? 'Bulan ini dalam angka' : 'Minggu ini dalam angka',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${totalKm.toStringAsFixed(1).replaceAll('.', ',')} km',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const Text(
                          'Total jarak',
                          style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: AppColors.border),
                        ),
                        Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '0j 0m',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Total durasi',
                                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$calories kkal',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Estimasi kalori',
                                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Banner Target
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PersonalTargetScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.flag_outlined, size: 18, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$pct% target mingguan tercapai',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${totalKm.toStringAsFixed(0)} dari ${target.toStringAsFixed(0)} km · Sisa ${remaining.toStringAsFixed(0)} km lagi',
                                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${store.totalActivities} aktivitas tercatat. Estimasi kalori berdasarkan jenis aktivitas dan berat badanmu (${store.weightKg.toStringAsFixed(0)} kg).',
                    style: const TextStyle(fontSize: 11, height: 1.4, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BarData {
  const _BarData(this.label, this.value);
  final String label;
  final int value;
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textGrey,
            ),
          ),
        ),
      ),
    );
  }
}