import '../domain/activity.dart';

/// Data tiruan. Nanti diganti dengan data dari database/API.
const dummyActivities = <Activity>[
  Activity(
    type: ActivityType.lari,
    title: 'Lari pagi di Senayan',
    dateLabel: 'Hari ini · 06.12',
    distance: '5,2 km',
    duration: '32m',
    pace: '6:09',
    mapVariant: 0,
  ),
  Activity(
    type: ActivityType.sepeda,
    title: 'Gowes keliling kota',
    dateLabel: 'Kemarin · 07.05',
    distance: '16,0 km',
    duration: '1j 05m',
    pace: '14,8',
    mapVariant: 1,
  ),
  Activity(
    type: ActivityType.jalan,
    title: 'Jalan sore di taman',
    dateLabel: 'Jumat, 23 Okt · 16.30',
    distance: '3,6 km',
    duration: '1j 05m',
    pace: '18:03',
    mapVariant: 2,
  ),
];