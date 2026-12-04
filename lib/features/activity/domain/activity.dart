import 'package:flutter/material.dart';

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
    required this.type,
    required this.title,
    required this.dateLabel,
    required this.distance,
    required this.duration,
    required this.pace,
    this.mapVariant = 0,
  });

  final ActivityType type;
  final String title;
  final String dateLabel;
  final String distance;
  final String duration;
  final String pace;
  final int mapVariant;
}