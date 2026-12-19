import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

/// Repository for profile, mechanic onboarding status, and active job recovery.
class ProfileRepository {
  const ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<Result<Profile?>> fetchMyProfile(String userId) async {
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return Ok(data == null ? null : Profile.fromJson(data));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<Profile>> updateMyProfile({
    required String userId,
    required String fullName,
    required String phone,
  }) async {
    try {
      final data = await _client
          .from('profiles')
          .update({
            'full_name': fullName.trim(),
            'phone': VLinkValidators.normalizeIndianPhone(phone),
          })
          .eq('id', userId)
          .select()
          .single();
      return Ok(Profile.fromJson(data));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<MechanicProfile?>> fetchMechanicProfile(String userId) async {
    try {
      final data = await _client
          .from('mechanics')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      return Ok(data == null ? null : MechanicProfile.fromJson(data));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  /// Fetches the customer's active job per Spec §5.2.
  Future<Result<ActiveJobRef?>> fetchCustomerActiveJob(String userId) async {
    try {
      final data = await _client
          .from('jobs')
          .select(
            'id,status,payment_status,requires_quote,agreed_price,final_amount',
          )
          .eq('customer_id', userId)
          .inFilter('status', const [
            'requested',
            'accepted',
            'en_route',
            'arrived',
            'inspecting',
            'quoted',
            'in_service',
            'completed',
          ])
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return Ok(data == null ? null : ActiveJobRef.fromJson(data));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  /// Fetches the mechanic's active job per Spec §5.2.
  Future<Result<ActiveJobRef?>> fetchMechanicActiveJob(String userId) async {
    try {
      final data = await _client
          .from('jobs')
          .select(
            'id,status,payment_status,requires_quote,agreed_price,final_amount',
          )
          .eq('mechanic_id', userId)
          .inFilter('status', const [
            'accepted',
            'en_route',
            'arrived',
            'inspecting',
            'quoted',
            'in_service',
            'completed',
          ])
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (data == null) return const Ok(null);
      final job = ActiveJobRef.fromJson(data);
      if (job.status == JobStatus.completed &&
          job.paymentStatus != PaymentStatus.pending) {
        return const Ok(null);
      }
      return Ok(job);
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<List<OpenFeeDue>>> fetchOpenFeesDue(String userId) async {
    try {
      final rows = await _client
          .from('customer_fees_due')
          .select('id,job_id,amount,status')
          .eq('customer_id', userId)
          .eq('status', 'open')
          .order('created_at', ascending: false);
      return Ok(rows.map(OpenFeeDue.fromJson).toList(growable: false));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }
}
