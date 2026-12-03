import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/stride_logo.dart';
import '../../activity/data/activity_repository.dart';
import '../../activity/presentation/activity_detail_screen.dart';
import '../../auth/data/auth_repository.dart';
import '../../tracking/presentation/select_activity_screen.dart';
import '../widgets/recent_activity_tile.dart';
import '../widgets/weekly_summary_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onSeeAll});

  /// Dipanggil saat "Lihat semua" ditekan (pindah ke tab Aktivitas)
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const StrideLogo(label: 'Stride'),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.notifications_none,
                          size: 22, color: AppColors.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Halo, ${AuthRepository.instance.currentUser?.name ?? 'Rina'}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Langkah kecil, cerita besar. Yuk, bergerak!',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
                const SizedBox(height: 16),
                const WeeklySummaryCard(
                  dateRange: '19–25 Okt 2026',
                  totalDistance: '24,8',
                  duration: '2j 42m',
                  activityCount: '3',
                  targetPercent: 0.83,
                  targetKm: '30',
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Aktivitas terakhir',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    GestureDetector(
                      onTap: onSeeAll,
                      child: const Text(
                        'Lihat semua +',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListenableBuilder(
                  listenable: ActivityRepository.instance,
                  builder: (context, _) {
                    final recent =
                    ActivityRepository.instance.all.take(3).toList();
                    if (recent.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Belum ada aktivitas. Yuk, mulai yang pertama!',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textGrey),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final a in recent)
                          RecentActivityTile(
                            activity: a,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ActivityDetailScreen(activity: a),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          // Tombol tetap di bawah, di atas bottom navigation
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Column(
              children: [
                PrimaryButton(
                  label: 'Mulai Aktivitas',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SelectActivityScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.my_location,
                        size: 11, color: AppColors.textGrey),
                    SizedBox(width: 4),
                    Text(
                      'Siap rekam jejak baru?',
                      style:
                      TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}