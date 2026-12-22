import '../utils/geo.dart';

/// A mechanic location received from the private job Broadcast channel.
///
/// The timestamp is supplied by the mechanic device and is used only to show
/// freshness. Job status, arrival and payment remain server-authoritative.
class LiveLocation {
  const LiveLocation({
    required this.point,
    required this.timestamp,
    this.heading,
    this.speed,
  });

  final GeoPoint point;
  final DateTime timestamp;
  final double? heading;
  final double? speed;

  bool get isStale =>
      DateTime.now().toUtc().difference(timestamp.toUtc()).inSeconds > 20;

  static LiveLocation? tryParse(Map<String, dynamic> payload) {
    final lat = _number(payload['lat']);
    final lng = _number(payload['lng']);
    if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) {
      return null;
    }
    final rawTimestamp = payload['ts'];
    final timestamp = rawTimestamp is num
        ? DateTime.fromMillisecondsSinceEpoch(
            rawTimestamp.toInt(),
            isUtc: true,
          )
        : DateTime.tryParse(rawTimestamp?.toString() ?? '')?.toUtc();
    if (timestamp == null) return null;
    return LiveLocation(
      point: GeoPoint(lat, lng),
      timestamp: timestamp,
      heading: _number(payload['heading']),
      speed: _number(payload['speed']),
    );
  }

  static double? _number(Object? value) =>
      value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');
}
