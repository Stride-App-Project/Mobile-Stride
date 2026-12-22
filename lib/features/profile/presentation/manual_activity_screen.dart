import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../activity/domain/activity.dart';
import '../data/profile_store.dart';

class ManualActivityScreen extends StatefulWidget {
  const ManualActivityScreen({super.key});

  @override
  State<ManualActivityScreen> createState() => _ManualActivityScreenState();
}

class _ManualActivityScreenState extends State<ManualActivityScreen> {
  ActivityType _selectedType = ActivityType.lari;
  final _dateCtrl = TextEditingController(text: '30 Oktober 2026');
  final _timeCtrl = TextEditingController(text: '06.15');
  final _distanceCtrl = TextEditingController(text: '5,0');
  final _hourCtrl = TextEditingController(text: '00');
  final _minCtrl = TextEditingController(text: '40');
  final _secCtrl = TextEditingController(text: '00');

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _distanceCtrl.dispose();
    _hourCtrl.dispose();
    _minCtrl.dispose();
    _secCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2026, 10, 30),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      const months = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      setState(() {
        _dateCtrl.text = '${picked.day} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 6, minute: 15),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() => _timeCtrl.text = '$hh.$mm');
    }
  }

  bool _isSaving = false;
  bool _shareToCommunity = false;
  String _shareVisibility = 'followers';

  Future<void> _save() async {
    if (_isSaving) return;
    final distVal =
        double.tryParse(_distanceCtrl.text.replaceAll(',', '.').trim()) ?? 0;
    if (distVal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan jarak aktivitas yang valid.')),
      );
      return;
    }

    final h = int.tryParse(_hourCtrl.text) ?? 0;
    final m = int.tryParse(_minCtrl.text) ?? 0;
    final s = int.tryParse(_secCtrl.text) ?? 0;
    final totalSec = (h * 3600) + (m * 60) + s;
    final totalMinutes = totalSec / 60.0;

    final durationText = h > 0
        ? '${h}j ${m.toString().padLeft(2, '0')}m'
        : '${m > 0 ? m : 1}m';

    String paceText = '6:00';
    if (totalMinutes > 0 && distVal > 0) {
      if (_selectedType == ActivityType.sepeda) {
        final speed = distVal / (totalMinutes / 60);
        paceText = speed.toStringAsFixed(1).replaceAll('.', ',');
      } else {
        final pace = totalMinutes / distVal;
        final pMin = pace.floor();
        final pSec = ((pace - pMin) * 60).round().toString().padLeft(2, '0');
        paceText = '$pMin:$pSec';
      }
    }

    setState(() => _isSaving = true);

    final newActivity = Activity(
      type: _selectedType,
      title: '${_selectedType.shortLabel} manual',
      dateLabel: '${_dateCtrl.text} · ${_timeCtrl.text}',
      distanceKm: distVal,
      durationSec: totalSec,
      distance: '${distVal.toStringAsFixed(1).replaceAll('.', ',')} km',
      duration: durationText,
      pace: paceText,
      visibility: _shareToCommunity ? _shareVisibility : 'private',
      isManual: true,
    );

    await ProfileStore.instance.addActivity(newActivity);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Aktivitas manual berhasil ditambahkan.')),
    );
  }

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
          'Input manual aktivitas',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Setiap gerak berarti.',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Lupa merekam? Tambahkan aktivitasmu di sini.',
                      style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 20),
                    const _FieldLabel('Jenis aktivitas'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<ActivityType>(
                          value: _selectedType,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textGrey),
                          items: ActivityType.values.map((t) {
                            return DropdownMenuItem(
                              value: t,
                              child: Text(
                                t.shortLabel,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedType = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Tanggal'),
                    _PickerField(
                      controller: _dateCtrl,
                      icon: Icons.calendar_today_outlined,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Jam mulai'),
                    _PickerField(
                      controller: _timeCtrl,
                      icon: Icons.access_time,
                      onTap: _pickTime,
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Jarak'),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _distanceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          suffixText: 'km  ',
                          suffixStyle: TextStyle(fontSize: 13, color: AppColors.textGrey),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Durasi'),
                    Row(
                      children: [
                        Expanded(child: _DurationBox(controller: _hourCtrl, unit: 'jam')),
                        const SizedBox(width: 10),
                        Expanded(child: _DurationBox(controller: _minCtrl, unit: 'menit')),
                        const SizedBox(width: 10),
                        Expanded(child: _DurationBox(controller: _secCtrl, unit: 'detik')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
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
                                for (final opt in const [
                                  (
                                    value: 'followers',
                                    label: 'Pengikut',
                                    icon: Icons.people_outline
                                  ),
                                  (
                                    value: 'public',
                                    label: 'Publik',
                                    icon: Icons.public
                                  ),
                                ])
                                  InkWell(
                                    onTap: () => setState(
                                        () => _shareVisibility = opt.value),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 9),
                                      decoration: BoxDecoration(
                                        color: _shareVisibility == opt.value
                                            ? AppColors.primary
                                            : AppColors.primary
                                                .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            opt.icon,
                                            size: 15,
                                            color: _shareVisibility == opt.value
                                                ? Colors.white
                                                : AppColors.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            opt.label,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  _shareVisibility == opt.value
                                                      ? Colors.white
                                                      : AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      children: [
                        Icon(Icons.info_outline, size: 15, color: AppColors.textGrey),
                        SizedBox(width: 8),
                        Text(
                          'Aktivitas manual tidak menyertakan peta rute GPS.',
                          style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.controller,
    required this.icon,
    required this.onTap,
  });

  final TextEditingController controller;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                controller.text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
            Icon(icon, size: 18, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}

class _DurationBox extends StatelessWidget {
  const _DurationBox({required this.controller, required this.unit});
  final TextEditingController controller;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          Text(unit, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}