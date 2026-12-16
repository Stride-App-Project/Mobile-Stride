import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';
import '../domain/activity.dart';
import 'dummy_activities.dart';

class ActivityRepository extends ChangeNotifier {
  ActivityRepository._() {
    _items.addAll(dummyActivities);
  }
  static final ActivityRepository instance = ActivityRepository._();

  final List<Activity> _items = [];
  bool isLoading = false;
  String? errorMessage;

  /// Terbaru di atas
  List<Activity> get all {
    final list = [..._items];
    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list;
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> fetchActivities() async {
    if (ApiService.instance.authToken == null) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final dataList = await ApiService.instance.getActivities(page: 1, limit: 50);
      _items.clear();
      for (final item in dataList) {
        _items.add(Activity.fromBackendJson(item));
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<Activity?> fetchDetail(String id) async {
    if (ApiService.instance.authToken == null) return null;
    try {
      final json = await ApiService.instance.getActivityDetail(id);
      final detailed = Activity.fromBackendJson(json);
      final idx = _items.indexWhere((e) => e.id == id);
      if (idx != -1) {
        _items[idx] = detailed;
        notifyListeners();
      }
      return detailed;
    } catch (_) {
      return null;
    }
  }

  Future<void> add(Activity a) async {
    // If backend token exists, call API
    if (ApiService.instance.authToken != null) {
      try {
        final json = await ApiService.instance.createActivity(
          title: a.title,
          type: a.type,
          startedAt: a.startedAt,
          durationSec: a.durationSec,
          visibility: a.visibility,
          route: a.route,
          distanceKm: a.distanceKm,
          isManual: a.isManual,
        );
        final created = Activity.fromBackendJson(json);
        _items.add(created);
        notifyListeners();
        return;
      } catch (e) {
        debugPrint('Failed to save to backend: $e');
      }
    }

    _items.add(a);
    notifyListeners();
  }

  Future<void> update(Activity a) async {
    final i = _items.indexWhere((e) => e.id == a.id);
    if (i == -1) return;

    if (ApiService.instance.authToken != null) {
      try {
        final json = await ApiService.instance.updateActivity(
          a.id,
          title: a.title,
          type: a.type,
          visibility: a.visibility,
        );
        _items[i] = Activity.fromBackendJson(json);
        notifyListeners();
        return;
      } catch (e) {
        debugPrint('Failed to update activity on backend: $e');
      }
    }

    _items[i] = a;
    notifyListeners();
  }

  Future<void> remove(String id) async {
    if (ApiService.instance.authToken != null) {
      try {
        await ApiService.instance.deleteActivity(id);
      } catch (e) {
        debugPrint('Failed to delete activity on backend: $e');
      }
    }

    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
