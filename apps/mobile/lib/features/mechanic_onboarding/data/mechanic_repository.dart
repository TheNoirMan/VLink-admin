import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

final mechanicRepositoryProvider = Provider<MechanicRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return MechanicRepository(client);
});

class MechanicRepository {
  const MechanicRepository(this._client);

  final SupabaseClient _client;

  Future<Result<void>> becomeMechanic({
    required String shopName,
    required int experienceYears,
    required List<VehicleType> vehicleTypes,
    required String phone,
  }) {
    return callRpc<void>(
      _client,
      'submit_mechanic_application',
      params: {
        'p_shop_name': shopName.trim(),
        'p_experience_years': experienceYears,
        'p_vehicle_types': vehicleTypes.map((e) => e.wireValue).toList(),
        'p_phone': VLinkValidators.normalizeIndianPhone(phone),
      },
      parse: (_) {},
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<void>> saveDocumentRow({
    required String mechanicId,
    required String docType,
    required String storagePath,
  }) async {
    try {
      await _client.from('mechanic_documents').insert({
        'mechanic_id': mechanicId,
        'doc_type': docType,
        'storage_path': storagePath,
      });
      return const Ok(null);
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<void>> savePhotoRow({
    required String mechanicId,
    required String kind,
    required String storagePath,
  }) async {
    try {
      await _client.from('mechanic_photos').insert({
        'mechanic_id': mechanicId,
        'kind': kind,
        'storage_path': storagePath,
      });
      return const Ok(null);
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<void>> setOnline(bool online) {
    return callRpc<void>(
      _client,
      'set_online',
      params: {'p_online': online},
      parse: (_) {},
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<void>> confirmCash({required String jobId, double? amount}) {
    return callRpc<void>(
      _client,
      'mechanic_confirm_cash',
      params: {'p_job_id': jobId, 'p_amount_received': amount},
      parse: (_) {},
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<void>> updateMyLocation(double lat, double lng) {
    return callRpc<void>(
      _client,
      'update_my_location',
      params: {'p_lat': lat, 'p_lng': lng},
      parse: (_) {},
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<List<MechanicOffer>>> fetchNearbyRequests() {
    return callRpc<List<MechanicOffer>>(
      _client,
      'nearby_requests',
      parse: (data) {
        final list = data as List<dynamic>? ?? const [];
        return list
            .whereType<Map<String, dynamic>>()
            .map(MechanicOffer.fromJson)
            .toList(growable: false);
      },
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<JobDetail>> acceptJob(String jobId) {
    return callRpc<JobDetail>(
      _client,
      'accept_job',
      params: {'p_job_id': jobId},
      parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<void>> declineOffer(String jobId) {
    return callRpc<void>(
      _client,
      'decline_offer',
      params: {'p_job_id': jobId},
      parse: (_) {},
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<List<RateCardEntry>>> fetchRateCard(String mechanicId) async {
    try {
      final rows = await _client
          .from('mechanic_rate_card')
          .select()
          .eq('mechanic_id', mechanicId);
      return Ok(rows.map(RateCardEntry.fromJson).toList(growable: false));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<void>> upsertRateCardEntry({
    required String mechanicId,
    required int serviceId,
    required VehicleType vehicleType,
    double? price,
    required bool isActive,
  }) async {
    try {
      await _client.from('mechanic_rate_card').upsert({
        'mechanic_id': mechanicId,
        'service_id': serviceId,
        'vehicle_type': vehicleType.wireValue,
        'price': price,
        'is_active': isActive,
      }, onConflict: 'mechanic_id,service_id,vehicle_type');
      return const Ok(null);
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<double>> fetchBalance(String mechanicId) async {
    try {
      final row = await _client
          .from('mechanic_balances')
          .select('balance')
          .eq('mechanic_id', mechanicId)
          .maybeSingle();
      return Ok(((row?['balance'] as num?) ?? 0).toDouble());
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<List<LedgerEntry>>> fetchLedger(String mechanicId) async {
    try {
      final rows = await _client
          .from('earnings_ledger')
          .select()
          .eq('mechanic_id', mechanicId)
          .order('created_at', ascending: false)
          .limit(50);
      return Ok(rows.map(LedgerEntry.fromJson).toList(growable: false));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<List<PayoutRecord>>> fetchPayouts(String mechanicId) async {
    try {
      final rows = await _client
          .from('payouts')
          .select()
          .eq('mechanic_id', mechanicId)
          .order('created_at', ascending: false)
          .limit(30);
      return Ok(rows.map(PayoutRecord.fromJson).toList(growable: false));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<void>> updateMechanicProfile({
    required String mechanicId,
    String? shopName,
    int? experienceYears,
    String? bio,
    List<VehicleType>? vehicleTypes,
    double? serviceRadiusKm,
    String? payoutUpiId,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (shopName != null) updates['shop_name'] = shopName.trim();
      if (experienceYears != null) {
        updates['experience_years'] = experienceYears;
      }
      if (bio != null) updates['bio'] = bio.trim();
      if (vehicleTypes != null) {
        updates['vehicle_types'] = vehicleTypes
            .map((e) => e.wireValue)
            .toList();
      }
      if (serviceRadiusKm != null) {
        updates['service_radius_km'] = serviceRadiusKm;
      }
      if (payoutUpiId != null) updates['payout_upi_id'] = payoutUpiId.trim();

      await _client.from('mechanics').update(updates).eq('user_id', mechanicId);
      return const Ok(null);
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  /// Watches incoming offers on `job_offers` for [mechanicId].
  Stream<void> watchOffers(String mechanicId) {
    final controller = StreamController<void>();
    final channel = _client
        .channel('mech_offers_$mechanicId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'job_offers',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'mechanic_id',
            value: mechanicId,
          ),
          callback: (_) {
            if (!controller.isClosed) controller.add(null);
          },
        )
        .subscribe();

    final timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!controller.isClosed) controller.add(null);
    });

    controller.onCancel = () async {
      timer.cancel();
      await channel.unsubscribe();
    };
    return controller.stream;
  }
}
