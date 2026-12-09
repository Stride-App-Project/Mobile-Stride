import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../activity/data/activity_repository.dart';
import '../../activity/presentation/manual_input_screen.dart';
import '../../goals/data/goal_repository.dart';
import '../../goals/presentation/goal_screen.dart';
import '../../stats/domain/activity_stats.dart';
import '../../stats/presentation/stats_screen.dart';
import '../data/profile_repository.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static final _profileListenable = Listenable.merge([
    ProfileRepository.instance,
    ActivityRepository.instance,
    GoalRepository.instance,
  ]);

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _profileListenable,
        builder: (context, _) {
          final profile = ProfileRepository.instance;
          final all = ActivityRepository.instance.all;
          final total = ActivityStats.totals(all);

          final now = DateTime.now();
          final ws = ActivityStats.weekStart(now);
          final weekKm = ActivityStats.totals(
            ActivityStats.between(
              all,
              ws,
              DateTime(ws.year, ws.month, ws.day + 7),
            ),
          ).distanceKm;
          final target = GoalRepository.instance.weeklyTargetKm;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              Center(child: UserAvatar(name: profile.name, size: 96)),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  profile.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Center(
                child: Text(
                  profile.email,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textGrey),
                ),
              ),
              const SizedBox(height: 2),
              Center(
                child: Text(
                  'Bergabung sejak ${Formatters.monthYear(profile.joinedAt)}',
                  style: const TextStyle(fontSize: 10, color: AppColors.hint),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Edit Profil',
                onPressed: () => _open(context, const EditProfileScreen()),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jejak sejauh ini',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _BigStat(
                          value: Formatters.compactKm(total.distanceKm),
                          unit: 'km',
                          label: 'Total jarak',
                        ),
                        _BigStat(
                          value: '${total.count}',
                          label: 'Total aktivitas',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    _MenuRow(
                      icon: Icons.bar_chart_rounded,
                      title: 'Ringkasan aktivitas',
                      subtitle: 'Lihat perkembangan minggu dan bulan',
                      onTap: () => _open(context, const StatsScreen()),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuRow(
                      icon: Icons.flag_outlined,
                      title: 'Target pribadi',
                      subtitle:
                      '${Formatters.compactKm(weekKm)} dari ${Formatters.compactKm(target)} km minggu ini',
                      onTap: () => _open(context, const GoalScreen()),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuRow(
                      icon: Icons.edit_calendar_outlined,
                      title: 'Input manual aktivitas',
                      subtitle: 'Catat aktivitas tanpa GPS',
                      onTap: () => _open(context, const ManualInputScreen()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Langkah kecil, cerita besar.',
                  style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

final _cardDecoration = BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.border),
);

class _BigStat extends StatelessWidget {
  const _BigStat({required this.value, required this.label, this.unit});
  final String value;
  final String? unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                letterSpacing: -0.5,
              ),
              children: [
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textGrey,
                    ),
                  ),
              ],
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

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}