import 'package:vlink_core/src/models/enums.dart';
import 'package:vlink_core/src/utils/geo.dart';

/// Full job row matching `public.jobs`.
class JobDetail {
  const JobDetail({
    required this.id,
    required this.customerId,
    this.mechanicId,
    this.vehicleId,
    required this.vehicleType,
    required this.serviceId,
    required this.requiresQuote,
    required this.status,
    this.pickup,
    this.pickupAddress,
    this.pickupNote,
    this.issuePhotoPath,
    this.agreedPrice,
    this.finalAmount,
    this.commissionPct,
    this.routeDistanceKm,
    this.paymentMethod,
    this.paymentStatus = PaymentStatus.pending,
    this.mechanicReportedCash,
    this.customerDeclaredAmount,
    this.customerDeclaredAt,
    this.cancelFeeAmount = 0,
    this.cancelledBy,
    this.cancelReason,
    this.rejectedMechanicIds = const [],
    this.createdAt,
    this.expiresAt,
    this.acceptedAt,
    this.customerConfirmedAt,
    this.enRouteAt,
    this.arrivedAt,
    this.inServiceAt,
    this.completedAt,
    this.paidAt,
    this.cancelledAt,
  });

  final String id;
  final String customerId;
  final String? mechanicId;
  final String? vehicleId;
  final VehicleType vehicleType;
  final int serviceId;
  final bool requiresQuote;
  final JobStatus status;
  final GeoPoint? pickup;
  final String? pickupAddress;
  final String? pickupNote;
  final String? issuePhotoPath;
  final double? agreedPrice;
  final double? finalAmount;
  final double? commissionPct;
  final double? routeDistanceKm;
  final PaymentMethod? paymentMethod;
  final PaymentStatus paymentStatus;
  final double? mechanicReportedCash;
  final double? customerDeclaredAmount;
  final DateTime? customerDeclaredAt;
  final double cancelFeeAmount;
  final String? cancelledBy;
  final String? cancelReason;
  final List<String> rejectedMechanicIds;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? acceptedAt;
  final DateTime? customerConfirmedAt;
  final DateTime? enRouteAt;
  final DateTime? arrivedAt;
  final DateTime? inServiceAt;
  final DateTime? completedAt;
  final DateTime? paidAt;
  final DateTime? cancelledAt;

  factory JobDetail.fromJson(Map<String, dynamic> json) {
    final rawRejected =
        json['rejected_mechanic_ids'] as List<dynamic>? ?? const [];
    return JobDetail(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      mechanicId: json['mechanic_id'] as String?,
      vehicleId: json['vehicle_id'] as String?,
      vehicleType: VehicleType.fromWire(json['vehicle_type'] as String?),
      serviceId: (json['service_id'] as num).toInt(),
      requiresQuote: (json['requires_quote'] as bool?) ?? false,
      status: JobStatus.fromWire(json['status'] as String?),
      pickup: parseGeographyPoint(json['pickup']),
      pickupAddress: json['pickup_address'] as String?,
      pickupNote: json['pickup_note'] as String?,
      issuePhotoPath: json['issue_photo_path'] as String?,
      agreedPrice: (json['agreed_price'] as num?)?.toDouble(),
      finalAmount: (json['final_amount'] as num?)?.toDouble(),
      commissionPct: (json['commission_pct'] as num?)?.toDouble(),
      routeDistanceKm: (json['route_distance_km'] as num?)?.toDouble(),
      paymentMethod: PaymentMethod.fromWire(json['payment_method'] as String?),
      paymentStatus: PaymentStatus.fromWire(json['payment_status'] as String?),
      mechanicReportedCash: (json['mechanic_reported_cash'] as num?)
          ?.toDouble(),
      customerDeclaredAmount: (json['customer_declared_amount'] as num?)
          ?.toDouble(),
      customerDeclaredAt: _dt(json['customer_declared_at']),
      cancelFeeAmount: (json['cancel_fee_amount'] as num?)?.toDouble() ?? 0,
      cancelledBy: json['cancelled_by'] as String?,
      cancelReason: json['cancel_reason'] as String?,
      rejectedMechanicIds: rawRejected
          .map((e) => e.toString())
          .toList(growable: false),
      createdAt: _dt(json['created_at']),
      expiresAt: _dt(json['expires_at']),
      acceptedAt: _dt(json['accepted_at']),
      customerConfirmedAt: _dt(json['customer_confirmed_at']),
      enRouteAt: _dt(json['en_route_at']),
      arrivedAt: _dt(json['arrived_at']),
      inServiceAt: _dt(json['in_service_at']),
      completedAt: _dt(json['completed_at']),
      paidAt: _dt(json['paid_at']),
      cancelledAt: _dt(json['cancelled_at']),
    );
  }
}

/// Line item matching `public.job_items`.
class JobItem {
  const JobItem({
    required this.id,
    required this.jobId,
    required this.kind,
    required this.description,
    required this.qty,
    required this.unitPrice,
    required this.amount,
    this.approved,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String jobId;
  final String kind;
  final String description;
  final double qty;
  final double unitPrice;
  final double amount;
  final bool? approved;
  final String? createdBy;
  final DateTime? createdAt;

  factory JobItem.fromJson(Map<String, dynamic> json) {
    return JobItem(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      kind: (json['kind'] as String?) ?? 'labour',
      description: json['description'] as String,
      qty: (json['qty'] as num).toDouble(),
      unitPrice: (json['unit_price'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
      approved: json['approved'] as bool?,
      createdBy: json['created_by'] as String?,
      createdAt: _dt(json['created_at']),
    );
  }
}

DateTime? _dt(Object? v) =>
    v is String && v.isNotEmpty ? DateTime.tryParse(v) : null;
