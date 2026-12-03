import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/map_config.dart';
import '../../../core/theme/app_colors.dart';

// ---------- Bagian yang dipakai bersama ----------

TileLayer _tiles() => TileLayer(
  urlTemplate: MapConfig.tileUrl,
  userAgentPackageName: MapConfig.userAgentPackage,
);

Widget _dot(Color color) => Container(
  decoration: BoxDecoration(
    color: color,
    shape: BoxShape.circle,
    border: Border.all(color: Colors.white, width: 2),
  ),
);

Widget _ring() => Container(
  decoration: BoxDecoration(
    color: Colors.white,
    shape: BoxShape.circle,
    border: Border.all(color: AppColors.primary, width: 3),
    boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4)],
  ),
);

/// Garis rute + penanda awal dan posisi akhir/sekarang
List<Widget> _routeLayers(List<LatLng> route, {LatLng? end}) {
  return [
    if (route.length >= 2)
      PolylineLayer(
        polylines: [
          Polyline(
            points: route,
            strokeWidth: 5,
            color: AppColors.primary,
            borderStrokeWidth: 2,
            borderColor: Colors.white,
          ),
        ],
      ),
    MarkerLayer(
      markers: [
        if (route.isNotEmpty)
          Marker(
            point: route.first,
            width: 14,
            height: 14,
            child: _dot(AppColors.textDark),
          ),
        if (end != null)
          Marker(point: end, width: 20, height: 20, child: _ring()),
      ],
    ),
  ];
}

class _Attribution extends StatelessWidget {
  const _Attribution({this.bottom = 6});
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 0, 0, bottom),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.75),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            MapConfig.attribution,
            style: const TextStyle(fontSize: 8, color: AppColors.textGrey),
          ),
        ),
      ),
    );
  }
}

// ---------- Peta live untuk layar Tracking ----------

class TrackingMap extends StatefulWidget {
  const TrackingMap({
    super.key,
    required this.controller,
    required this.route,
    required this.current,
    this.is3D = false,
  });

  final MapController controller;
  final List<LatLng> route;
  final LatLng? current;
  final bool is3D;

  @override
  State<TrackingMap> createState() => _TrackingMapState();
}

class _TrackingMapState extends State<TrackingMap> {
  static const _zoom = 17.0;
  bool _ready = false;

  @override
  void didUpdateWidget(covariant TrackingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final c = widget.current;
    if (_ready && c != null && c != oldWidget.current) {
      // Peta mengikuti posisi pengguna
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _ready) {
          widget.controller.move(c, widget.controller.camera.zoom);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: Transform(
            transform: widget.is3D
                ? (Matrix4.identity()
                    ..setEntry(3, 2, 0.0015)
                    ..rotateX(-0.55)
                    ..scale(2.1, 2.1, 1.0)
..translate(0.0, -90.0, 0.0))
                : Matrix4.identity(),
            alignment: Alignment.center,
            child: FlutterMap(
              mapController: widget.controller,
              options: MapOptions(
                initialCenter: widget.current ?? MapConfig.defaultCenter,
                initialZoom: _zoom,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onMapReady: () {
                  _ready = true;
                  final c = widget.current;
                  if (c != null) widget.controller.move(c, _zoom);
                },
              ),
              children: [
                _tiles(),
                ..._routeLayers(widget.route, end: widget.current),
              ],
            ),
          ),
        ),
        // Naik sedikit supaya tidak tertutup panel bawah
        const _Attribution(bottom: 70),
      ],
    );
  }
}

// ---------- Kartu peta statis (Ringkasan & Detail) ----------

class MapCard extends StatefulWidget {
  const MapCard({
    super.key,
    required this.route,
    this.height = 230,
    this.onPlayPressed,
    this.showModeToggle = true,
  });

  final List<LatLng> route;
  final double height;
  final VoidCallback? onPlayPressed;
  final bool showModeToggle;

  @override
  State<MapCard> createState() => _MapCardState();
}

class _MapCardState extends State<MapCard> {
  bool _is3D = false;

  @override
  Widget build(BuildContext context) {
    final route = widget.route;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: route.length < 2
            ? Container(
                color: const Color(0xFFEEF1EC),
                alignment: Alignment.center,
                child: const Text(
                  'Rute belum tersedia',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  ClipRect(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Transform(
                        key: ValueKey(_is3D),
                        transform: _is3D
                            ? (Matrix4.identity()
                                ..setEntry(3, 2, 0.0015)
                                ..rotateX(-0.55)
                                ..scale(2.1, 2.1, 1.0)
..translate(0.0, -90.0, 0.0))
                            : Matrix4.identity(),
                        alignment: Alignment.center,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCameraFit: CameraFit.coordinates(
                              coordinates: route,
                              padding: const EdgeInsets.all(36),
                              maxZoom: 18,
                            ),
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none,
                            ),
                          ),
                          children: [
                            _tiles(),
                            ..._routeLayers(route, end: route.last),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const _Attribution(),

                  // Overlays: Toggle 2D/3D & Play Button
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.showModeToggle)
                          GestureDetector(
                            onTap: () => setState(() => _is3D = !_is3D),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _is3D
                                    ? AppColors.primary
                                    : Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1A000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _is3D
                                        ? Icons.threed_rotation
                                        : Icons.map_outlined,
                                    size: 13,
                                    color: _is3D
                                        ? Colors.white
                                        : AppColors.textDark,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _is3D ? '3D' : '2D',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _is3D
                                          ? Colors.white
                                          : AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (widget.onPlayPressed != null) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: widget.onPlayPressed,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x333BA776),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.play_arrow,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'Putar',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
