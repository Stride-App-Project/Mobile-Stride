import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../tracking/presentation/tracking_map.dart';
import '../data/activity_repository.dart';
import '../domain/activity.dart';
import 'route_playback_screen.dart';

class ActivityDetailScreen extends StatefulWidget {
  const ActivityDetailScreen({
    super.key,
    required this.activity,
    this.isReadOnly = false,
  });

  final Activity activity;
  final bool isReadOnly;

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  static const _red = Color(0xFFE5484D);
  static const _green = Color(0xFF3BA776);

  late Activity _a;
  bool _loadingRoute = false;

  @override
  void initState() {
    super.initState();
    _a = widget.activity;
    if (!_a.isManual && _a.route.length < 2) {
      _loadDetailRoute();
    }
  }

  Future<void> _loadDetailRoute() async {
    setState(() => _loadingRoute = true);
    final detailed = await ActivityRepository.instance.fetchDetail(_a.id);
    if (!mounted) return;
    setState(() {
      _loadingRoute = false;
      if (detailed != null) _a = detailed;
    });
  }

  void _apply(Activity updated) {
    ActivityRepository.instance.update(updated);
    setState(() => _a = updated);
  }

  // ---------- Kelola aktivitas ----------
  void _showManageSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Kelola aktivitas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Setiap jejak punya cerita.',
                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              const SizedBox(height: 8),
              _SheetRow(
                icon: Icons.edit_outlined,
                label: 'Ubah nama',
                onTap: () {
                  Navigator.pop(ctx);
                  _rename();
                },
              ),
              _SheetRow(
                icon: Icons.directions_run,
                label: 'Ubah jenis',
                onTap: () {
                  Navigator.pop(ctx);
                  _changeType();
                },
              ),
              _SheetRow(
                icon: Icons.share_outlined,
                label: 'Bagikan / Ubah visibilitas',
                onTap: () {
                  Navigator.pop(ctx);
                  _changeVisibility();
                },
              ),
              _SheetRow(
                icon: Icons.delete_outline,
                label: 'Hapus aktivitas',
                color: _red,
                onTap: () {
                  Navigator.pop(ctx);
                  _delete();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _rename() async {
    final c = TextEditingController(text: _a.title);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah nama'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nama aktivitas'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Simpan',
                style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    c.dispose();
    if (name != null && name.isNotEmpty) {
      _apply(_a.copyWith(title: name));
    }
  }

  Future<void> _changeType() async {
    final picked = await showModalBottomSheet<ActivityType>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ubah jenis',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              for (final t in ActivityType.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(t.icon, color: AppColors.primary),
                  title: Text(t.shortLabel),
                  trailing: t == _a.type
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(ctx, t),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != _a.type) {
      _apply(_a.copyWith(type: picked));
    }
  }

  Future<void> _changeVisibility() async {
    const options = [
      (value: 'public', label: 'Publik', desc: 'Semua orang di komunitas bisa melihat', icon: Icons.public),
      (value: 'followers', label: 'Pengikut', desc: 'Hanya pengikutmu yang bisa melihat', icon: Icons.people_outline),
      (value: 'private', label: 'Privat', desc: 'Hanya terlihat olehmu', icon: Icons.lock_outline),
    ];

    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bagikan aktivitas ke komunitas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              for (final opt in options)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(opt.icon, color: AppColors.primary),
                  title: Text(opt.label),
                  subtitle: Text(
                    opt.desc,
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                  trailing: opt.value == _a.visibility
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(ctx, opt.value),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != _a.visibility) {
      _apply(_a.copyWith(visibility: picked));
      if (!mounted) return;
      final label = switch (picked) {
        'public' => 'Publik',
        'private' => 'Privat',
        _ => 'Pengikut',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Visibilitas diubah ke $label.')),
      );
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline, color: _red, size: 22),
              ),
              const SizedBox(height: 14),
              const Text(
                'Hapus aktivitas ini?',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '"${_a.title}" akan dihapus dari riwayatmu. Tindakan ini tidak dapat dibatalkan.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: AppColors.textGrey,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_a.type.icon, size: 13, color: AppColors.textGrey),
                    const SizedBox(width: 6),
                    Text(
                      '${Formatters.distanceShort(_a.distanceKm)} · '
                          '${(_a.durationSec / 60).round()} menit · '
                          '${Formatters.dayMonthYear(_a.startedAt)}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _DialogButton(
                      label: 'Batal',
                      background: AppColors.background,
                      foreground: AppColors.textDark,
                      onTap: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DialogButton(
                      label: 'Hapus',
                      background: _red,
                      foreground: Colors.white,
                      onTap: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    ActivityRepository.instance.remove(_a.id);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Aktivitas dihapus.')),
    );
  }

  // ---------- Tampilan ----------
  @override
  Widget build(BuildContext context) {
    final a = _a;
    final isBike = a.isBike;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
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
                const Expanded(
                  child: Text(
                    'Detail aktivitas',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                if (!widget.isReadOnly)
                  IconButton(
                    onPressed: _showManageSheet,
                    icon: const Icon(Icons.more_horiz,
                        size: 22, color: AppColors.textDark),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(a.type.icon, size: 13, color: AppColors.primary),
                const SizedBox(width: 5),
                Text(
                  a.type.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: widget.isReadOnly ? null : _changeVisibility,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          switch (a.visibility) {
                            'public' => Icons.public,
                            'private' => Icons.lock_outline,
                            _ => Icons.people_outline,
                          },
                          size: 12,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          switch (a.visibility) {
                            'public' => 'Publik',
                            'private' => 'Privat',
                            _ => 'Pengikut',
                          },
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              a.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.fullDate(a.startedAt),
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),
            if (_loadingRoute && a.route.length < 2)
              Container(
                height: 240,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF1EC),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            else
              MapCard(
                route: a.route,
                height: 240,
                onPlayPressed: a.route.length >= 2
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RoutePlaybackScreen(activity: a),
                          ),
                        )
                    : null,
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppColors.textGrey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    a.location,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: a.route.length >= 2
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RoutePlaybackScreen(activity: a),
                          ),
                        )
                    : null,
                icon: const Icon(Icons.play_circle_fill, size: 20),
                label: const Text(
                  'Putar Ulang Rute Aktivitas',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 14),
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
                  const Text(
                    'Statistik aktivitas',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Metric(
                        value: Formatters.distance(a.distanceKm),
                        unit: 'km',
                        label: 'Jarak',
                      ),
                      _Metric(
                        value: Formatters.duration(a.durationSec),
                        label: 'Durasi bergerak',
                      ),
                      _Metric(
                        value: isBike
                            ? Formatters.speed(a.secPerKm)
                            : Formatters.pace(a.secPerKm),
                        label: isBike
                            ? 'Kecepatan rata-rata'
                            : 'Pace rata-rata',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Metric(value: '${a.calories}', label: 'Kalori (kkal)'),
                      _Metric(
                        value: '${a.elevation}',
                        unit: 'm',
                        label: 'Elevasi naik',
                      ),
                      _Metric(
                        value: isBike
                            ? Formatters.speed(a.bestPaceSec)
                            : Formatters.pace(a.bestPaceSec),
                        label: isBike ? 'Kecepatan terbaik' : 'Pace terbaik',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isBike
                        ? 'Kecepatan dalam km/jam · Diukur dengan GPS'
                        : 'Pace dalam menit/km · Diukur dengan GPS',
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 14, color: _green),
                SizedBox(width: 6),
                Text(
                  'Aktivitas tersimpan di jejakmu',
                  style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label, this.unit});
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
                fontSize: 20,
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

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.textDark,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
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

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}