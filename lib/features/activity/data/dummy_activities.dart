import '../domain/activity.dart';

/// Data tiruan. Nanti diganti dengan data dari database/API.
final dummyActivities = <Activity>[
  Activity(
    id: '1',
    type: ActivityType.lari,
    title: 'Lari pagi di Senayan',
    startedAt: DateTime.now().subtract(const Duration(hours: 2)),
    distanceKm: 5.2,
    durationSec: 1920,
    mapVariant: 0,
  ),
  Activity(
    id: '2',
    type: ActivityType.sepeda,
    title: 'Gowes keliling kota',
    startedAt: DateTime.now().subtract(const Duration(days: 1)),
    distanceKm: 16.0,
    durationSec: 3900,
    mapVariant: 1,
  ),
  Activity(
    id: '3',
    type: ActivityType.jalan,
    title: 'Jalan sore di taman',
    startedAt: DateTime.now().subtract(const Duration(days: 2)),
    distanceKm: 3.6,
    durationSec: 3900,
    mapVariant: 2,
  ),
];