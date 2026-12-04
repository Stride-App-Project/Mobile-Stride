import 'package:flutter/foundation.dart';
import '../../activity/data/dummy_activities.dart';
import '../../activity/domain/activity.dart';
import '../../auth/data/auth_repository.dart';

/// Menyimpan state profil, target mingguan, dan daftar aktivitas agar saling sinkron.
class ProfileStore extends ChangeNotifier {
  ProfileStore._();
  static final ProfileStore instance = ProfileStore._();

  String? _customName;
  double weightKg = 60;
  double heightCm = 165;
  double weeklyTargetKm = 20;
  final List<Activity> activities = List<Activity>.of(dummyActivities);

  String get displayName {
    if (_customName != null && _customName!.trim().isNotEmpty) {
      return _customName!.trim();
    }
    return AuthRepository.instance.currentUser?.name ?? 'Rina Putri';
  }

  String get email =>
      AuthRepository.instance.currentUser?.email ?? 'rina.putri@gmail.com';

  String get joinedLabel => 'Bergabung sejak Oktober 2026';

  double get totalDistanceKm {
    double sum = 0;
    for (final item in activities) {
      final cleaned = item.distance.replaceAll(RegExp(r'[^0-9,.]'), '').replaceAll(',', '.');
      sum += double.tryParse(cleaned) ?? 0;
    }
    return sum;
  }

  String get formattedTotalDistance =>
      '${totalDistanceKm.toStringAsFixed(1).replaceAll('.', ',')} km';

  int get totalActivities => activities.length;

  /// Jarak minggu ini (simulasi 12 km default sesuai desain jika belum ada input baru)
  double get weeklyDistanceKm {
    double sum = 0;
    for (final item in activities) {
      if (item.dateLabel.contains('Hari ini') ||
          item.dateLabel.contains('Kemarin') ||
          item.dateLabel.contains('23 Okt')) {
        final cleaned = item.distance.replaceAll(RegExp(r'[^0-9,.]'), '').replaceAll(',', '.');
        sum += double.tryParse(cleaned) ?? 0;
      }
    }
    return sum > 0 ? sum : 12.0;
  }

  void updateProfile({
    required String name,
    required double weight,
    required double height,
  }) {
    _customName = name;
    weightKg = weight;
    heightCm = height;
    notifyListeners();
  }

  void updateWeeklyTarget(double targetKm) {
    weeklyTargetKm = targetKm;
    notifyListeners();
  }

  void addActivity(Activity activity) {
    activities.insert(0, activity);
    notifyListeners();
  }

  void updateActivity(int index, Activity updated) {
    if (index >= 0 && index < activities.length) {
      activities[index] = updated;
      notifyListeners();
    }
  }

  void removeActivity(int index) {
    if (index >= 0 && index < activities.length) {
      activities.removeAt(index);
      notifyListeners();
    }
  }
}