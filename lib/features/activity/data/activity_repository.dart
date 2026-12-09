import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../domain/activity.dart';

/// Tanggal contoh dihitung dari hari ini supaya statistik minggu ini terisi
DateTime _daysAgo(int days, int hour, int minute) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day - days, hour, minute);
}

// Rute contoh untuk 3 aktivitas bawaan
const _senayanLoop = <LatLng>[
  LatLng(-6.2150, 106.7995), LatLng(-6.2146, 106.8030),
  LatLng(-6.2165, 106.8062), LatLng(-6.2200, 106.8070),
  LatLng(-6.2222, 106.8045), LatLng(-6.2218, 106.8005),
  LatLng(-6.2190, 106.7985), LatLng(-6.2150, 106.7995),
];
const _mentengLoop = <LatLng>[
  LatLng(-6.1900, 106.8200), LatLng(-6.1890, 106.8290),
  LatLng(-6.1930, 106.8370), LatLng(-6.2000, 106.8400),
  LatLng(-6.2060, 106.8340), LatLng(-6.2040, 106.8250),
  LatLng(-6.1980, 106.8190), LatLng(-6.1900, 106.8200),
];
const _suropatiLoop = <LatLng>[
  LatLng(-6.1975, 106.8305), LatLng(-6.1972, 106.8330),
  LatLng(-6.1992, 106.8338), LatLng(-6.2000, 106.8315),
  LatLng(-6.1988, 106.8298), LatLng(-6.1975, 106.8305),
];

/// Penyimpanan SEMENTARA di memori (hilang saat aplikasi ditutup).
/// Nanti ganti dengan database lokal (drift/isar) tanpa mengubah layar.
class ActivityRepository extends ChangeNotifier {
  ActivityRepository._();
  static final ActivityRepository instance = ActivityRepository._();

  final List<Activity> _items = [
    Activity(
      id: 'a1',
      type: ActivityType.lari,
      title: 'Lari pagi di Senayan',
      startedAt: _daysAgo(0, 6, 12),
      distanceKm: 5.2,
      durationSec: 1920,
      location: 'Senayan, Jakarta',
      calories: 312,
      elevation: 24,
      bestPaceSec: 342,
      mapVariant: 0,
      route: _senayanLoop,
    ),
    Activity(
      id: 'a2',
      type: ActivityType.sepeda,
      title: 'Gowes keliling kota',
      startedAt: _daysAgo(1, 7, 5),
      distanceKm: 16.0,
      durationSec: 3900,
      location: 'Menteng, Jakarta',
      calories: 480,
      elevation: 62,
      bestPaceSec: 220,
      mapVariant: 1,
      route: _mentengLoop,
    ),
    Activity(
      id: 'a3',
      type: ActivityType.jalan,
      title: 'Jalan sore di taman',
      startedAt: _daysAgo(3, 16, 30),
      distanceKm: 3.6,
      durationSec: 3900,
      location: 'Taman Suropati, Jakarta',
      calories: 162,
      elevation: 8,
      bestPaceSec: 1010,
      mapVariant: 2,
      route: _suropatiLoop,
    ),
  ];

  /// Terbaru di atas
  List<Activity> get all {
    final list = [..._items];
    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list;
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  void add(Activity a) {
    _items.add(a);
    notifyListeners();
  }

  void update(Activity a) {
    final i = _items.indexWhere((e) => e.id == a.id);
    if (i == -1) return;
    _items[i] = a;
    notifyListeners();
  }

  void remove(String id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}