import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart' hide ActivityType;
import 'package:latlong2/latlong.dart';
import '../../../core/constants/map_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../domain/activity.dart';

class RoutePlaybackScreen extends StatefulWidget {
  const RoutePlaybackScreen({super.key, required this.activity});

  final Activity activity;

  @override
  State<RoutePlaybackScreen> createState() => _RoutePlaybackScreenState();
}

class _RoutePlaybackScreenState extends State<RoutePlaybackScreen> {
  static const _red = Color(0xFFE5484D);
  static const _green = Color(0xFF3BA776);

  final MapController _mapController = MapController();
  Timer? _timer;

  double _progress = 0.0; // 0.0 ke 1.0
  bool _isPlaying = false;
  double _speed = 1.0; // 1x, 2x, 4x, 8x
  bool _is3D = false; // Mode 2D vs 3D
  bool _followCamera = true;

  late final List<LatLng> _route;
  late final List<double> _cumDistances;
  late final double _totalDistanceKm;

  @override
  void initState() {
    super.initState();
    _route = widget.activity.route;
    _calculateDistances();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _calculateDistances() {
    _cumDistances = [0.0];
    double total = 0.0;
    for (int i = 0; i < _route.length - 1; i++) {
      final dMeters = Geolocator.distanceBetween(
        _route[i].latitude,
        _route[i].longitude,
        _route[i + 1].latitude,
        _route[i + 1].longitude,
      );
      total += dMeters / 1000;
      _cumDistances.add(total);
    }
    _totalDistanceKm = total > 0 ? total : widget.activity.distanceKm;
  }

  // ---------- Logika Interpolasi Posisi ----------
  ({LatLng point, double heading, int segIndex}) _interpolate(double progress) {
    if (_route.isEmpty) {
      return (point: MapConfig.defaultCenter, heading: 0.0, segIndex: 0);
    }
    if (_route.length == 1 || progress <= 0) {
      return (point: _route.first, heading: 0.0, segIndex: 0);
    }
    if (progress >= 1.0) {
      final h = _route.length >= 2
          ? _calculateBearing(_route[_route.length - 2], _route.last)
          : 0.0;
      return (point: _route.last, heading: h, segIndex: _route.length - 1);
    }

    final targetD = progress * _cumDistances.last;
    int idx = 0;
    while (idx < _cumDistances.length - 1 && _cumDistances[idx + 1] < targetD) {
      idx++;
    }

    final startD = _cumDistances[idx];
    final endD = _cumDistances[idx + 1];
    final segD = endD - startD;
    final f = segD > 0 ? (targetD - startD) / segD : 0.0;

    final p1 = _route[idx];
    final p2 = _route[idx + 1];
    final lat = p1.latitude + f * (p2.latitude - p1.latitude);
    final lng = p1.longitude + f * (p2.longitude - p1.longitude);
    final heading = _calculateBearing(p1, p2);

    return (point: LatLng(lat, lng), heading: heading, segIndex: idx);
  }

  double _calculateBearing(LatLng start, LatLng end) {
    final lat1 = start.latitude * math.pi / 180;
    final lat2 = end.latitude * math.pi / 180;
    final dLng = (end.longitude - start.longitude) * math.pi / 180;
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    final rad = math.atan2(y, x);
    return (rad * 180 / math.pi + 360) % 360;
  }

  List<LatLng> _getCoveredPolyline(int segIdx, LatLng currentPoint) {
    if (_route.isEmpty) return [];
    final list = <LatLng>[];
    for (int i = 0; i <= segIdx && i < _route.length; i++) {
      list.add(_route[i]);
    }
    if (list.isEmpty || list.last != currentPoint) {
      list.add(currentPoint);
    }
    return list;
  }

  // ---------- Playback Control ----------
  void _togglePlay() {
    if (_route.length < 2) return;
    if (_isPlaying) {
      _pause();
    } else {
      if (_progress >= 1.0) {
        setState(() => _progress = 0.0);
      }
      _play();
    }
  }

  void _play() {
    _timer?.cancel();
    setState(() => _isPlaying = true);

    // Durasi total pemutaran rute dipercepat (misal 12 detik penuh untuk 1x)
    // agar animasi cepat & ringkas seperti Strava/Relive.
    const double baseAnimDurationSec = 12.0;

    // Update setiap 30ms (~33 fps)
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted) return;
      final step = (0.03 * _speed) / baseAnimDurationSec;
      final next = _progress + step;
      if (next >= 1.0) {
        setState(() {
          _progress = 1.0;
          _isPlaying = false;
        });
        _timer?.cancel();
      } else {
        setState(() => _progress = next);
        final current = _interpolate(_progress);
        if (_followCamera) {
          _mapController.move(current.point, _mapController.camera.zoom);
        }
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isPlaying = false);
  }

  void _seek(double value) {
    setState(() => _progress = value.clamp(0.0, 1.0));
    final current = _interpolate(_progress);
    if (_followCamera) {
      _mapController.move(current.point, _mapController.camera.zoom);
    }
  }

  void _cycleSpeed() {
    setState(() {
      if (_speed == 1.0) _speed = 2.0;
      else if (_speed == 2.0) _speed = 4.0;
      else if (_speed == 4.0) _speed = 8.0;
      else _speed = 1.0;
    });
    if (_isPlaying) {
      _play(); // restart timer dengan kecepatan baru
    }
  }

