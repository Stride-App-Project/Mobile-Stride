import 'package:flutter/foundation.dart';
import '../../../core/services/api_client.dart';
import '../../activity/domain/activity.dart';
import '../../auth/data/auth_repository.dart';

class DailySummaryBar {
  const DailySummaryBar({
    required this.date,
    required this.distanceKm,
    required this.durationSec,
    required this.activities,
    this.calories,
  });

  final String date;
  final double distanceKm;
  final int durationSec;
  final int activities;
  final int? calories;
}

class ProfileStore extends ChangeNotifier {
  ProfileStore._();
  static final ProfileStore instance = ProfileStore._();

  final _api = ApiClient.instance;

  int? userId;
  String? _customName;
  String? _customEmail;
  String photoUrl = '';
  Uint8List? localPhotoBytes;
  double weightKg = 60;
  double heightCm = 165;
  double weeklyTargetKm = 20;

  double totalDistanceKm = 0;
  int totalDurationSec = 0;
  int totalActivities = 0;
  int followersCount = 0;
  int followingCount = 0;
  final List<Activity> activities = [];

  bool caloriesAvailable = false;
  double targetDoneKm = 0;
  double targetPercent = 0;
  List<DailySummaryBar> summaryDays = [];

  bool isLoading = false;
  String? errorMessage;

  String get displayName {
    if (_customName != null && _customName!.trim().isNotEmpty) {
      return _customName!.trim();
    }
    return AuthRepository.instance.currentUser?.name ?? 'Pengguna';
  }

  String get email {
    if (_customEmail != null && _customEmail!.trim().isNotEmpty) {
      return _customEmail!.trim();
    }
    return AuthRepository.instance.currentUser?.email ?? '';
  }

  String get joinedLabel => 'Bergabung sejak Oktober 2026';

  double get weeklyDistanceKm => targetDoneKm;

  String get formattedTotalDistance =>
      '${totalDistanceKm.toStringAsFixed(1).replaceAll('.', ',')} km';

  static String typeToApi(ActivityType type) => switch (type) {
    ActivityType.lari => 'run',
    ActivityType.jalan => 'walk',
    ActivityType.sepeda => 'cycle',
  };

  static ActivityType typeFromApi(String? raw) => switch (raw) {
    'walk' => ActivityType.jalan,
    'cycle' => ActivityType.sepeda,
    _ => ActivityType.lari,
  };

  void setLocalPhoto(Uint8List? bytes) {
    localPhotoBytes = bytes;
    notifyListeners();
  }

  Future<void> refreshProfile() => fetchProfile();

  Future<void> fetchProfile() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.get('/me') as Map<String, dynamic>;
      userId = (data['id'] as num?)?.toInt();
      _customName = data['name']?.toString() ?? _customName;
      _customEmail = data['email']?.toString() ?? _customEmail;
      photoUrl = data['photo_url']?.toString() ?? '';
      if (photoUrl.isNotEmpty) {
        localPhotoBytes = null;
      }
      weightKg = (data['weight_kg'] as num?)?.toDouble() ?? weightKg;
      weeklyTargetKm =
          (data['weekly_target_km'] as num?)?.toDouble() ?? weeklyTargetKm;

      final totals = data['totals'] as Map<String, dynamic>?;
      if (totals != null) {
        totalDistanceKm =
            ((totals['distance_m'] as num?)?.toDouble() ?? 0) / 1000;
        totalDurationSec = (totals['duration_s'] as num?)?.toInt() ?? 0;
        totalActivities = (totals['activities'] as num?)?.toInt() ?? 0;
      }

      if (userId != null) {
        try {
          final u = await _api.get('/users/$userId') as Map<String, dynamic>;
          followersCount = (u['followers_count'] as num?)?.toInt() ?? 0;
          followingCount = (u['following_count'] as num?)?.toInt() ?? 0;
        } catch (_) {
          // Biarkan 0 jika endpoint user detail belum tersedia
        }
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> uploadPhoto(
    Uint8List bytes, {
    String filename = 'photo.jpg',
  }) async {
    final data = await _api.uploadFile(
      '/me/photo',
      field: 'photo',
      bytes: bytes,
      filename: filename,
    ) as Map<String, dynamic>;
    photoUrl = data['photo_url']?.toString() ?? photoUrl;
    localPhotoBytes = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? photoUrl,
    double? weightKg,
    double? weight,
    double? heightCm,
    double? height,
    double? weeklyTargetKm,
  }) async {
    final finalWeight = weightKg ?? weight;
    final finalHeight = heightCm ?? height;

    if (finalWeight != null && finalWeight <= 0) {
      throw ApiException(400, 'Berat badan harus lebih dari 0');
    }

    final body = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      if (photoUrl != null) 'photo_url': photoUrl.trim(),
      if (finalWeight != null) 'weight_kg': finalWeight,
      if (weeklyTargetKm != null) 'weekly_target_km': weeklyTargetKm,
    };

