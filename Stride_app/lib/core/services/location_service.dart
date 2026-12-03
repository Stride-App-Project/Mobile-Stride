import 'package:geolocator/geolocator.dart';

enum LocationStatus { granted, serviceDisabled, denied, deniedForever }

class LocationService {
  LocationService._();

  /// Cek GPS aktif + izin lokasi. Meminta izin kalau belum pernah ditanya.
  static Future<LocationStatus> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationStatus.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) return LocationStatus.denied;
    if (permission == LocationPermission.deniedForever) {
      return LocationStatus.deniedForever;
    }
    return LocationStatus.granted;
  }

  /// Dapatkan titik koordinat posisi GPS saat ini secara akurat.
  static Future<Position?> getCurrentPosition() async {
    final status = await ensurePermission();
    if (status != LocationStatus.granted) return null;
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  /// Aliran koordinat posisi real-time. Update dikirim tiap bergerak >= 1 meter.
  static Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 1,
      ),
    );
  }

  static Future<void> openSettings(LocationStatus status) {
    return status == LocationStatus.serviceDisabled
        ? Geolocator.openLocationSettings()
        : Geolocator.openAppSettings();
  }
}