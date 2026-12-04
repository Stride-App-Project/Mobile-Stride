import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/data/profile_store.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _isMonthly = false;

  @override
  Widget build(BuildContext context) {
    final myName = ProfileStore.instance.displayName;
    final myWeeklyKm = ProfileStore.instance.weeklyDistanceKm;

    final top3 = _isMonthly
        ? const [
      _RankEntry(rank: 2, name: 'Ayu', distance: '96,4 km'),
      _RankEntry(rank: 1, name: 'Dimas', distance: '118,2 km'),
      _RankEntry(rank: 3, name: 'Bima', distance: '84,0 km'),
    ]
        : const [
      _RankEntry(rank: 2, name: 'Ayu', distance: '28,4 km'),
      _RankEntry(rank: 1, name: 'Dimas', distance: '32,8 km'),
      _RankEntry(rank: 3, name: 'Bima', distance: '24,6 km'),
    ];

    final others = _isMonthly
        ? [
      _RankEntry(rank: 4, name: '$myName (Anda)', distance: '53,0 km', isSelf: true),
      const _RankEntry(rank: 5, name: 'Nadia Putri', distance: '46,2 km'),
      const _RankEntry(rank: 6, name: 'Andi Wijaya', distance: '39,5 km'),
    ]
        : [
      _RankEntry(
        rank: 4,
        name: '$myName (Anda)',
        distance: '${myWeeklyKm.toStringAsFixed(1).replaceAll('.', ',')} km',
        isSelf: true,
      ),
      const _RankEntry(rank: 5, name: 'Nadia Putri', distance: '10,8 km'),
      const _RankEntry(rank: 6, name: 'Andi Wijaya', distance: '8,6 km'),
    ];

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
          'Leaderboard',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Toggle Mingguan / Bulanan
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.border.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TabPill(
                      label: 'Mingguan',
                      selected: !_isMonthly,
                      onTap: () => setState(() => _isMonthly = false),
                    ),
                  ),
                  Expanded(
                    child: _TabPill(
                      label: 'Bulanan',
                      selected: _isMonthly,
                      onTap: () => setState(() => _isMonthly = true),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isMonthly ? 'November 2026' : '16–22 November 2026',
              style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
            const SizedBox(height: 2),
            const Text(
              'Kilometer bersama',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Lari · Teman yang Anda ikuti',
              style: TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
            const SizedBox(height: 22),
            // Podium Juara 2 - 1 - 3
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _PodiumColumn(entry: top3[0], height: 96, isFirst: false)),
                const SizedBox(width: 10),
                Expanded(child: _PodiumColumn(entry: top3[1], height: 122, isFirst: true)),
                const SizedBox(width: 10),
                Expanded(child: _PodiumColumn(entry: top3[2], height: 78, isFirst: false)),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Peringkat lainnya',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            for (final item in others) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: item.isSelf
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: item.isSelf
                        ? AppColors.primary.withValues(alpha: 0.25)
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${item.rank}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: item.isSelf ? AppColors.primary : AppColors.textGrey,
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                      child: Text(
                        item.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Text(
                      item.distance,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: item.isSelf ? AppColors.primary : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            const Text(
              'Peringkat diperbarui setelah aktivitas disinkronkan.',
              style: TextStyle(fontSize: 11, color: AppColors.hint),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankEntry {
  const _RankEntry({
    required this.rank,
    required this.name,
    required this.distance,
    this.isSelf = false,
  });

  final int rank;
  final String name;
  final String distance;
  final bool isSelf;
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.entry,
    required this.height,
    required this.isFirst,
  });

  final _RankEntry entry;
  final double height;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: isFirst ? 24 : 21,
          backgroundColor: AppColors.primary.withValues(alpha: 0.16),
          child: Text(
            entry.name[0].toUpperCase(),
            style: TextStyle(
              fontSize: isFirst ? 18 : 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            color: isFirst
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${entry.rank}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isFirst ? Colors.white : AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                entry.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isFirst ? Colors.white : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          entry.distance,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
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