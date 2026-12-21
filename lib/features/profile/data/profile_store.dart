import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';
import '../../activity/data/activity_repository.dart';
import '../../activity/domain/activity.dart';
import '../../auth/data/auth_repository.dart';

/// Menyimpan state profil, target mingguan, dan data ringkasan aktivitas dari backend.
class ProfileStore extends ChangeNotifier {
  ProfileStore._() {
    ActivityRepository.instance.addListener(_syncFromActivities);
  }
  static final ProfileStore instance = ProfileStore._();

  String? _customName;
  double weightKg = 60;
  double heightCm = 165;
  double weeklyTargetKm = 20;
  double _backendTotalDistanceKm = 0;
  int _backendTotalActivities = 0;
  double? _backendWeeklyDistanceKm;
  bool isLoading = false;

  void _syncFromActivities() {
    notifyListeners();
  }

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
    if (_backendTotalDistanceKm > 0) return _backendTotalDistanceKm;
    double sum = 0;
    for (final item in activities) {
      sum += item.distanceKm;
    }
    return sum;
  }

  String get formattedTotalDistance =>
      '${totalDistanceKm.toStringAsFixed(1).replaceAll('.', ',')} km';

  int get totalActivities {
    if (_backendTotalActivities > 0) return _backendTotalActivities;
    return activities.length;
  }

  List<Activity> get activities => ActivityRepository.instance.all;

  double get weeklyDistanceKm {
    if (_backendWeeklyDistanceKm != null) return _backendWeeklyDistanceKm!;
    double sum = 0;
    for (final item in activities) {
      final now = DateTime.now();
      final diff = now.difference(item.startedAt).inDays;
      if (diff <= 7) {
        sum += item.distanceKm;
      }
    }
    return sum;
  }

  Future<void> refreshProfile() async {
    if (ApiService.instance.authToken == null) return;
    isLoading = true;
    notifyListeners();

    try {
      final me = await ApiService.instance.getMe();
      if (me.containsKey('name')) _customName = me['name']?.toString();
      if (me.containsKey('weight_kg') && me['weight_kg'] != null) {
        weightKg = (me['weight_kg'] as num).toDouble();
      }
      if (me.containsKey('weekly_target_km') && me['weekly_target_km'] != null) {
        weeklyTargetKm = (me['weekly_target_km'] as num).toDouble();
      }

      final totals = me['totals'] as Map<String, dynamic>? ?? {};
      if (totals.containsKey('distance_m')) {
        _backendTotalDistanceKm =
            ((totals['distance_m'] as num).toDouble()) / 1000.0;
      }
      if (totals.containsKey('activities')) {
        _backendTotalActivities = (totals['activities'] as num).toInt();
      }

      // Ambil ringkasan mingguan dari /stats/summary
      try {
        final stats = await ApiService.instance.getStatsSummary(period: 'week');
        final targetInfo = stats['target'] as Map<String, dynamic>? ?? {};
        if (targetInfo.containsKey('done_km') && targetInfo['done_km'] != null) {
          _backendWeeklyDistanceKm =
              (targetInfo['done_km'] as num).toDouble();
        }
        if (targetInfo.containsKey('target_km') &&
            targetInfo['target_km'] != null) {
          weeklyTargetKm = (targetInfo['target_km'] as num).toDouble();
        }
      } catch (_) {}
    } catch (e) {
      debugPrint('Failed to refresh profile from backend: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String name,
    required double weight,
    required double height,
  }) async {
    _customName = name;
    weightKg = weight;
    heightCm = height;
    notifyListeners();

    if (ApiService.instance.authToken != null) {
      try {
        await ApiService.instance.updateMe(
          name: name,
          weightKg: weight,
        );
      } catch (e) {
        debugPrint('Failed to update me on backend: $e');
      }
    }
  }

  Future<void> updateWeeklyTarget(double targetKm) async {
    weeklyTargetKm = targetKm;
    notifyListeners();

    if (ApiService.instance.authToken != null) {
      try {
        await ApiService.instance.updateMe(
          weeklyTargetKm: targetKm,
        );
      } catch (e) {
        debugPrint('Failed to update weekly target on backend: $e');
      }
    }
  }

  Future<void> addActivity(Activity activity) async {
    await ActivityRepository.instance.add(activity);
    notifyListeners();
  }

  Future<void> updateActivity(int index, Activity updated) async {
    await ActivityRepository.instance.update(updated);
    notifyListeners();
  }

  Future<void> removeActivity(int index) async {
    final list = activities;
    if (index >= 0 && index < list.length) {
      await ActivityRepository.instance.remove(list[index].id);
      notifyListeners();
    }
  }
}
