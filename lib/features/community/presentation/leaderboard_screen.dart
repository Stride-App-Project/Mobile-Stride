import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/community_store.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final _store = CommunityStore.instance;
  bool _isMonthly = false;
  bool _isLoading = true;
  String? _errorMessage;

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

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await _store.fetchLeaderboard(
        period: _isMonthly ? 'month' : 'week',
        metric: 'distance',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat leaderboard. Tarik untuk muat ulang.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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

  String _formatKm(double km) =>
      '${km.toStringAsFixed(1).replaceAll('.', ',')} km';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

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
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) {
            final entries = _store.leaderboard;
            final me = _store.myLeaderboardEntry;
            final top3 = entries.take(3).toList();
            final others = entries.length > 3
                ? entries.sublist(3)
                : <LeaderboardEntry>[];

            return RefreshIndicator(
              onRefresh: _loadLeaderboard,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                              if (!_isMonthly) return;
                              setState(() => _isMonthly = false);
                              _loadLeaderboard();
                            },
                          ),
                        ),
                        Expanded(
                          child: _TabPill(
                            label: 'Bulanan',
                            selected: _isMonthly,
                            onTap: () {
                              if (_isMonthly) return;
                              setState(() => _isMonthly = true);
                              _loadLeaderboard();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _rangeLabel(now),
                    style:
                    const TextStyle(fontSize: 11, color: AppColors.textGrey),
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
                    'Semua aktivitas · Teman yang Anda ikuti',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 22),
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 64),
                      child: Center(
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    )
                  else if (entries.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 64),
                        child: Center(
                          child: Text(
                            'Belum ada peringkat untuk periode ini.\nCatat aktivitas atau ikuti teman untuk mulai bersaing!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ),
                      )
                    else ...[
                        // Podium Top 3 (urutan visual: 2 - 1 - 3 bila ada >= 3)
                        if (top3.length >= 3)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: _PodiumColumn(
                                  entry: top3[1],
                                  distanceText: _formatKm(top3[1].distanceKm),
                                  height: 96,
                                  isFirst: false,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _PodiumColumn(
                                  entry: top3[0],
                                  distanceText: _formatKm(top3[0].distanceKm),
                                  height: 122,
                                  isFirst: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _PodiumColumn(
                                  entry: top3[2],
                                  distanceText: _formatKm(top3[2].distanceKm),
                                  height: 78,
                                  isFirst: false,
                                ),
                              ),
                            ],
                          )
                        else
                          for (final item in top3) ...[
                            _RankTile(
                              entry: item,
                              distanceText: _formatKm(item.distanceKm),
                            ),
                            const SizedBox(height: 8),
                          ],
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
                            _RankTile(
                              entry: item,
                              distanceText: _formatKm(item.distanceKm),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                        if (me != null &&
                            !entries.any((e) => e.isMe || e.user.id == me.user.id)) ...[
                          const SizedBox(height: 18),
                          const Text(
                            'Posisi Anda',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _RankTile(
                            entry: me,
                            distanceText: _formatKm(me.distanceKm),
                          ),
                        ],
                        const SizedBox(height: 8),
                        const Text(
                          'Peringkat diperbarui setelah aktivitas disinkronkan.',
                          style: TextStyle(fontSize: 11, color: AppColors.hint),
                        ),
                      ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RankTile extends StatelessWidget {
  const _RankTile({
    required this.entry,
    required this.distanceText,
  });

  final LeaderboardEntry entry;
  final String distanceText;

  @override
  Widget build(BuildContext context) {
    final displayName = entry.isMe ? '${entry.user.name} (Anda)' : entry.user.name;
    final initial =
    entry.user.name.isNotEmpty ? entry.user.name[0].toUpperCase() : 'U';
    final hasPhoto = entry.user.photoUrl.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: entry.isMe
            ? AppColors.primary.withValues(alpha: 0.12)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: entry.isMe
              ? AppColors.primary.withValues(alpha: 0.25)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              entry.rank > 0 ? '${entry.rank}' : '-',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: entry.isMe ? AppColors.primary : AppColors.textGrey,
              ),
            ),
          ),
          CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.primary.withValues(alpha: 0.16),
            backgroundImage: hasPhoto ? NetworkImage(entry.user.photoUrl) : null,
            child: hasPhoto
                ? null
                : Text(
              initial,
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
              displayName,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          Text(
            distanceText,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: entry.isMe ? AppColors.primary : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.entry,
    required this.distanceText,
    required this.height,
    required this.isFirst,
  });

  final LeaderboardEntry entry;
  final String distanceText;
  final double height;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final initial =
    entry.user.name.isNotEmpty ? entry.user.name[0].toUpperCase() : 'U';
    final hasPhoto = entry.user.photoUrl.trim().isNotEmpty;

    return Column(
      children: [
        CircleAvatar(
          radius: isFirst ? 24 : 21,
          backgroundColor: AppColors.primary.withValues(alpha: 0.16),
          backgroundImage: hasPhoto ? NetworkImage(entry.user.photoUrl) : null,
          child: hasPhoto
              ? null
              : Text(
            initial,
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
          padding: const EdgeInsets.symmetric(horizontal: 6),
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
                entry.user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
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
          distanceText,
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