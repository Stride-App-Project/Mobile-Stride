import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' show MapController;
import 'package:geolocator/geolocator.dart' hide ActivityType;
import 'package:latlong2/latlong.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../activity/domain/activity.dart';
import 'activity_summary_screen.dart';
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
  static const _green = Color(0xFF3BA776);
  static const _amber = Color(0xFFE0A100);
  static const _sheetBase = 230.0;

  Timer? _timer;
  StreamSubscription<Position>? _gpsSub;

  bool _paused = false;
  bool _is3D = false;
  int _seconds = 0;
  double _km = 0;
  final DateTime _startedAt = DateTime.now();

  // Peta & rute
  final MapController _mapController = MapController();
  final List<LatLng> _route = [];
  LatLng? _current;

  // Data GPS
  Position? _last; // posisi valid terakhir (dasar hitung jarak)
  DateTime? _lastAt;
  double? _accuracy; // meter, null = belum dapat sinyal

  bool get _isBike => widget.type == ActivityType.sepeda;

  /// Batas kecepatan wajar (m/detik) untuk membuang lonjakan GPS
  double get _maxMps => switch (widget.type) {
    ActivityType.lari => 12,
    ActivityType.jalan => 7,
    ActivityType.sepeda => 25,
  };

  bool get _hasPace => _km >= 0.01;
  int get _avgSecPerKm => _hasPace ? (_seconds / _km).round() : 0;

  String get _paceText {
    if (!_hasPace) return _isBike ? '--' : '--:--';
    return _isBike
        ? Formatters.speed(_avgSecPerKm)
        : Formatters.pace(_avgSecPerKm);
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
    _startGps();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _gpsSub?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  // ---------- Timer (hanya menghitung durasi) ----------
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  // ---------- GPS real-time ----------
  Future<void> _startGps() async {
    // 1. Cek & minta izin lokasi
    final status = await LocationService.ensurePermission();
    if (status != LocationStatus.granted) {
      if (mounted) {
        setState(() => _accuracy = null);
        _showPermissionDialog(status);
      }
      return;
    }

    // 2. Ambil titik koordinat saat ini segera & pusatkan peta
    try {
      final initialPos = await LocationService.getCurrentPosition();
      if (initialPos != null && mounted) {
        _onPosition(initialPos);
        _mapController.move(
          LatLng(initialPos.latitude, initialPos.longitude),
          17,
        );
      }
    } catch (_) {}

    // 3. Langsung dengarkan pembaruan koordinat GPS secara berkala
    _gpsSub = LocationService.positionStream().listen(
      _onPosition,
      onError: (_) {
        if (mounted) setState(() => _accuracy = null);
      },
    );
  }

  void _showPermissionDialog(LocationStatus status) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Izin Lokasi Diperlukan'),
        content: Text(
          status == LocationStatus.serviceDisabled
              ? 'GPS perangkat belum aktif. Harap aktifkan GPS untuk merekam aktivitas.'
              : 'Aplikasi membutuhkan izin lokasi untuk menampilkan posisi koordinat kamu secara real-time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              LocationService.openSettings(status);
            },
            child: const Text('Pengaturan'),
          ),
        ],
      ),
    );
  }

  void _onPosition(Position p) {
    if (!mounted) return;
    final point = LatLng(p.latitude, p.longitude);
    setState(() {
      _accuracy = p.accuracy;
      _current = point;
    });

    // Jika ini posisi pertama, langsung pusatkan peta
    if (_route.isEmpty) {
      _mapController.move(point, 17);
    }

    // Saat dijeda atau sinyal buruk, jangan hitung jarak
    if (_paused || p.accuracy > 30) return;

    final now = DateTime.now();
    final last = _last;
    if (last == null || _lastAt == null) {
      _last = p;
      _lastAt = now;
      setState(() => _route.add(point)); // titik awal rute
      return;
    }

    final meters = Geolocator.distanceBetween(
      last.latitude,
      last.longitude,
      p.latitude,
      p.longitude,
    );
    final secs = now.difference(_lastAt!).inMilliseconds / 1000;

    if (meters < 1) return; // getaran sinyal
    if (secs > 0 && meters / secs > _maxMps) return; // lonjakan tidak wajar

    setState(() {
      _km += meters / 1000;
      _route.add(point);
    });
    _last = p;
    _lastAt = now;
  }

  Future<void> _recenter() async {
    var c = _current;
    if (c == null) {
      final p = await LocationService.getCurrentPosition();
      if (p != null) {
        c = LatLng(p.latitude, p.longitude);
        if (mounted) {
          setState(() {
            _current = c;
            _accuracy = p.accuracy;
          });
        }
      }
    }
    if (c != null && mounted) {
      _mapController.move(c, 17);
    }
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _timer?.cancel();
    } else {
      // Saat lanjut, mulai ukur dari posisi baru
      // supaya jarak selama jeda tidak ikut terhitung.
      _last = null;
      _lastAt = null;
      _startTimer();
    }
  }

  ({String label, Color color}) get _gpsStatus {
    final a = _accuracy;
    if (a == null) return (label: 'Mencari GPS…', color: AppColors.hint);
    if (a <= 15) return (label: 'GPS akurat', color: _green);
    if (a <= 30) return (label: 'Sinyal sedang', color: _amber);
    return (label: 'Sinyal lemah', color: _red);
  }

  Future<void> _finish() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selesaikan aktivitas?'),
        content: const Text(
            'Kamu bisa menamai dan menyimpannya di langkah berikutnya.'),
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
    _gpsSub?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ActivitySummaryScreen(
          type: widget.type,
          distanceKm: _km,
          durationSec: _seconds,
          startedAt: _startedAt,
          route: List<LatLng>.of(_route),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final sheetH = _sheetBase + media.padding.bottom;
    final gps = _gpsStatus;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Peta asli (OpenStreetMap), berakhir di bawah panel
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: sheetH - 60,
            child: TrackingMap(
              controller: _mapController,
              route: _route,
              current: _current,
              is3D: _is3D,
            ),
          ),

          // Chip jenis aktivitas, status GPS, dan toggle 2D/3D (diposisikan di paling atas)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    _MapChip(
                      leading: Icon(widget.type.icon,
                          size: 14, color: AppColors.primary),
                      label: widget.type.shortLabel,
                      bold: true,
                    ),
                    const SizedBox(width: 8),
                    _MapChip(
                      leading: _paused
                          ? const Icon(Icons.pause,
                          size: 12, color: AppColors.primary)
                          : Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: gps.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      label: _paused ? 'Dijeda' : gps.label,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _is3D = !_is3D),
                      child: _MapChip(
                        leading: Icon(
                          _is3D ? Icons.threed_rotation : Icons.map_outlined,
                          size: 14,
                          color: _is3D ? AppColors.primary : AppColors.textDark,
                        ),
                        label: _is3D ? '3D' : '2D',
                        bold: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tombol lokasi saya
          Positioned(
            right: 16,
            bottom: sheetH + 12,
            child: GestureDetector(
              onTap: _recenter,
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
          BoxShadow(
              color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -4)),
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
                value: _paceText,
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
  const _MapChip(
      {required this.leading, required this.label, this.bold = false});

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