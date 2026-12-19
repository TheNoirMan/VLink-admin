import 'package:vlink_core/src/models/enums.dart';

/// Mechanic profile matching `public.mechanics`.
class MechanicProfile {
  const MechanicProfile({
    required this.userId,
    this.shopName,
    this.experienceYears,
    this.bio,
    required this.status,
    this.isOnline = false,
    this.vehicleTypes = const [VehicleType.bike],
    this.serviceRadiusKm = 10,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.completedJobsCount = 0,
    this.cancelAfterAcceptCount = 0,
    this.payoutUpiId,
  });

  final String userId;
  final String? shopName;
  final int? experienceYears;
  final String? bio;
  final MechanicStatus status;
  final bool isOnline;
  final List<VehicleType> vehicleTypes;
  final double serviceRadiusKm;
  final double ratingAvg;
  final int ratingCount;
  final int completedJobsCount;
  final int cancelAfterAcceptCount;
  final String? payoutUpiId;

  factory MechanicProfile.fromJson(Map<String, dynamic> json) {
    final rawTypes = json['vehicle_types'] as List<dynamic>? ?? const ['bike'];
    return MechanicProfile(
      userId: json['user_id'] as String,
      shopName: json['shop_name'] as String?,
      experienceYears: (json['experience_years'] as num?)?.toInt(),
      bio: json['bio'] as String?,
      status: MechanicStatus.fromWire(json['status'] as String?),
      isOnline: (json['is_online'] as bool?) ?? false,
      vehicleTypes: rawTypes
          .map((e) => VehicleType.fromWire(e?.toString()))
          .toList(growable: false),
      serviceRadiusKm:
          (json['service_radius_km'] as num?)?.toDouble() ?? 10.0,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      completedJobsCount:
          (json['completed_jobs_count'] as num?)?.toInt() ?? 0,
      cancelAfterAcceptCount:
          (json['cancel_after_accept_count'] as num?)?.toInt() ?? 0,
      payoutUpiId: json['payout_upi_id'] as String?,
    );
  }
}
