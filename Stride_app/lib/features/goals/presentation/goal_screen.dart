import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/primary_button.dart';
import '../../activity/data/activity_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../stats/domain/activity_stats.dart';
import '../data/goal_repository.dart';

class GoalScreen extends StatelessWidget {
  const GoalScreen({super.key});

  static final _goalListenable = Listenable.merge([
    ActivityRepository.instance,
    GoalRepository.instance,
    ProfileRepository.instance,
  ]);

  Future<void> _editTarget(BuildContext context) async {
    final c = TextEditingController(
      text: Formatters.compactKm(GoalRepository.instance.weeklyTargetKm),
    );
    final formKey = GlobalKey<FormState>();
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah target mingguan'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: const InputDecoration(suffixText: 'km'),
            validator: (v) =>
                Validators.number(v, label: 'Target', min: 1, max: 1000),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(
                ctx,
                double.parse(c.text.trim().replaceAll(',', '.')),
              );
            },
            child: const Text('Simpan',
                style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    c.dispose();
    if (value != null) GoalRepository.instance.setTarget(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _goalListenable,
          builder: (context, _) {
            final now = DateTime.now();
            final ws = ActivityStats.weekStart(now);
            final we = DateTime(ws.year, ws.month, ws.day + 7);
            final km = ActivityStats.totals(
              ActivityStats.between(ActivityRepository.instance.all, ws, we),
            ).distanceKm;
            final target = GoalRepository.instance.weeklyTargetKm;
            final pct = target > 0 ? (km / target).clamp(0.0, 1.0).toDouble() : 0.0;
            final remaining = math.max(0.0, target - km);
            final first = ProfileRepository.instance.name.split(' ').first;

            final heading = pct >= 1
                ? 'Target tercapai, $first!'
                : pct == 0
                ? 'Yuk mulai, $first!'
                : 'Sedikit lagi, $first!';

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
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
                            'Target pribadi',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        heading,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Setiap kilometer membawamu lebih dekat.',
                        style:
                        TextStyle(fontSize: 12, color: AppColors.textGrey),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Text(
                              Formatters.dateRange(
                                ws,
                                DateTime(ws.year, ws.month, ws.day + 6),
                              ),
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: 170,
                              height: 170,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(170, 170),
                                    painter: _RingPainter(pct),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${(pct * 100).round()}%',
                                        style: const TextStyle(
                                          fontSize: 34,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                          letterSpacing: -1,
                                        ),
                                      ),
                                      const Text(
                                        'target tercapai',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textGrey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '${Formatters.compactKm(km)} dari ${Formatters.compactKm(target)} km',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const Text(
                              'Target jarak mingguan',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                            const SizedBox(height: 14),
                            const Divider(height: 1, color: AppColors.border),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _Mini(
                                  value: '${Formatters.compactKm(km)} km',
                                  label: 'Sudah ditempuh',
                                  align: CrossAxisAlignment.start,
                                ),
                                _Mini(
                                  value: '${Formatters.compactKm(remaining)} km',
                                  label: 'Sisa target',
                                  align: CrossAxisAlignment.end,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEFE6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                        ? 'Target minggu ini sudah tercapai.'
                                        : '${Formatters.compactKm(remaining)} km lagi menuju targetmu.',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pct >= 1
                                        ? 'Hebat! Pertahankan ritmemu.'
                                        : 'Jaga ritmemu. Lari, jalan, atau bersepeda, semua jejak ikut dihitung.',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      height: 1.5,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(
                    children: [
                      PrimaryButton(
                        label: 'Ubah Target',
                        onPressed: () => _editTarget(context),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Target dimulai ulang setiap Senin.',
                        style:
                        TextStyle(fontSize: 11, color: AppColors.textGrey),
                      ),
                    ],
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

class _Mini extends StatelessWidget {
  const _Mini({
    required this.value,
    required this.label,
    this.align = CrossAxisAlignment.center,
  });
  final String value;
  final String label;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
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
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}