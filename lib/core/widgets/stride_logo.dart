import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Logo: ikon + teks. Untuk splash (putih) pakai color: Colors.white.
class StrideLogo extends StatelessWidget {
  const StrideLogo({
    super.key,
    this.iconColor = AppColors.primary,
    this.textColor = AppColors.textDark,
    this.fontSize = 20,
    this.label = 'Kalcera',
  });

  final Color iconColor;
  final Color textColor;
  final double fontSize;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(fontSize * 1.0, fontSize * 1.1),
          painter: StrideLogoPainter(color: iconColor),
        ),
        SizedBox(width: fontSize * 0.2),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class StrideLogoPainter extends CustomPainter {
  StrideLogoPainter({this.color = Colors.white});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07 + 1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    canvas.drawPath(
      Path()
        ..moveTo(w * 0.42, h * 0.02)
        ..lineTo(w * 0.02, h * 0.70),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.42, h * 0.02)
        ..lineTo(w * 0.98, h * 0.62)
        ..lineTo(w * 0.30, h * 0.62)
        ..lineTo(w * 0.62, h * 0.98),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.36, h * 0.30)
        ..lineTo(w * 0.62, h * 0.62),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant StrideLogoPainter old) => old.color != color;
}