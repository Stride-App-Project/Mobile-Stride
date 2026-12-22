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

  String get backendStr => switch (this) {
        ActivityType.lari => 'run',
        ActivityType.jalan => 'walk',
        ActivityType.sepeda => 'cycle',
      };

  static ActivityType fromBackendStr(String? str) => switch (str?.toLowerCase()) {
        'run' || 'lari' => ActivityType.lari,
        'walk' || 'jalan' => ActivityType.jalan,
        'cycle' || 'sepeda' => ActivityType.sepeda,
        _ => ActivityType.lari,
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
  Activity({
    String? id,
    required this.type,
    required this.title,
    DateTime? startedAt,
    String? dateLabel,
    this.distanceKm = 0.0,
    this.durationSec = 0,
    String? distance,
    String? duration,
    String? pace,
    this.location = 'Senayan, Jakarta',
    this.calories = 0,
    this.elevation = 0,
    this.bestPaceSec = 0,
    this.mapVariant = 0,
    this.route = const [],
    this.visibility = 'followers',
    this.isManual = false,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        startedAt = startedAt ?? DateTime.now(),
        _customDateLabel = dateLabel,
        _customDistance = distance,
        _customDuration = duration,
        _customPace = pace;

  final String id;
  final ActivityType type;
  final String title;
  final DateTime startedAt;
  final String? _customDateLabel;
  final double distanceKm;
  final int durationSec;
  final String? _customDistance;
  final String? _customDuration;
  final String? _customPace;
  final String location;
  final int calories;
  final int elevation; // meter
  final int bestPaceSec; // detik per km
  final int mapVariant;
  final List<LatLng> route; // titik rute dari GPS
  final String visibility;
  final bool isManual;

  int get secPerKm =>
      distanceKm > 0 ? (durationSec / distanceKm).round() : 0;

  bool get isBike => type == ActivityType.sepeda;

  // Teks siap tampil (dipakai kartu aktivitas)
  String get distance =>
      _customDistance ?? Formatters.distanceShort(distanceKm);
  String get duration =>
      _customDuration ?? Formatters.durationShort(durationSec);
  String get pace =>
      _customPace ??
      (isBike ? Formatters.speed(secPerKm) : Formatters.pace(secPerKm));
  String get dateLabel =>
      _customDateLabel ?? Formatters.relativeDate(startedAt);

  factory Activity.fromBackendJson(Map<String, dynamic> json) {
    final idVal = json['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();
    final typeVal = ActivityTypeX.fromBackendStr(json['type']?.toString());
    final titleVal = json['title']?.toString() ?? 'Aktivitas';

    DateTime startedVal = DateTime.now();
    if (json['started_at'] != null) {
      try {
        startedVal = DateTime.parse(json['started_at'].toString()).toLocal();
      } catch (_) {}
    }

    final distanceM = (json['distance_m'] as num?)?.toDouble() ?? 0.0;
    final distKm = distanceM / 1000.0;
    final durSec = (json['duration_s'] as num?)?.toInt() ?? 0;
    final cal = (json['calories'] as num?)?.toInt() ?? 0;
    final isMan = json['is_manual'] == true;
    final vis = json['visibility']?.toString() ?? 'followers';

    // Route points if available
    final routePoints = <LatLng>[];
    if (json['route'] is List) {
      for (final pt in (json['route'] as List)) {
        if (pt is Map && pt.containsKey('lat') && pt.containsKey('lng')) {
          final lat = (pt['lat'] as num).toDouble();
          final lng = (pt['lng'] as num).toDouble();
          routePoints.add(LatLng(lat, lng));
        }
      }
    }

    return Activity(
      id: idVal,
      type: typeVal,
      title: titleVal,
      startedAt: startedVal,
      distanceKm: distKm,
      durationSec: durSec,
      calories: cal,
      visibility: vis,
      isManual: isMan,
      route: routePoints,
      elevation: (distKm * 4.6).round(),
      bestPaceSec: (durSec > 0 && distKm > 0)
          ? ((durSec / distKm) * 0.92).round()
          : 0,
      mapVariant: (int.tryParse(idVal) ?? 0) % 3,
    );
  }

  Activity copyWith({
    String? title,
    ActivityType? type,
    String? visibility,
    List<LatLng>? route,
  }) =>
      Activity(
        id: id,
        type: type ?? this.type,
        title: title ?? this.title,
        startedAt: startedAt,
        dateLabel: _customDateLabel,
        distanceKm: distanceKm,
        durationSec: durationSec,
        distance: _customDistance,
        duration: _customDuration,
        pace: _customPace,
        location: location,
        calories: calories,
        elevation: elevation,
        bestPaceSec: bestPaceSec,
        mapVariant: mapVariant,
        route: route ?? this.route,
        visibility: visibility ?? this.visibility,
        isManual: isManual,
      );
}