    final data = await _api.put('/me', body: body) as Map<String, dynamic>;
    if (finalHeight != null) this.heightCm = finalHeight;
    _customName = data['name']?.toString() ?? _customName;
    this.photoUrl = data['photo_url']?.toString() ?? this.photoUrl;
    this.weightKg = (data['weight_kg'] as num?)?.toDouble() ?? this.weightKg;
    this.weeklyTargetKm =
        (data['weekly_target_km'] as num?)?.toDouble() ?? this.weeklyTargetKm;
    notifyListeners();
  }

  Future<void> updateWeeklyTarget(double targetKm) async {
    await updateProfile(weeklyTargetKm: targetKm);
    await fetchSummary();
  }

  Future<void> fetchSummary({
    String period = 'week',
    String? date,
    String tz = 'Asia/Jakarta',
  }) async {
    final query = <String, String>{
      'period': period,
      'tz': tz,
      if (date != null) 'date': date,
    };
    final data =
    await _api.get('/stats/summary', query: query) as Map<String, dynamic>;
    caloriesAvailable = data['calories_available'] == true;

    final target = data['target'] as Map<String, dynamic>?;
    final totals = data['totals'] as Map<String, dynamic>?;
    if (target != null) {
      targetDoneKm = (target['done_km'] as num?)?.toDouble() ?? 0;
      targetPercent = (target['percent'] as num?)?.toDouble() ?? 0;
    } else if (period == 'week' && totals != null) {
      targetDoneKm =
          ((totals['distance_m'] as num?)?.toDouble() ?? 0) / 1000;
      targetPercent = weeklyTargetKm > 0
          ? ((targetDoneKm / weeklyTargetKm) * 100).clamp(0.0, 100.0)
          : 0;
    }

    final rawDays = (data['days'] as List<dynamic>?) ?? const [];
    summaryDays = rawDays.map((e) {
      final m = e as Map<String, dynamic>;
      return DailySummaryBar(
        date: m['date']?.toString() ?? '',
        distanceKm: ((m['distance_m'] as num?)?.toDouble() ?? 0) / 1000,
        durationSec: (m['duration_s'] as num?)?.toInt() ?? 0,
        activities: (m['activities'] as num?)?.toInt() ?? 0,
        calories: (m['calories'] as num?)?.toInt(),
      );
    }).toList();
    notifyListeners();
  }

  Future<void> addActivity(Activity activity) async {
    activities.insert(0, activity);
    notifyListeners();
    await createManualActivity(
      title: activity.title,
      type: activity.type,
      startedAtLocal: activity.startedAt,
      distanceKm: activity.distanceKm,
      durationSec: activity.durationSec,
      visibility: activity.visibility,
    );
  }

  Future<void> removeActivity(String id) async {
    await deleteActivity(id);
  }

  Future<void> createManualActivity({
    required String title,
    required ActivityType type,
    required DateTime startedAtLocal,
    required double distanceKm,
    required int durationSec,
    String visibility = 'followers',
  }) async {
    await _api.post('/activities', body: {
      'title': title.trim(),
      'type': typeToApi(type),
      'started_at': startedAtLocal.toUtc().toIso8601String(),
      'distance_m': (distanceKm * 1000).round(),
      'duration_s': durationSec,
      'visibility': visibility,
    });
    await fetchProfile();
    await fetchSummary();
  }

  Future<void> updateActivity({
    required String id,
    String? title,
    ActivityType? type,
    String? visibility,
  }) async {
    await _api.put('/activities/$id', body: {
      if (title != null) 'title': title.trim(),
      if (type != null) 'type': typeToApi(type),
      if (visibility != null) 'visibility': visibility,
    });
    notifyListeners();
  }

  Future<void> deleteActivity(String id) async {
    await _api.delete('/activities/$id');
    activities.removeWhere((a) => a.id == id);
    await fetchProfile();
    await fetchSummary();
  }

  void reset() {
    userId = null;
    _customName = null;
    _customEmail = null;
    photoUrl = '';
    localPhotoBytes = null;
    weightKg = 60;
    heightCm = 165;
    weeklyTargetKm = 20;
    totalDistanceKm = 0;
    totalDurationSec = 0;
    totalActivities = 0;
    followersCount = 0;
    followingCount = 0;
    activities.clear();
    caloriesAvailable = false;
    targetDoneKm = 0;
    targetPercent = 0;
    summaryDays = [];
    isLoading = false;
    errorMessage = null;
    notifyListeners();
  }
}