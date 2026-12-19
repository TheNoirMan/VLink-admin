import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vlink_core/vlink_core.dart';

class LocationResult {
  const LocationResult({required this.point, required this.hasPermission});

  final GeoPoint point;
  final bool hasPermission;
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationService(),
);

class LocationService {
  const LocationService();

  static const GeoPoint defaultFallbackChennai = GeoPoint(13.0827, 80.2707);

  /// Requests location permission if needed and resolves the current coordinate,
  /// falling back gracefully if permission or GPS is unavailable (Spec §6.4).
  Future<LocationResult> getCurrentOrFallback() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          point: defaultFallbackChennai,
          hasPermission: false,
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          point: defaultFallbackChennai,
          hasPermission: false,
        );
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 6),
        ),
      );
      return LocationResult(
        point: GeoPoint(pos.latitude, pos.longitude),
        hasPermission: true,
      );
    } catch (_) {
      return const LocationResult(
        point: defaultFallbackChennai,
        hasPermission: false,
      );
    }
  }
}
