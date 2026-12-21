import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/data/profile_store.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _isMonthly = false;
  bool _isLoading = false;
  List<_RankEntry> _allEntries = [];

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);
    final periodStr = _isMonthly ? 'month' : 'week';

    if (ApiService.instance.authToken != null) {
      try {
        final data = await ApiService.instance.getLeaderboard(
          period: periodStr,
          metric: 'distance',
        );

        final entriesJson = data['entries'] as List<dynamic>? ?? [];
        final list = <_RankEntry>[];

        for (final item in entriesJson) {
          if (item is Map<String, dynamic>) {
            final r = (item['rank'] as num?)?.toInt() ?? 1;
            final u = item['user'] as Map<String, dynamic>? ?? {};
            final nameStr = u['name']?.toString() ?? 'User';
            final distM = (item['distance_m'] as num?)?.toDouble() ?? 0.0;
            final isMe = item['is_me'] == true;

            final distKm = distM / 1000.0;
            list.add(_RankEntry(
              rank: r,
              name: isMe ? '$nameStr (Anda)' : nameStr,
              distance: '${distKm.toStringAsFixed(1).replaceAll('.', ',')} km',
              isSelf: isMe,
            ));
          }
        }

        if (mounted) {
          setState(() {
            _allEntries = list;
            _isLoading = false;
          });
        }
        return;
      } catch (e) {
        debugPrint('Failed to load leaderboard from backend: $e');
      }
    }

    // Fallback data jika backend belum ada entri atau offline
    final myName = ProfileStore.instance.displayName;
    final myWeeklyKm = ProfileStore.instance.weeklyDistanceKm;
    if (mounted) {
      setState(() {
        _allEntries = [
          _RankEntry(
            rank: 1,
            name: '$myName (Anda)',
            distance:
                '${myWeeklyKm.toStringAsFixed(1).replaceAll('.', ',')} km',
            isSelf: true,
          ),
        ];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort entries by rank
    _allEntries.sort((a, b) => a.rank.compareTo(b.rank));

    final top3 = _allEntries.take(3).toList();
    final others = _allEntries.skip(3).toList();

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
                      onTap: () {
                        if (_isMonthly) {
                          setState(() => _isMonthly = false);
                          _loadLeaderboard();
                        }
                      },
                    ),
                  ),
                  Expanded(
                    child: _TabPill(
                      label: 'Bulanan',
                      selected: _isMonthly,
                      onTap: () {
                        if (!_isMonthly) {
                          setState(() => _isMonthly = true);
                          _loadLeaderboard();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isMonthly ? 'Bulan Ini' : 'Minggu Ini',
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

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (_allEntries.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'Belum ada peringkat. Yuk, rekam aktivitas pertamamu!',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                ),
              )
            else ...[
              // Podium Juara 2 - 1 - 3 (jika ada minimal 1 entri)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: top3.length > 1
                        ? _PodiumColumn(
                            entry: top3[1], height: 96, isFirst: false)
                        : const SizedBox(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: top3.isNotEmpty
                        ? _PodiumColumn(
                            entry: top3[0], height: 122, isFirst: true)
                        : const SizedBox(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: top3.length > 2
                        ? _PodiumColumn(
                            entry: top3[2], height: 78, isFirst: false)
                        : const SizedBox(),
                  ),
                ],
              ),
              if (others.isNotEmpty) ...[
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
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
                              color: item.isSelf
                                  ? AppColors.primary
                                  : AppColors.textGrey,
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: 17,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.16),
                          child: Text(
                            item.name.isNotEmpty
                                ? item.name[0].toUpperCase()
                                : 'U',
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
                            color: item.isSelf
                                ? AppColors.primary
                                : AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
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
            entry.name.isNotEmpty ? entry.name[0].toUpperCase() : 'U',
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isFirst ? Colors.white : AppColors.textDark,
                  ),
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
