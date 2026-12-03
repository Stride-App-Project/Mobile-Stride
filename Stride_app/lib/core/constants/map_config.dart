import 'package:latlong2/latlong.dart';

class MapConfig {
  MapConfig._();

  /// OPSIONAL. Key gratis dari https://carto.com/basemaps/apikey
  /// (tampilan peta lebih bersih, mirip aplikasi peta pada umumnya).
  /// Kalau dikosongkan, aplikasi memakai peta standar OpenStreetMap
  /// yang tidak butuh key.
  static const cartoKey = '';

  static const _osmUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _voyagerUrl =
      'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';

  static bool get useCarto => cartoKey.isNotEmpty;

  /// Alamat tile yang dipakai peta
  static String get tileUrl =>
      useCarto ? '$_voyagerUrl?key=$cartoKey' : _osmUrl;

  /// Teks atribusi wajib (harus selalu terlihat di peta)
  static String get attribution => useCarto
      ? '© OpenStreetMap contributors, © CARTO'
      : '© OpenStreetMap contributors';

  /// WAJIB sama dengan applicationId di android/app/build.gradle.kts
  /// (contoh: com.example.stride_app).
  static const userAgentPackage = 'com.example.stride_app';

  /// Pusat peta sebelum GPS dapat sinyal (Jakarta)
  static const defaultCenter = LatLng(-6.2088, 106.8456);
}