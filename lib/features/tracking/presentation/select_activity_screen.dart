import 'package:flutter/material.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../activity/domain/activity.dart';
import 'tracking_screen.dart';

class SelectActivityScreen extends StatefulWidget {
  const SelectActivityScreen({super.key});

  @override
  State<SelectActivityScreen> createState() => _SelectActivityScreenState();
}

class _SelectActivityScreenState extends State<SelectActivityScreen> {
  ActivityType _selected = ActivityType.lari;

  static const _softOrange = Color(0xFFFFEFE6);
  static const _gpsGreen = Color(0xFF3BA776);

  Future<void> _start() async {
    final status = await LocationService.ensurePermission();
    if (!mounted) return;
    if (status != LocationStatus.granted) {
      await _showPermissionDialog(status);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TrackingScreen(type: _selected)),
    );
  }

  Future<void> _showPermissionDialog(LocationStatus status) async {
    final serviceOff = status == LocationStatus.serviceDisabled;
    final forever = status == LocationStatus.deniedForever;
    final needSettings = serviceOff || forever;

    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(serviceOff ? 'GPS belum aktif' : 'Izin lokasi diperlukan'),
        content: Text(
          serviceOff
              ? 'Nyalakan lokasi perangkat agar Kalcera bisa merekam jejakmu.'
              : forever
              ? 'Izin lokasi ditolak permanen. Aktifkan lewat pengaturan aplikasi.'
              : 'Kalcera butuh izin lokasi untuk merekam rute dan jarakmu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              needSettings ? 'Buka pengaturan' : 'Coba lagi',
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );

    if (go != true) return;
    if (needSettings) {
      await LocationService.openSettings(status);
    } else if (mounted) {
      _start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.arrow_back,
                          size: 20, color: AppColors.textDark),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Mulai aktivitas',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'Hari ini mau apa?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pilih aktivitasmu. Kami rekam jejaknya.',
                style: TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
              const SizedBox(height: 24),
              for (final type in ActivityType.values)
                _OptionCard(
                  type: type,
                  selected: type == _selected,
                  onTap: () => setState(() => _selected = type),
                ),
              const Spacer(),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.gps_fixed, size: 12, color: _gpsGreen),
                  SizedBox(width: 6),
                  Text(
                    'GPS siap · Sinyal akurat',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Mulai',
                icon: Icons.play_arrow_outlined,
                onPressed: _start,
              ),
              const SizedBox(height: 10),
              const Center(
                child: Text(
                  'Pastikan lokasi perangkat tetap aktif.',
                  style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final ActivityType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? _SelectActivityScreenState._softOrange
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(type.icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.shortLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    type.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            selected
                ? Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check,
                  size: 14, color: Colors.white),
            )
                : Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}