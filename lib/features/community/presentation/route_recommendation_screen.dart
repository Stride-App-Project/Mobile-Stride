import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class RouteRecommendationScreen extends StatefulWidget {
  const RouteRecommendationScreen({super.key});

  @override
  State<RouteRecommendationScreen> createState() =>
      _RouteRecommendationScreenState();
}

class _RouteRecommendationScreenState extends State<RouteRecommendationScreen> {
  int _selectedRoute = 0;

  static const _routes = [
    (
      name: 'Lingkar GBK',
      meta: '5,2 km · Mudah · Jalan beraspal',
      tag: 'Lari & jalan kaki',
      duration: '±32 menit',
    ),
    (
      name: 'Taman Kota',
      meta: '3,2 km · Mudah · Teduh & datar',
      tag: 'Jalan santai',
      duration: '±22 menit',
    ),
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
          'Rekomendasi rute',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  // Ilustrasi Peta Rute Rekomendasi
                  Container(
                    height: 225,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9ECE8),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: CustomPaint(
                        painter: _RecommendationMapPainter(),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 42,
                              left: 135,
                              child: _MapBadge(
                                  text: '3,2 km', active: _selectedRoute == 1),
                            ),
                            Center(
                              child: _MapBadge(
                                  text: '5,2 km', active: _selectedRoute == 0),
                            ),
                            const Positioned(
                              bottom: 24,
                              right: 26,
                              child: _MapBadge(text: '7,5 km', active: false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Di sekitar Senayan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '3 rute dalam radius 5 km dari lokasi Anda',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 14),
                  for (int i = 0; i < _routes.length; i++) ...[
                    GestureDetector(
                      onTap: () => setState(() => _selectedRoute = i),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _selectedRoute == i
                                ? AppColors.primary
                                : AppColors.border,
                            width: _selectedRoute == i ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _routes[i].name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                if (_selectedRoute != i)
                                  const Icon(Icons.chevron_right,
                                      size: 18, color: AppColors.hint),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _routes[i].meta,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textGrey),
                            ),
                            if (_selectedRoute == i) ...[
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _routes[i].tag,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _routes[i].duration,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final chosen = _routes[_selectedRoute].name;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Rute "$chosen" siap digunakan!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Mulai Rute Ini',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapBadge extends StatelessWidget {
  const _MapBadge({required this.text, required this.active});
  final String text;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: active ? Colors.white : AppColors.textDark,
        ),
      ),
    );
  }
}

class _RecommendationMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = const Color(0xFFD5E0D2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.52, size.height * 0.52),
          width: size.width * 0.50,
          height: size.height * 0.50,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4.5
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.72)
      ..lineTo(size.width * 0.22, size.height * 0.44)
      ..lineTo(size.width * 0.40, size.height * 0.22)
      ..lineTo(size.width * 0.76, size.height * 0.38)
      ..lineTo(size.width * 0.60, size.height * 0.78)
      ..close();

    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
