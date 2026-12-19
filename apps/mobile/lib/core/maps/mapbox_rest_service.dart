import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:vlink_core/vlink_core.dart';

class GeocodeSuggestion {
  const GeocodeSuggestion({
    required this.placeName,
    required this.point,
  });

  final String placeName;
  final GeoPoint point;
}

class DirectionsStep {
  const DirectionsStep({
    required this.instruction,
    required this.distanceMeters,
    required this.location,
  });

  final String instruction;
  final double distanceMeters;
  final GeoPoint location;
}

class DirectionsRoute {
  const DirectionsRoute({
    required this.polyline,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.steps,
  });

  final List<GeoPoint> polyline;
  final double durationSeconds;
  final double distanceMeters;
  final List<DirectionsStep> steps;
}

final mapboxRestServiceProvider = Provider<MapboxRestService>(
  (ref) => MapboxRestService(),
);

/// Mapbox Geocoding v6 + Directions v5 client with in-memory caching (Spec §6.5).
class MapboxRestService {
  MapboxRestService({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;
  final Map<String, List<GeocodeSuggestion>> _forwardCache = {};
  final Map<String, String> _reverseCache = {};

  /// Reverse-geocodes [point] using Mapbox Geocoding v6.
  Future<String> reverseGeocode(GeoPoint point) async {
    final fallback =
        '${point.lat.toStringAsFixed(5)}, ${point.lng.toStringAsFixed(5)}';
    if (!EnvConfig.hasMapboxToken) return fallback;

    final cacheKey =
        '${point.lat.toStringAsFixed(4)},${point.lng.toStringAsFixed(4)}';
    final cached = _reverseCache[cacheKey];
    if (cached != null) return cached;

    try {
      final uri = Uri.https(
        'api.mapbox.com',
        '/search/geocode/v6/reverse',
        {
          'longitude': point.lng.toString(),
          'latitude': point.lat.toString(),
          'limit': '1',
          'access_token': EnvConfig.mapboxPublicToken,
        },
      );
      final res = await _http.get(uri).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return fallback;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final features = body['features'] as List<dynamic>? ?? const [];
      if (features.isEmpty) return fallback;
      final props =
          (features.first as Map<String, dynamic>)['properties']
              as Map<String, dynamic>?;
      final address =
          (props?['full_address'] as String?) ??
          (props?['name_preferred'] as String?) ??
          (props?['name'] as String?);
      if (address == null || address.trim().isEmpty) return fallback;
      _reverseCache[cacheKey] = address;
      return address;
    } catch (_) {
      return fallback;
    }
  }

  /// Searches addresses (minimum 3 characters, cached to minimize Mapbox calls).
  Future<List<GeocodeSuggestion>> searchAddress(
    String query, {
    GeoPoint? proximity,
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.length < 3 || !EnvConfig.hasMapboxToken) {
      return const [];
    }
    final cached = _forwardCache[normalized];
    if (cached != null) return cached;

    try {
      final params = <String, String>{
        'q': query.trim(),
        'country': 'in',
        'limit': '5',
        'access_token': EnvConfig.mapboxPublicToken,
        if (proximity != null)
          'proximity': '${proximity.lng},${proximity.lat}',
      };
      final uri = Uri.https(
        'api.mapbox.com',
        '/search/geocode/v6/forward',
        params,
      );
      final res = await _http.get(uri).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return const [];
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final features = body['features'] as List<dynamic>? ?? const [];
      final results = <GeocodeSuggestion>[];
      for (final raw in features.whereType<Map<String, dynamic>>()) {
        final props = raw['properties'] as Map<String, dynamic>?;
        final geom = raw['geometry'] as Map<String, dynamic>?;
        final point = parseGeographyPoint(geom);
        final label =
            (props?['full_address'] as String?) ??
            (props?['name_preferred'] as String?) ??
            (props?['name'] as String?);
        if (point != null && label != null && label.isNotEmpty) {
          results.add(GeocodeSuggestion(placeName: label, point: point));
        }
      }
      if (results.isNotEmpty) {
        _forwardCache[normalized] = results;
      }
      return results;
    } catch (_) {
      return const [];
    }
  }

  /// Fetches driving-traffic directions between [from] and [to] (Spec §6.5).
  Future<DirectionsRoute?> fetchDirections(GeoPoint from, GeoPoint to) async {
    if (!EnvConfig.hasMapboxToken) return null;
    try {
      final uri = Uri.https(
        'api.mapbox.com',
        '/directions/v5/mapbox/driving-traffic/'
            '${from.lng},${from.lat};${to.lng},${to.lat}',
        {
          'geometries': 'geojson',
          'overview': 'full',
          'steps': 'true',
          'banner_instructions': 'true',
          'access_token': EnvConfig.mapboxPublicToken,
        },
      );
      final res = await _http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final routes = body['routes'] as List<dynamic>? ?? const [];
      if (routes.isEmpty) return null;
      final route = routes.first as Map<String, dynamic>;
      final geom = route['geometry'] as Map<String, dynamic>?;
      final coords = geom?['coordinates'] as List<dynamic>? ?? const [];
      final polyline = <GeoPoint>[];
      for (final c in coords) {
        if (c is List && c.length >= 2) {
          final lng = (c[0] as num).toDouble();
          final lat = (c[1] as num).toDouble();
          polyline.add(GeoPoint(lat, lng));
        }
      }
      final legs = route['legs'] as List<dynamic>? ?? const [];
      final steps = <DirectionsStep>[];
      for (final leg in legs.whereType<Map<String, dynamic>>()) {
        final rawSteps = leg['steps'] as List<dynamic>? ?? const [];
        for (final s in rawSteps.whereType<Map<String, dynamic>>()) {
          final maneuver = s['maneuver'] as Map<String, dynamic>?;
          final instr = (maneuver?['instruction'] as String?) ?? '';
          final loc = maneuver?['location'] as List<dynamic>?;
          if (instr.isNotEmpty && loc != null && loc.length >= 2) {
            steps.add(
              DirectionsStep(
                instruction: instr,
                distanceMeters: (s['distance'] as num?)?.toDouble() ?? 0,
                location: GeoPoint(
                  (loc[1] as num).toDouble(),
                  (loc[0] as num).toDouble(),
                ),
              ),
            );
          }
        }
      }
      return DirectionsRoute(
        polyline: polyline,
        durationSeconds: (route['duration'] as num?)?.toDouble() ?? 0,
        distanceMeters: (route['distance'] as num?)?.toDouble() ?? 0,
        steps: steps,
      );
    } catch (_) {
      return null;
    }
  }
}
