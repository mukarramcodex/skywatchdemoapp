import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Request permission and get current GPS position.
  /// Returns null if permission denied.
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
          'Location services are disabled. Please enable GPS in settings.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null; // User denied — allow manual entry
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null; // Direct to settings
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );
  }
}