  void _reset() {
    _pause();
    setState(() => _progress = 0.0);
    if (_route.isNotEmpty) {
      _mapController.move(_route.first, 17.0);
    }
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final state = _interpolate(_progress);
    final currentPos = state.point;
    final heading = state.heading;
    final coveredRoute = _getCoveredPolyline(state.segIndex, currentPos);
    final coveredKm = _progress * _totalDistanceKm;
    final currentSec = (_progress * widget.activity.durationSec).round();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Peta (dengan mode 2D / 3D perspective pitch)
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: ClipRect(
                key: ValueKey(_is3D),
                child: Transform(
                  transform: _is3D
                      ? (Matrix4.identity()
                    ..setEntry(3, 2, 0.0015)
                    ..rotateX(-0.55)
                    ..scale(2.1, 2.1, 1.0)
                    ..translate(0.0, -90.0, 0.0))
                      : Matrix4.identity(),
                  alignment: Alignment.center,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _route.isNotEmpty
                          ? _route.first
                          : MapConfig.defaultCenter,
                      initialZoom: 17.0,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: MapConfig.tileUrl,
                        userAgentPackageName: MapConfig.userAgentPackage,
                      ),
                      // Rute belum dilewati (garis redup)
                      if (_route.length >= 2)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: _route,
                              strokeWidth: 5,
                              color: AppColors.primary.withOpacity(0.35),
                            ),
                          ],
                        ),
                      // Rute sudah dilewati (garis tebal aktif)
                      if (coveredRoute.length >= 2)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: coveredRoute,
                              strokeWidth: 8,
                              color: AppColors.primary,
                              borderStrokeWidth: 2,
                              borderColor: Colors.white,
                            ),
                          ],
                        ),
                      // Marker awal, akhir & runner bergerak
                      MarkerLayer(
                        markers: [
                          if (_route.isNotEmpty)
                            Marker(
                              point: _route.first,
                              width: 20,
                              height: 20,
                              child: _buildBadgeMarker('START', _green),
                            ),
                          if (_route.length >= 2)
                            Marker(
                              point: _route.last,
                              width: 20,
                              height: 20,
                              child: _buildBadgeMarker('END', _red),
                            ),
                          // Marker posisi runner saat ini (lebih kecil & ramping)
                          Marker(
                            point: currentPos,
                            width: 22,
                            height: 22,
                            child: Transform.rotate(
                              angle: (heading * math.pi / 180),
                              child: _buildRunnerMarker(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Header atas (diposisikan di paling atas layar)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    _CircleButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.activity.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              'Putar Ulang Rute · ${widget.activity.type.label}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Toggle 2D / 3D mode
                    _ModeToggleChip(
                      is3D: _is3D,
                      onToggle: () => setState(() => _is3D = !_is3D),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tombol kontrol kamera
          Positioned(
            right: 16,
            bottom: 230,
            child: Column(
              children: [
                _CircleButton(
                  icon: _followCamera ? Icons.gps_fixed : Icons.gps_not_fixed,
                  color: _followCamera ? AppColors.primary : AppColors.textDark,
                  onTap: () {
                    setState(() => _followCamera = !_followCamera);
                    if (_followCamera) {
                      _mapController.move(currentPos, 17.0);
                    }
                  },
                ),
                const SizedBox(height: 8),
                _CircleButton(
                  icon: Icons.center_focus_strong,
                  onTap: () {
                    _mapController.move(currentPos, 17.0);
                  },
                ),
              ],
            ),
          ),

          // Control Card Bawah (Playback Controls)
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: _buildPlaybackControlCard(coveredKm, currentSec),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeMarker(String label, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 4),
        ],
      ),
      child: Center(
        child: Text(
          label == 'START' ? 'S' : 'F',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _buildRunnerMarker() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.6),
            blurRadius: 10,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildPlaybackControlCard(double coveredKm, int currentSec) {
    final durationSec = widget.activity.durationSec;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Stat Bar Top
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _PlaybackStat(
                label: 'Jarak',
                value: '${coveredKm.toStringAsFixed(2)} / ${_totalDistanceKm.toStringAsFixed(2)} km',
              ),
              _PlaybackStat(
                label: 'Waktu',
                value: '${Formatters.durationShort(currentSec)} / ${Formatters.durationShort(durationSec)}',
              ),
              _PlaybackStat(
                label: 'Progress',
                value: '${(_progress * 100).toInt()}%',
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Slider Seek
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.border,
              thumbColor: AppColors.primary,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              trackHeight: 4,
            ),
            child: Slider(
              value: _progress.clamp(0.0, 1.0),
              onChanged: _seek,
            ),
          ),
          const SizedBox(height: 4),

          // Controls Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Speed Chip
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _cycleSpeed,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '${_speed.toStringAsFixed(_speed == _speed.roundToDouble() ? 0 : 1)}x',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),

              // Reset / Replay
              IconButton(
                icon: const Icon(Icons.replay, color: AppColors.textDark),
                iconSize: 24,
                onPressed: _reset,
              ),

              // Main Play / Pause Button
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x333BA776),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
              ),

              // Mode 2D/3D Label Status
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _is3D ? AppColors.primary.withOpacity(0.12) : AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _is3D ? '3D View' : '2D View',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _is3D ? AppColors.primary : AppColors.textGrey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlaybackStat extends StatelessWidget {
  const _PlaybackStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
        ),
        const SizedBox(height: 1),
        Text(
          value,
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

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.color = AppColors.textDark,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

class _ModeToggleChip extends StatelessWidget {
  const _ModeToggleChip({required this.is3D, required this.onToggle});

  final bool is3D;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: is3D ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              is3D ? Icons.threed_rotation : Icons.map_outlined,
              size: 16,
              color: is3D ? Colors.white : AppColors.textDark,
            ),
            const SizedBox(width: 4),
            Text(
              is3D ? '3D' : '2D',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: is3D ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}