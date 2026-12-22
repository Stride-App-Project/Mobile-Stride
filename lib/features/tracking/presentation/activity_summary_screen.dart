import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../activity/data/activity_repository.dart';
import '../../activity/domain/activity.dart';
import 'tracking_map.dart';

class ActivitySummaryScreen extends StatefulWidget {
  const ActivitySummaryScreen({
    super.key,
    required this.type,
    required this.distanceKm,
    required this.durationSec,
    required this.startedAt,
    required this.route,
  });

  final ActivityType type;
  final double distanceKm;
  final int durationSec;
  final DateTime startedAt;
  final List<LatLng> route;

  @override
  State<ActivitySummaryScreen> createState() => _ActivitySummaryScreenState();
}

class _ActivitySummaryScreenState extends State<ActivitySummaryScreen> {
  static const _red = Color(0xFFE5484D);
  late final TextEditingController _nameC;

  int get _secPerKm => widget.distanceKm > 0
      ? (widget.durationSec / widget.distanceKm).round()
      : 0;

  bool get _isBike => widget.type == ActivityType.sepeda;

  String get _defaultName {
    final verb = _isBike ? 'Gowes' : widget.type.shortLabel;
    return '$verb ${Formatters.partOfDay(widget.startedAt)}';
  }

  // Nama tempat belum diambil dari internet, jadi sementara tampil koordinat
  String get _locationLabel {
    if (widget.route.isEmpty) return 'Lokasi tidak tersedia';
    final p = widget.route.first;
    return '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}';
  }

  bool _isSaving = false;
  bool _shareToCommunity = false;
  String _shareVisibility = 'followers';

  @override
  void initState() {
    super.initState();
    _nameC = TextEditingController(text: _defaultName);
  }

  @override
  void dispose() {
    _nameC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final repo = ActivityRepository.instance;
    final km = widget.distanceKm;
    final kcalPerKm = switch (widget.type) {
      ActivityType.lari => 60,
      ActivityType.jalan => 45,
      ActivityType.sepeda => 30,
    };
    final name = _nameC.text.trim().isEmpty ? _defaultName : _nameC.text.trim();

    await repo.add(
      Activity(
        id: repo.newId(),
        type: widget.type,
        title: name,
        startedAt: widget.startedAt,
        distanceKm: km,
        durationSec: widget.durationSec,
        calories: (km * kcalPerKm).round(),
        elevation: (km * 4.6).round(),
        bestPaceSec: (_secPerKm * 0.92).round(),
        mapVariant: repo.all.length % 3,
        location: _locationLabel,
        route: widget.route,
        visibility: _shareToCommunity ? _shareVisibility : 'private',
      ),
    );

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((r) => r.isFirst);
    messenger.showSnackBar(
      const SnackBar(content: Text('Aktivitas tersimpan di jejakmu.')),
    );
  }

  Future<void> _discard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buang aktivitas ini?'),
        content: const Text('Rekaman ini tidak akan disimpan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Buang', style: TextStyle(color: _red)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((r) => r.isFirst);
    messenger.showSnackBar(
      const SnackBar(content: Text('Aktivitas dibuang.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  InkWell(
                    onTap: _discard,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.arrow_back,
                          size: 20, color: AppColors.textDark),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Ringkasan aktivitas',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Jejak hebat hari ini!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                Formatters.fullDate(widget.startedAt),
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              const SizedBox(height: 16),
              MapCard(route: widget.route, height: 230),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(widget.type.icon,
                            size: 14, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          '${widget.type.shortLabel} · $_locationLabel',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _Stat(
                          value: Formatters.distance(widget.distanceKm),
                          unit: 'km',
                          label: 'Jarak',
                        ),
                        _Stat(
                          value: Formatters.duration(widget.durationSec),
                          label: 'Durasi',
                        ),
                        _Stat(
                          value: _isBike
                              ? Formatters.speed(_secPerKm)
                              : Formatters.pace(_secPerKm),
                          label:
                          _isBike ? 'Kecepatan rata-rata' : 'Pace rata-rata',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isBike
                          ? 'Kecepatan dalam km/jam'
                          : 'Pace dalam menit/km',
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Nama aktivitas',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameC,
                textInputAction: TextInputAction.done,
                style: const TextStyle(fontSize: 14, color: AppColors.textDark),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.share_outlined,
                            size: 18, color: AppColors.primary),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bagikan ke komunitas',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                'Tampilkan aktivitas ini di feed komunitas',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _shareToCommunity,
                          activeTrackColor: AppColors.primary,
                          onChanged: (val) =>
                              setState(() => _shareToCommunity = val),
                        ),
                      ],
                    ),
                    if (_shareToCommunity) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _VisibilityChoice(
                            label: 'Pengikut',
                            icon: Icons.people_outline,
                            selected: _shareVisibility == 'followers',
                            onTap: () =>
                                setState(() => _shareVisibility = 'followers'),
                          ),
                          _VisibilityChoice(
                            label: 'Publik',
                            icon: Icons.public,
                            selected: _shareVisibility == 'public',
                            onTap: () =>
                                setState(() => _shareVisibility = 'public'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Simpan', onPressed: _save),
              const SizedBox(height: 4),
              Center(
                child: TextButton.icon(
                  onPressed: _discard,
                  icon: const Icon(Icons.delete_outline, size: 16, color: _red),
                  label: const Text(
                    'Buang',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _red,
                    ),
                  ),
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.unit});
  final String value;
  final String? unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                letterSpacing: -0.5,
              ),
              children: [
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textGrey,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _VisibilityChoice extends StatelessWidget {
  const _VisibilityChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}