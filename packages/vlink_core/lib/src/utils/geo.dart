import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// Geographic coordinate pair in WGS84 degrees.
class GeoPoint {
  const GeoPoint(this.lat, this.lng);

  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      (other.lat - lat).abs() < 1e-7 &&
      (other.lng - lng).abs() < 1e-7;

  @override
  int get hashCode =>
      Object.hash(lat.toStringAsFixed(6), lng.toStringAsFixed(6));

  @override
  String toString() => 'GeoPoint($lat, $lng)';
}

/// Parses a PostGIS `geography(Point,4326)` value returned by PostgREST.
///
/// Supports GeoJSON maps/strings (`{"type":"Point","coordinates":[lng,lat]}`),
/// WKT (`POINT(lng lat)` / `SRID=4326;POINT(lng lat)`), and EWKB hex strings.
GeoPoint? parseGeographyPoint(Object? raw) {
  if (raw == null) return null;
  if (raw is Map<String, dynamic>) {
    final coords = raw['coordinates'];
    if (coords is List && coords.length >= 2) {
      final lng = (coords[0] as num?)?.toDouble();
      final lat = (coords[1] as num?)?.toDouble();
      if (lat != null && lng != null) return GeoPoint(lat, lng);
    }
    final lat = (raw['lat'] as num?)?.toDouble();
    final lng = (raw['lng'] as num?)?.toDouble();
    if (lat != null && lng != null) return GeoPoint(lat, lng);
  }
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>)
          return parseGeographyPoint(decoded);
      } catch (_) {
        return null;
      }
    }
    final wktMatch = RegExp(
      r'POINT\s*\(\s*([+-]?\d+(?:\.\d+)?)\s+([+-]?\d+(?:\.\d+)?)\s*\)',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (wktMatch != null) {
      final lng = double.tryParse(wktMatch.group(1)!);
      final lat = double.tryParse(wktMatch.group(2)!);
      if (lat != null && lng != null) return GeoPoint(lat, lng);
    }
    if (RegExp(r'^[0-9a-fA-F]+$').hasMatch(trimmed) && trimmed.length >= 42) {
      return _parseEwkbPointHex(trimmed);
    }
  }
  return null;
}

GeoPoint? _parseEwkbPointHex(String hex) {
  if (hex.length.isOdd) return null;
  final bytes = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  if (bytes.length < 21) return null;
  final data = ByteData.sublistView(bytes);
  final endian = bytes[0] == 1 ? Endian.little : Endian.big;
  final wkbType = data.getUint32(1, endian);
  final hasSrid = (wkbType & 0x20000000) != 0;
  final baseType = wkbType & 0xFF;
  if (baseType != 1) return null;
  final offset = hasSrid ? 9 : 5;
  if (bytes.length < offset + 16) return null;
  final lng = data.getFloat64(offset, endian);
  final lat = data.getFloat64(offset + 8, endian);
  if (lat.isNaN || lng.isNaN) return null;
  return GeoPoint(lat, lng);
}

/// Great-circle distance in metres using the Haversine formula.
double haversineMeters(GeoPoint a, GeoPoint b) {
  const earthRadiusM = 6371000.0;
  final dLat = _degToRad(b.lat - a.lat);
  final dLng = _degToRad(b.lng - a.lng);
  final lat1 = _degToRad(a.lat);
  final lat2 = _degToRad(b.lat);

  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final h = sinLat * sinLat + math.cos(lat1) * math.cos(lat2) * sinLng * sinLng;
  return 2 * earthRadiusM * math.asin(math.min(1.0, math.sqrt(h)));
}

/// Shortest distance in metres from [point] to a [polyline] of segments.
double distanceToPolylineMeters(GeoPoint point, List<GeoPoint> polyline) {
  if (polyline.isEmpty) return double.infinity;
  if (polyline.length == 1) return haversineMeters(point, polyline.first);

  var minDist = double.infinity;
  for (var i = 0; i < polyline.length - 1; i++) {
    final d = _pointToSegmentMeters(point, polyline[i], polyline[i + 1]);
    if (d < minDist) minDist = d;
  }
  return minDist;
}

double _pointToSegmentMeters(GeoPoint p, GeoPoint a, GeoPoint b) {
  final refLatRad = _degToRad(p.lat);
  const metersPerDegLat = 111320.0;
  final metersPerDegLng = 111320.0 * math.cos(refLatRad);

  final ax = (a.lng - p.lng) * metersPerDegLng;
  final ay = (a.lat - p.lat) * metersPerDegLat;
  final bx = (b.lng - p.lng) * metersPerDegLng;
  final by = (b.lat - p.lat) * metersPerDegLat;

  final dx = bx - ax;
  final dy = by - ay;
  final lenSq = dx * dx + dy * dy;
  if (lenSq < 1e-6) {
    return math.sqrt(ax * ax + ay * ay);
  }
  final t = (-(ax * dx + ay * dy) / lenSq).clamp(0.0, 1.0);
  final cx = ax + t * dx;
  final cy = ay + t * dy;
  return math.sqrt(cx * cx + cy * cy);
}

double _degToRad(double deg) => deg * math.pi / 180.0;
