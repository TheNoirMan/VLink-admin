import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return VehicleRepository(client);
});

final myVehiclesProvider = FutureProvider<List<Vehicle>>((ref) async {
  final repo = ref.watch(vehicleRepositoryProvider);
  final userId = ref.watch(supabaseClientProvider)?.auth.currentUser?.id;
  if (repo == null || userId == null) return const [];
  final res = await repo.listVehicles(userId);
  return res.when(ok: (v) => v, err: (e) => throw e);
});

class VehicleRepository {
  const VehicleRepository(this._client);

  final SupabaseClient _client;

  Future<Result<List<Vehicle>>> listVehicles(String ownerId) async {
    try {
      final rows = await _client
          .from('vehicles')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);
      return Ok(rows.map(Vehicle.fromJson).toList(growable: false));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<Vehicle>> createVehicle({
    required String ownerId,
    required VehicleType type,
    required String make,
    required String model,
    required String regNumber,
  }) async {
    try {
      final row = await _client
          .from('vehicles')
          .insert({
            'owner_id': ownerId,
            'type': type.wireValue,
            'make': make.trim(),
            'model': model.trim(),
            'reg_number': regNumber.trim().toUpperCase(),
          })
          .select()
          .single();
      return Ok(Vehicle.fromJson(row));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<Vehicle>> updateVehicle({
    required String id,
    required VehicleType type,
    required String make,
    required String model,
    required String regNumber,
  }) async {
    try {
      final row = await _client
          .from('vehicles')
          .update({
            'type': type.wireValue,
            'make': make.trim(),
            'model': model.trim(),
            'reg_number': regNumber.trim().toUpperCase(),
          })
          .eq('id', id)
          .select()
          .single();
      return Ok(Vehicle.fromJson(row));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<void>> deleteVehicle(String id) async {
    try {
      await _client.from('vehicles').delete().eq('id', id);
      return const Ok(null);
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }
}
