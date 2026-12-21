import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class SegmentScreen extends StatelessWidget {
  const SegmentScreen({super.key});

  static const _leaders = [
    (rank: 1, name: 'Dimas Pratama', time: '03:24'),
    (rank: 2, name: 'Ayu Lestari', time: '03:36'),
    (rank: 3, name: 'Bima Saputra', time: '03:48'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Segment',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          children: [
            const Text(
              'Sprint Lingkar GBK',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Senayan, Jakarta · Lari',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),
            // Peta Segment 0,80 km
            Container(
              height: 195,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE9ECE8),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomPaint(
                  painter: _SegmentMapPainter(),
                  child: Stack(
                    children: [
                      const Positioned(
                        left: 14,
                        top: 12,
                        child: Text(
                          'Jl. Gerbang Pemuda',
                          style:
                              TextStyle(fontSize: 10, color: AppColors.textGrey),
                        ),
                      ),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Text(
                            'Segmen · 0,80 km',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const Positioned(
                        right: 10,
                        bottom: 8,
                        child: Text(
                          '© OpenStreetMap',
                          style:
                              TextStyle(fontSize: 9, color: AppColors.textGrey),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Statistik Segmen
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child:
                        _SegmentStat(value: '0,80 km', label: 'Panjang segmen'),
                  ),
                  Expanded(
                    child: _SegmentStat(value: '4 m', label: 'Elevasi naik'),
                  ),
                  Expanded(
                    child: _SegmentStat(value: 'Datar', label: 'Medan'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Waktu tercepat',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Sepanjang waktu · 128 pelari',
              style: TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
            const SizedBox(height: 12),
            for (final item in _leaders) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${item.rank}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: item.rank == 1
                              ? AppColors.primary
                              : AppColors.textGrey,
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 17,
                      backgroundColor:
                          AppColors.primary.withValues(alpha: 0.15),
                      child: Text(
                        item.name[0],
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Text(
                      item.time,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: item.rank == 1
                            ? AppColors.primary
                            : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _SegmentStat extends StatelessWidget {
  const _SegmentStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
        ),
      ],
    );
  }
}

class _SegmentMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = const Color(0xFFD5E0D2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.54, size.height * 0.52),
          width: size.width * 0.54,
          height: size.height * 0.54,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    final fullLoop = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.30)
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.30, size.height * 0.72)
      ..lineTo(size.width * 0.24, size.height * 0.44)
      ..lineTo(size.width * 0.42, size.height * 0.22)
      ..lineTo(size.width * 0.78, size.height * 0.38)
      ..lineTo(size.width * 0.62, size.height * 0.78)
      ..close();

    canvas.drawPath(path, fullLoop);

    // Sorotan segmen bawah
    final highlight = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.30, size.height * 0.72),
      Offset(size.width * 0.62, size.height * 0.78),
      highlight,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
