import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Pratinjau peta sederhana (placeholder). Nanti bisa diganti peta asli.
class RouteMapPreview extends StatelessWidget {
  const RouteMapPreview({
    super.key,
    this.variant = 0,
    this.width = 84,
    this.height = 96,
  });

  final int variant;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _MapPainter(variant)),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.variant);
  final int variant;

  static const _routes = <List<Offset>>[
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

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEEF1EC),
    );
    // sungai
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.14, h),
      Paint()..color = const Color(0xFFCFE3F0),
    );
    // taman
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.22, h * 0.18, w * 0.84, h * 0.84),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFD7E8CB),
    );
    // jalan
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;
    canvas.drawLine(Offset(w * 0.2, 0), Offset(w * 0.2, h), road);
    canvas.drawLine(Offset(w * 0.86, 0), Offset(w * 0.86, h), road);
    canvas.drawLine(Offset(0, h * 0.16), Offset(w, h * 0.16), road);
    canvas.drawLine(Offset(0, h * 0.86), Offset(w, h * 0.86), road);

    // rute
    final pts = _routes[variant % _routes.length]
        .map((o) => Offset(o.dx * w, o.dy * h))
        .toList();
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(pts.first, 2.5, Paint()..color = AppColors.textDark);
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.variant != variant;
}