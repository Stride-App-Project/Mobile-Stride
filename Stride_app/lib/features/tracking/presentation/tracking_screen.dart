import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../activity/domain/activity.dart';
import 'tracking_map.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key, required this.type});

  final ActivityType type;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  static const _softOrange = Color(0xFFFFEFE6);
  static const _red = Color(0xFFE5484D);
  static const _gpsGreen = Color(0xFF3BA776);
  static const _sheetBase = 230.0;

  Timer? _timer;
  bool _paused = false;
  int _seconds = 0;
  double _km = 0;

  // SIMULASI: kecepatan tetap (detik per km). Nanti diganti data GPS asli.
  int get _secPerKm => switch (widget.type) {
    ActivityType.lari => 369, // 6:09 /km
    ActivityType.jalan => 650, // 10:50 /km
    ActivityType.sepeda => 243, // 14,8 km/jam
  };

  bool get _isBike => widget.type == ActivityType.sepeda;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _seconds++;
        _km += 1 / _secPerKm;
      });
    });
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  Future<void> _finish() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selesaikan aktivitas?'),
        content: const Text('Aktivitas akan disimpan ke riwayatmu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Selesai', style: TextStyle(color: _red)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    _timer?.cancel();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    // TODO: simpan aktivitas ke riwayat
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${widget.type.shortLabel} ${Formatters.distance(_km)} km tercatat '
              '(penyimpanan segera hadir)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final sheetH = _sheetBase + media.padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Peta
          Positioned.fill(
            child: TrackingMap(visibleHeight: media.size.height - sheetH + 24),
          ),

          // Chip jenis aktivitas & status GPS
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MapChip(
                    leading: Icon(widget.type.icon,
                        size: 14, color: AppColors.primary),
                    label: widget.type.shortLabel,
                    bold: true,
                  ),
                  _MapChip(
                    leading: _paused
                        ? const Icon(Icons.pause,
                        size: 12, color: AppColors.primary)
                        : Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: _gpsGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: _paused ? 'Dijeda' : 'GPS akurat',
                  ),
                ],
              ),
            ),
          ),

          // Tombol lokasi saya
          Positioned(
            right: 16,
            bottom: sheetH + 12,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: _shadow,
              ),
              child: const Icon(Icons.my_location,
                  size: 18, color: AppColors.textDark),
            ),
          ),

          // Panel bawah
          Positioned(left: 0, right: 0, bottom: 0, child: _buildSheet(media)),
        ],
      ),
    );
  }

  Widget _buildSheet(MediaQueryData media) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + media.padding.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_paused)
                  const Icon(Icons.pause, size: 12, color: AppColors.primary)
                else
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(width: 6),
                Text(
                  _paused ? 'AKTIVITAS DIJEDA' : 'MEREKAM AKTIVITAS',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Stat(value: Formatters.distance(_km), label: 'Jarak (km)'),
              _Stat(value: Formatters.duration(_seconds), label: 'Durasi'),
              _Stat(
                value: _isBike
                    ? Formatters.speed(_secPerKm)
                    : Formatters.pace(_secPerKm),
                label: _isBike ? 'Kecepatan (km/jam)' : 'Pace (menit/km)',
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: _paused ? 'Lanjutkan' : 'Jeda',
                  icon: _paused
                      ? Icons.play_arrow_outlined
                      : Icons.pause_outlined,
                  background: AppColors.primary,
                  foreground: Colors.white,
                  onTap: _togglePause,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  label: 'Selesai',
                  icon: Icons.stop_outlined,
                  background: _paused ? _red : _softOrange,
                  foreground: _paused ? Colors.white : AppColors.primary,
                  onTap: _finish,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _paused
                ? 'Ambil napas. Jejakmu tidak direkam saat jeda.'
                : 'Tetap bergerak, setiap langkah berarti.',
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

const _shadow = [
  BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 2)),
];

class _MapChip extends StatelessWidget {
  const _MapChip({required this.leading, required this.label, this.bold = false});

  final Widget leading;
  final String label;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _shadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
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
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
              letterSpacing: -0.5,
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

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}