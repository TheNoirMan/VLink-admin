import 'package:vlink_core/src/models/enums.dart';

/// Public offer returned by `nearby_requests()` RPC (pickup rounded to ~1 km).
class MechanicOffer {
  const MechanicOffer({
    required this.offerId,
    required this.jobId,
    required this.serviceId,
    required this.serviceName,
    required this.vehicleType,
    required this.distanceKm,
    required this.approxLat,
    required this.approxLng,
    this.offeredPrice,
    required this.requiresQuote,
    required this.expiresAt,
    required this.requestedAt,
  });

  final String offerId;
  final String jobId;
  final int serviceId;
  final String serviceName;
  final VehicleType vehicleType;
  final double distanceKm;
  final double approxLat;
  final double approxLng;
  final double? offeredPrice;
  final bool requiresQuote;
  final DateTime expiresAt;
  final DateTime requestedAt;

  factory MechanicOffer.fromJson(Map<String, dynamic> json) {
    return MechanicOffer(
      offerId: json['offer_id'] as String,
      jobId: json['job_id'] as String,
      serviceId: (json['service_id'] as num).toInt(),
      serviceName: json['service_name'] as String,
      vehicleType: VehicleType.fromWire(json['vehicle_type'] as String?),
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      approxLat: (json['approx_lat'] as num).toDouble(),
      approxLng: (json['approx_lng'] as num).toDouble(),
      offeredPrice: (json['offered_price'] as num?)?.toDouble(),
      requiresQuote: (json['requires_quote'] as bool?) ?? false,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      requestedAt: DateTime.parse(json['requested_at'] as String),
    );
  }
}

/// Rate card entry matching `public.mechanic_rate_card`.
class RateCardEntry {
  const RateCardEntry({
    required this.mechanicId,
    required this.serviceId,
    required this.vehicleType,
    this.price,
    required this.isActive,
  });

  final String mechanicId;
  final int serviceId;
  final VehicleType vehicleType;
  final double? price;
  final bool isActive;

  factory RateCardEntry.fromJson(Map<String, dynamic> json) {
    return RateCardEntry(
      mechanicId: json['mechanic_id'] as String,
      serviceId: (json['service_id'] as num).toInt(),
      vehicleType: VehicleType.fromWire(json['vehicle_type'] as String?),
      price: (json['price'] as num?)?.toDouble(),
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }
}

/// Counterpart summary shown to customer / mechanic after accept.
class CounterpartInfo {
  const CounterpartInfo({
    required this.userId,
    this.fullName,
    this.phone,
    this.avatarUrl,
    this.shopName,
    this.experienceYears,
    this.ratingAvg = 0,
    this.ratingCount = 0,
  });

  final String userId;
  final String? fullName;
  final String? phone;
  final String? avatarUrl;
  final String? shopName;
  final int? experienceYears;
  final double ratingAvg;
  final int ratingCount;
}
