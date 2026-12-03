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
    boxShadow: const [
      BoxShadow(color: Color(0x33000000), blurRadius: 4),
    ],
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
  });

  final MapController controller;
  final List<LatLng> route;
  final LatLng? current;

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
        FlutterMap(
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
        // Naik sedikit supaya tidak tertutup panel bawah
        const _Attribution(bottom: 70),
      ],
    );
  }
}

// ---------- Kartu peta statis (Ringkasan & Detail) ----------

class MapCard extends StatelessWidget {
  const MapCard({super.key, required this.route, this.height = 230});

  final List<LatLng> route;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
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
            FlutterMap(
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
            const _Attribution(),
          ],
        ),
      ),
    );
  }
}