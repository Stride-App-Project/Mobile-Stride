import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/user_avatar.dart';
import '../data/profile_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameC;
  late final TextEditingController _weightC;
  late final TextEditingController _heightC;

  @override
  void initState() {
    super.initState();
    final p = ProfileRepository.instance;
    _nameC = TextEditingController(text: p.name);
    _weightC = TextEditingController(text: Formatters.compact(p.weightKg));
    _heightC = TextEditingController(text: Formatters.compact(p.heightCm));
    _nameC.addListener(() => setState(() {})); // inisial avatar ikut berubah
  }

  @override
  void dispose() {
    _nameC.dispose();
    _weightC.dispose();
    _heightC.dispose();
    super.dispose();
  }

  double _parse(String s) => double.parse(s.trim().replaceAll(',', '.'));

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    ProfileRepository.instance.update(
      name: _nameC.text,
      weightKg: _parse(_weightC.text),
      heightCm: _parse(_heightC.text),
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Profil diperbarui.')));
  }

  @override
  Widget build(BuildContext context) {
    final decimalOnly = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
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
                            'Edit profil',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: UserAvatar(
                          name: _nameC.text,
                          size: 88,
                          showCameraBadge: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: GestureDetector(
                          onTap: () => ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(
                              content: Text('Ubah foto segera hadir.'))),
                          child: const Text(
                            'Ubah foto',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      LabeledField(
                        label: 'Nama lengkap',
                        controller: _nameC,
                        keyboardType: TextInputType.name,
                        validator: Validators.name,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: LabeledField(
                              label: 'Berat badan',
                              controller: _weightC,
                              suffix: 'kg',
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              inputFormatters: decimalOnly,
                              validator: (v) => Validators.number(v,
                                  label: 'Berat', min: 20, max: 300),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: LabeledField(
                              label: 'Tinggi badan',
                              controller: _heightC,
                              suffix: 'cm',
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              inputFormatters: decimalOnly,
                              textInputAction: TextInputAction.done,
                              validator: (v) => Validators.number(v,
                                  label: 'Tinggi', min: 100, max: 250),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEFE6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline,
                                size: 14, color: AppColors.primary),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Data tubuh membantu menghitung estimasi kalori aktivitasmu dengan lebih akurat.',
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 1.5,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                children: [
                  PrimaryButton(label: 'Simpan Perubahan', onPressed: _save),
                  const SizedBox(height: 10),
                  const Text(
                    'Data pribadimu hanya terlihat olehmu.',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}