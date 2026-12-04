import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../home/widgets/recent_activity_tile.dart';
import '../data/activity_repository.dart';
import '../domain/activity.dart';
import 'activity_detail_screen.dart';

class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({super.key});

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  ActivityType? _filter; // null = Semua

  String _monthKey(DateTime d) => '${d.year}-${d.month}';

  List<Widget> _buildGroups(BuildContext context, List<Activity> items) {
    final counts = <String, int>{};
    for (final a in items) {
      counts.update(_monthKey(a.startedAt), (v) => v + 1, ifAbsent: () => 1);
    }

    final widgets = <Widget>[];
    String? currentKey;
    for (final a in items) {
      final key = _monthKey(a.startedAt);
      if (key != currentKey) {
        currentKey = key;
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: widgets.isEmpty ? 0 : 8, bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Formatters.monthYear(a.startedAt),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  '${counts[key]} aktivitas',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textGrey),
                ),
              ],
            ),
          ),
        );
      }
      widgets.add(
        RecentActivityTile(
          activity: a,
          dateText: Formatters.shortDate(a.startedAt),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ActivityDetailScreen(activity: a),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: ActivityRepository.instance,
        builder: (context, _) {
          final all = ActivityRepository.instance.all;
          final items =
          all.where((a) => _filter == null || a.type == _filter).toList();

          // Ringkasan bulan terbaru dari daftar yang tampil
          double monthKm = 0;
          int monthSec = 0;
          if (items.isNotEmpty) {
            final latest = _monthKey(items.first.startedAt);
            for (final a in items.where((a) => _monthKey(a.startedAt) == latest)) {
              monthKm += a.distanceKm;
              monthSec += a.durationSec;
            }
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat aktivitas',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // TODO: filter berdasarkan tanggal
                    },
                    icon: const Icon(Icons.calendar_today_outlined,
                        size: 20, color: AppColors.textDark),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Setiap jejak punya cerita.',
                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _FilterChip(
                      label: 'Semua',
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                  ),
                  for (final t in ActivityType.values) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: _FilterChip(
                        label: t.shortLabel,
                        selected: _filter == t,
                        onTap: () => setState(() => _filter = t),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      'Belum ada aktivitas di sini.',
                      style:
                      TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                  ),
                )
              else ...[
                ..._buildGroups(context, items),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEFE6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.flag_outlined,
                            size: 16, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${Formatters.distanceShort(monthKm)} perjalanan bulan ini',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${Formatters.durationShort(monthSec)} bergerak. Teruskan langkahmu!',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'Semua jejakmu sudah ditampilkan.',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}