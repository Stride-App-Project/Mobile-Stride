import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/utils/formatters.dart';

enum ActivityType { lari, jalan, sepeda }

extension ActivityTypeX on ActivityType {
  String get label => switch (this) {
    ActivityType.lari => 'Lari',
    ActivityType.jalan => 'Jalan',
    ActivityType.sepeda => 'Bersepeda',
  };

  String get shortLabel => switch (this) {
    ActivityType.lari => 'Lari',
    ActivityType.jalan => 'Jalan',
    ActivityType.sepeda => 'Sepeda',
  };

  String get description => switch (this) {
    ActivityType.lari => 'Temukan ritme di setiap langkah.',
    ActivityType.jalan => 'Nikmati perjalanan, selangkah demi selangkah.',
    ActivityType.sepeda => 'Jelajahi lebih jauh dengan kayuhanmu.',
  };

  IconData get icon => switch (this) {
    ActivityType.lari => Icons.directions_run,
    ActivityType.jalan => Icons.directions_walk,
    ActivityType.sepeda => Icons.directions_bike,
  };

  /// Lari & jalan pakai pace (menit/km), sepeda pakai kecepatan (km/jam)
  String get paceLabel =>
      this == ActivityType.sepeda ? 'Km/jam' : 'Menit/km';
}

class Activity {
  const Activity({
    required this.id,
    required this.type,
    required this.title,
    required this.startedAt,
    required this.distanceKm,
    required this.durationSec,
    this.location = 'Senayan, Jakarta',
    this.calories = 0,
    this.elevation = 0,
    this.bestPaceSec = 0,
    this.mapVariant = 0,
    this.route = const [],
    this.isManual = false,
  });

  final String id;
  final ActivityType type;
  final String title;
  final DateTime startedAt;
  final double distanceKm;
  final int durationSec;
  final String location;
  final int calories;
  final int elevation; // meter
  final int bestPaceSec; // detik per km
  final int mapVariant;
  final List<LatLng> route; // titik rute dari GPS
  final bool isManual; // dicatat manual, tanpa GPS

  int get secPerKm =>
      distanceKm > 0 ? (durationSec / distanceKm).round() : 0;

  bool get isBike => type == ActivityType.sepeda;

  // Teks siap tampil (dipakai kartu aktivitas)
  String get distance => Formatters.distanceShort(distanceKm);
  String get duration => Formatters.durationShort(durationSec);
  String get pace =>
      isBike ? Formatters.speed(secPerKm) : Formatters.pace(secPerKm);
  String get dateLabel => Formatters.relativeDate(startedAt);

  Activity copyWith({String? title, ActivityType? type}) => Activity(
    id: id,
    type: type ?? this.type,
    title: title ?? this.title,
    startedAt: startedAt,
    distanceKm: distanceKm,
    durationSec: durationSec,
    location: location,
    calories: calories,
    elevation: elevation,
    bestPaceSec: bestPaceSec,
    mapVariant: mapVariant,
    route: route,
    isManual: isManual,
  );
}