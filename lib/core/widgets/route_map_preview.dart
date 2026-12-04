import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../theme/app_colors.dart';

/// Thumbnail ringan: menggambar bentuk rute (tanpa memuat tile peta).
class RouteMapPreview extends StatelessWidget {
  const RouteMapPreview({
    super.key,
    this.variant = 0,
    this.route = const [],
    this.width = 84,
    this.height = 96,
  });

  final int variant;
  final List<LatLng> route;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _PreviewPainter(variant, route)),
      ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter(this.variant, this.route);
  final int variant;
  final List<LatLng> route;

  // Bentuk cadangan kalau aktivitas tidak punya rute
  static const _fallback = <List<Offset>>[
    [
      Offset(.30, .22), Offset(.62, .18), Offset(.78, .42),
      Offset(.70, .72), Offset(.38, .78), Offset(.26, .50),
    ],
    [
      Offset(.20, .30), Offset(.50, .20), Offset(.80, .28),
      Offset(.72, .60), Offset(.50, .80), Offset(.28, .70),
    ],
    [
      Offset(.28, .28), Offset(.72, .28),
      Offset(.72, .72), Offset(.28, .72),
    ],
  ];

  List<Offset> _projectRoute(Size size) {
    const pad = 14.0;
    var minLat = route.first.latitude, maxLat = minLat;
    var minLng = route.first.longitude, maxLng = minLng;
    for (final p in route) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }
    final k = math.cos(((minLat + maxLat) / 2) * math.pi / 180);
    final w = math.max((maxLng - minLng) * k, 1e-9);
    final h = math.max(maxLat - minLat, 1e-9);
    final aw = size.width - pad * 2;
    final ah = size.height - pad * 2;
    final scale = math.min(aw / w, ah / h);
    final ox = pad + (aw - w * scale) / 2;
    final oy = pad + (ah - h * scale) / 2;
    return [
      for (final p in route)
        Offset(
          ox + (p.longitude - minLng) * k * scale,
          oy + (maxLat - p.latitude) * scale,
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEEF1EC),
    );
    // blok hijau lembut sebagai latar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .12, h * .12, w * .76, h * .76),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFDDEBD2),
    );

    final pts = route.length >= 2
        ? _projectRoute(size)
        : _fallback[variant % _fallback.length]
        .map((o) => Offset(o.dx * w, o.dy * h))
        .toList();

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    if (route.length < 2) path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(pts.first, 2.5, Paint()..color = AppColors.textDark);
  }

  @override
  bool shouldRepaint(covariant _PreviewPainter old) =>
      old.variant != variant || old.route != route;
}