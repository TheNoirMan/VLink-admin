import 'dart:math' as math;

import 'package:vlink_core/src/models/enums.dart';

/// Customer vehicle matching `public.vehicles`.
class Vehicle {
  const Vehicle({
    required this.id,
    required this.ownerId,
    required this.type,
    this.make,
    this.model,
    this.regNumber,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final VehicleType type;
  final String? make;
  final String? model;
  final String? regNumber;
  final DateTime? createdAt;

  String get displayLabel {
    final parts = [
      if (make != null && make!.trim().isNotEmpty) make!.trim(),
      if (model != null && model!.trim().isNotEmpty) model!.trim(),
    ];
    final title = parts.isEmpty
        ? type.wireValue.toUpperCase()
        : parts.join(' ');
    if (regNumber != null && regNumber!.trim().isNotEmpty) {
      return '$title · ${regNumber!.trim().toUpperCase()}';
    }
    return title;
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      type: VehicleType.fromWire(json['type'] as String?),
      make: json['make'] as String?,
      model: json['model'] as String?,
      regNumber: json['reg_number'] as String?,
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

/// Service catalog item matching `public.services`.
class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.requiresQuote,
    this.commissionPct,
    required this.isActive,
    required this.sortOrder,
  });

  final int id;
  final String code;
  final String name;
  final String? description;
  final bool requiresQuote;
  final double? commissionPct;
  final bool isActive;
  final int sortOrder;

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: (json['id'] as num).toInt(),
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      requiresQuote: (json['requires_quote'] as bool?) ?? true,
      commissionPct: (json['commission_pct'] as num?)?.toDouble(),
      isActive: (json['is_active'] as bool?) ?? true,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 100,
    );
  }
}

/// Admin min/max band matching `public.service_price_bands`.
class ServicePriceBand {
  const ServicePriceBand({
    required this.serviceId,
    required this.vehicleType,
    required this.minPrice,
    required this.maxPrice,
  });

  final int serviceId;
  final VehicleType vehicleType;
  final double minPrice;
  final double maxPrice;

  factory ServicePriceBand.fromJson(Map<String, dynamic> json) {
    return ServicePriceBand(
      serviceId: (json['service_id'] as num).toInt(),
      vehicleType: VehicleType.fromWire(json['vehicle_type'] as String?),
      minPrice: (json['min_price'] as num).toDouble(),
      maxPrice: (json['max_price'] as num).toDouble(),
    );
  }
}

/// Client-side estimate mirror of `public.app_settings` (display estimates only).
class AppSettings {
  const AppSettings({
    this.acceptWindowSeconds = 60,
    this.freeCancelLimitPerDay = 3,
    this.broadcastRadiusKm = 10,
    this.offerExpirySeconds = 180,
    this.locationFreshSeconds = 120,
    this.locationSaveIntervalSeconds = 20,
    this.arrivalGeofenceM = 100,
    this.cancelFeeBase = 20,
    this.cancelFeePerKm = 5,
    this.cancelFeeCap = 80,
    this.cancelFeeCommissionPct = 10,
    this.defaultCommissionPct = 10,
    this.mechanicDuesBlockLimit = 500,
    this.cashDeclarationWindowHours = 24,
    this.waiveFeeOnQuoteReject = false,
  });

  final int acceptWindowSeconds;
  final int freeCancelLimitPerDay;
  final double broadcastRadiusKm;
  final int offerExpirySeconds;
  final int locationFreshSeconds;
  final int locationSaveIntervalSeconds;
  final double arrivalGeofenceM;
  final double cancelFeeBase;
  final double cancelFeePerKm;
  final double cancelFeeCap;
  final double cancelFeeCommissionPct;
  final double defaultCommissionPct;
  final double mechanicDuesBlockLimit;
  final int cashDeclarationWindowHours;
  final bool waiveFeeOnQuoteReject;

  /// Computes a display-only convenience fee estimate for [distanceKm].
  double estimateCancelFee({double distanceKm = 3.0}) {
    final raw = cancelFeeBase + cancelFeePerKm * math.max(0.0, distanceKm);
    return math.min(cancelFeeCap, raw).roundToDouble();
  }

  factory AppSettings.fromRows(List<Map<String, dynamic>> rows) {
    final map = <String, num>{};
    for (final row in rows) {
      final key = row['key'] as String?;
      final raw = row['value'];
      if (key == null) continue;
      final parsed = raw is num ? raw : num.tryParse(raw?.toString() ?? '');
      if (parsed != null) map[key] = parsed;
    }
    return AppSettings(
      acceptWindowSeconds: (map['accept_window_seconds'] ?? 60).toInt(),
      freeCancelLimitPerDay: (map['free_cancel_limit_per_day'] ?? 3).toInt(),
      broadcastRadiusKm: (map['broadcast_radius_km'] ?? 10).toDouble(),
      offerExpirySeconds: (map['offer_expiry_seconds'] ?? 180).toInt(),
      locationFreshSeconds: (map['location_fresh_seconds'] ?? 120).toInt(),
      locationSaveIntervalSeconds: (map['location_save_interval_seconds'] ?? 20)
          .toInt(),
      arrivalGeofenceM: (map['arrival_geofence_m'] ?? 100).toDouble(),
      cancelFeeBase: (map['cancel_fee_base'] ?? 20).toDouble(),
      cancelFeePerKm: (map['cancel_fee_per_km'] ?? 5).toDouble(),
      cancelFeeCap: (map['cancel_fee_cap'] ?? 80).toDouble(),
      cancelFeeCommissionPct: (map['cancel_fee_commission_pct'] ?? 10)
          .toDouble(),
      defaultCommissionPct: (map['default_commission_pct'] ?? 10).toDouble(),
      mechanicDuesBlockLimit: (map['mechanic_dues_block_limit'] ?? 500)
          .toDouble(),
      cashDeclarationWindowHours: (map['cash_declaration_window_hours'] ?? 24)
          .toInt(),
      waiveFeeOnQuoteReject: (map['waive_fee_on_quote_reject'] ?? 0) == 1,
    );
  }
}
