import 'package:flutter/foundation.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';

/// Data profil SEMENTARA di memori. Nanti disambungkan ke backend.
class ProfileRepository extends ChangeNotifier {
  ProfileRepository._();
  static final ProfileRepository instance = ProfileRepository._();

  String? _editedName;
  String? _editedFor; // email pemilik nama yang diubah

  double weightKg = 60;
  double heightCm = 165;
  final DateTime joinedAt = DateTime.now();

  String get name {
    final u = AuthRepository.instance.currentUser;
    if (_editedName != null && _editedFor == u?.email) return _editedName!;
    return u?.name ?? 'Pengguna';
  }

  String get email => AuthRepository.instance.currentUser?.email ?? '';

  void update({
    required String name,
    required double weightKg,
    required double heightCm,
  }) {
    final u = AuthRepository.instance.currentUser;
    _editedName = name.trim();
    _editedFor = u?.email;
    this.weightKg = weightKg;
    this.heightCm = heightCm;
    if (u != null) {
      AuthRepository.instance.currentUser =
          AppUser(name: _editedName!, email: u.email);
    }
    notifyListeners();
  }
}