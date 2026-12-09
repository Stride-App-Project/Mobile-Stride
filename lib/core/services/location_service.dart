import 'package:geolocator/geolocator.dart';

enum LocationStatus { granted, serviceDisabled, denied, deniedForever }

typedef GpsFix = Position;

class LocationService {
  LocationService._();

  static const isSimulated = false;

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

  /// Dapatkan titik koordinat posisi GPS asli perangkat saat ini
  static Future<GpsFix?> currentPosition() async {
    final status = await ensurePermission();
    if (status != LocationStatus.granted) return null;
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  /// Aliran koordinat posisi GPS asli real-time perangkat (update tiap bergerak >= 1 meter)
  static Stream<GpsFix> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 1,
      ),
    );
  }

  static Future<void> openSettings(LocationStatus status) async {
    if (status == LocationStatus.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  /// Hitung jarak dua titik koordinat (dalam meter)
  static double distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }
}