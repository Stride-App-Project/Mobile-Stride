import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../profile/data/profile_repository.dart';
import '../data/activity_repository.dart';
import '../domain/activity.dart';
import '../domain/calorie_estimator.dart';

class ManualInputScreen extends StatefulWidget {
  const ManualInputScreen({super.key});

  @override
  State<ManualInputScreen> createState() => _ManualInputScreenState();
}

class _ManualInputScreenState extends State<ManualInputScreen> {
  ActivityType _type = ActivityType.lari;
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();

  final _distanceC = TextEditingController();
  final _hourC = TextEditingController(text: '00');
  final _minC = TextEditingController(text: '00');
  final _secC = TextEditingController(text: '00');

  @override
  void dispose() {
    _distanceC.dispose();
    _hourC.dispose();
    _minC.dispose();
    _secC.dispose();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  ThemeData _pickerTheme(BuildContext ctx) => Theme.of(ctx).copyWith(
    colorScheme: const ColorScheme.light(primary: AppColors.primary),
  );

  Future<void> _pickType() async {
    final picked = await showModalBottomSheet<ActivityType>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jenis aktivitas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              for (final t in ActivityType.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(t.icon, color: AppColors.primary),
                  title: Text(t.shortLabel),
                  trailing: t == _type
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(ctx, t),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _type = picked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(data: _pickerTheme(ctx), child: child!),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (ctx, child) => Theme(data: _pickerTheme(ctx), child: child!),
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  void _save() {
    final km = double.tryParse(_distanceC.text.trim().replaceAll(',', '.'));
    if (km == null || km <= 0) return _toast('Isi jarak dengan angka lebih dari 0.');
    if (km > 500) return _toast('Jarak terlalu jauh. Maksimal 500 km.');

    final h = int.tryParse(_hourC.text) ?? 0;
    final m = int.tryParse(_minC.text) ?? 0;
    final s = int.tryParse(_secC.text) ?? 0;
    final sec = h * 3600 + m * 60 + s;
    if (sec < 60) return _toast('Durasi minimal 1 menit.');

    final startedAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    if (startedAt.isAfter(DateTime.now())) {
      return _toast('Waktu mulai tidak boleh di masa depan.');
    }

    final repo = ActivityRepository.instance;
    final verb = _type == ActivityType.sepeda ? 'Gowes' : _type.shortLabel;
    final secPerKm = (sec / km).round();

    repo.add(
      Activity(
        id: repo.newId(),
        type: _type,
        title: '$verb ${Formatters.partOfDay(startedAt)}',
        startedAt: startedAt,
        distanceKm: km,
        durationSec: sec,
        location: 'Input manual',
        calories: CalorieEstimator.estimate(
          type: _type,
          durationSec: sec,
          weightKg: ProfileRepository.instance.weightKg,
        ),
        elevation: 0,
        bestPaceSec: secPerKm,
        mapVariant: repo.all.length % 3,
        isManual: true,
      ),
    );

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Aktivitas ditambahkan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final decimalOnly = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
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
                          'Input manual aktivitas',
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
                      'Setiap gerak berarti.',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Lupa merekam? Tambahkan aktivitasmu di sini.',
                      style:
                      TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 20),
                    _PickerField(
                      label: 'Jenis aktivitas',
                      value: _type.shortLabel,
                      icon: Icons.keyboard_arrow_down,
                      onTap: _pickType,
                    ),
                    const SizedBox(height: 14),
                    _PickerField(
                      label: 'Tanggal',
                      value: Formatters.longDate(_date),
                      icon: Icons.calendar_today_outlined,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 14),
                    _PickerField(
                      label: 'Jam mulai',
                      value: '${_two(_time.hour)}.${_two(_time.minute)}',
                      icon: Icons.schedule,
                      onTap: _pickTime,
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: 'Jarak',
                      controller: _distanceC,
                      hint: '0,0',
                      suffix: 'km',
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: decimalOnly,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Durasi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: LabeledField(
                            controller: _hourC,
                            suffix: 'jam',
                            keyboardType: TextInputType.number,
                            inputFormatters: digitsOnly,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LabeledField(
                            controller: _minC,
                            suffix: 'menit',
                            keyboardType: TextInputType.number,
                            inputFormatters: digitsOnly,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LabeledField(
                            controller: _secC,
                            suffix: 'detik',
                            keyboardType: TextInputType.number,
                            inputFormatters: digitsOnly,
                            textInputAction: TextInputAction.done,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 13, color: AppColors.textGrey),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Aktivitas manual tidak menyertakan peta rute GPS.',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textGrey),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(label: 'Simpan', onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textDark),
                  ),
                ),
                Icon(icon, size: 18, color: AppColors.textGrey),
              ],
            ),
          ),
        ),
      ],
    );
  }
}