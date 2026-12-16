class AppUser {
  const AppUser({
    this.id,
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.weightKg,
    this.weeklyTargetKm,
  });

  final int? id;
  final String name;
  final String email;
  final String photoUrl;
  final double? weightKg;
  final double? weeklyTargetKm;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int?,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      photoUrl: (json['photo_url'] as String?) ?? '',
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      weeklyTargetKm: (json['weekly_target_km'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        'photo_url': photoUrl,
        if (weightKg != null) 'weight_kg': weightKg,
        if (weeklyTargetKm != null) 'weekly_target_km': weeklyTargetKm,
      };

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? photoUrl,
    double? weightKg,
    double? weeklyTargetKm,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      weightKg: weightKg ?? this.weightKg,
      weeklyTargetKm: weeklyTargetKm ?? this.weeklyTargetKm,
    );
  }
}
