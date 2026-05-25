import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'city_normalizer.dart';

class LocationService {
  Future<String> getCurrentCityNormalized() async {
    final permission = await _ensurePermission();
    if (!permission) {
      // Fallback city if user denies permission
      return 'skopje';
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);
    if (places.isEmpty) return 'skopje';

    // locality is usually the city (e.g., Skopje)
    final locality = places.first.locality ?? places.first.subAdministrativeArea ?? places.first.administrativeArea ?? 'Skopje';
    return normalizeCity(locality);
  }

  Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      // If GPS is off, we can't locate; fallback.
      return false;
    }

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    if (perm == LocationPermission.deniedForever || perm == LocationPermission.denied) {
      return false;
    }

    return true;
  }
}
