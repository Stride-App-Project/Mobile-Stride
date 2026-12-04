import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Peta placeholder (digambar dengan kode). Nanti diganti peta asli + rute GPS.
class TrackingMap extends StatelessWidget {
  const TrackingMap({super.key, required this.visibleHeight});

  /// Tinggi area peta yang terlihat (di atas panel bawah)
  final double visibleHeight;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TrackingMapPainter(visibleHeight),
      size: Size.infinite,
    );
  }
}

class _TrackingMapPainter extends CustomPainter {
  _TrackingMapPainter(this.visibleHeight);
  final double visibleHeight;

  // Titik rute (0..1) relatif terhadap area peta yang terlihat
  static const _route = <Offset>[
    Offset(.29, .75), Offset(.60, .89), Offset(.77, .54),
    Offset(.73, .40), Offset(.40, .12), Offset(.22, .48),
    Offset(.215, .58), Offset(.29, .75),
  ];

  void _text(Canvas c, String t, Offset center, double size, Color color,
      {FontWeight weight = FontWeight.w500, double spacing = 0}) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: weight,
          letterSpacing: spacing,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = visibleHeight.clamp(200.0, size.height);

    // latar
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEEF1EC));

    // sungai
    final river = Path()
      ..moveTo(w * .12, 0)
      ..cubicTo(w * .22, h * .15, w * .04, h * .30, w * .14, h * .50)
      ..cubicTo(w * .24, h * .68, w * .10, h * .85, w * .16, size.height);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFCFE3F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .10
        ..strokeCap = StrokeCap.round,
    );

    // blok bangunan di kanan
    final block = Paint()..color = const Color(0xFFE4E8EE);
    for (final r in [
      Rect.fromLTWH(w * .90, h * .30, w * .08, h * .08),
      Rect.fromLTWH(w * .90, h * .44, w * .08, h * .08),
      Rect.fromLTWH(w * .90, h * .58, w * .08, h * .08),
    ]) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), block);
    }

    // jalan
    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawLine(Offset(0, h * .13), Offset(w, h * .13), road);
    canvas.drawLine(Offset(w * .88, 0), Offset(w * .88, size.height), road);
    canvas.drawRect(Rect.fromLTRB(w * .24, h * .17, w * .84, h * .81), road);
    canvas.drawRect(Rect.fromLTRB(w * .27, h * .20, w * .81, h * .78), road);

    // taman
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .29, h * .22, w * .79, h * .77),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFD7E8CB),
    );

    // label
    _text(canvas, 'Jl. Gerbang Pemuda', Offset(w * .30, h * .05), 9,
        AppColors.hint);
    _text(canvas, 'SENAYAN', Offset(w * .54, h * .45), 12,
        const Color(0xFF7C8A72),
        weight: FontWeight.w700, spacing: 1);
    _text(canvas, 'Gelora Bung Karno', Offset(w * .54, h * .50), 9,
        const Color(0xFF8A9680));

    // rute
    final pts = _route.map((o) => Offset(o.dx * w, o.dy * h)).toList();
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // titik awal & posisi sekarang
    canvas.drawCircle(pts.first, 5, Paint()..color = Colors.white);
    canvas.drawCircle(pts.first, 3.5, Paint()..color = AppColors.textDark);
    final now = Offset(w * .28, h * .80);
    canvas.drawCircle(now, 5, Paint()..color = Colors.white);
    canvas.drawCircle(
      now,
      4,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _TrackingMapPainter old) =>
      old.visibleHeight != visibleHeight;
}