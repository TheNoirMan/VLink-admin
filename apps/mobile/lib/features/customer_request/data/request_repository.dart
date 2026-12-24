import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

final serverClockProvider = Provider<ServerClock>((ref) => ServerClock());

final requestRepositoryProvider = Provider<RequestRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return RequestRepository(client, ref.watch(serverClockProvider));
});

final catalogServicesProvider = FutureProvider<List<ServiceItem>>((ref) async {
  final repo = ref.watch(requestRepositoryProvider);
  if (repo == null) return const [];
  final res = await repo.fetchActiveServices();
  return res.when(ok: (v) => v, err: (e) => throw e);
});

final priceBandsProvider = FutureProvider<List<ServicePriceBand>>((ref) async {
  final repo = ref.watch(requestRepositoryProvider);
  if (repo == null) return const [];
  final res = await repo.fetchPriceBands();
  return res.when(ok: (v) => v, err: (e) => throw e);
});

final appSettingsProvider = FutureProvider<AppSettings>((ref) async {
  final repo = ref.watch(requestRepositoryProvider);
  if (repo == null) return const AppSettings();
  final res = await repo.fetchAppSettings();
  return res.when(ok: (v) => v, err: (_) => const AppSettings());
});

class RequestRepository {
  const RequestRepository(this._client, this._clock);

  final SupabaseClient _client;
  final ServerClock _clock;

  Future<Result<List<ServiceItem>>> fetchActiveServices() async {
    try {
      final rows = await _client
          .from('services')
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      return Ok(rows.map(ServiceItem.fromJson).toList(growable: false));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<List<ServicePriceBand>>> fetchPriceBands() async {
    try {
      final rows = await _client.from('service_price_bands').select();
      return Ok(rows.map(ServicePriceBand.fromJson).toList(growable: false));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<AppSettings>> fetchAppSettings() async {
    try {
      final rows = await _client.from('app_settings').select('key,value');
      return Ok(AppSettings.fromRows(rows));
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<String>> requestJob({
    required String vehicleId,
    required int serviceId,
    required double lat,
    required double lng,
    String? address,
    String? note,
    String? photoPath,
  }) {
    return callRpc<String>(
      _client,
      'request_job',
      params: {
        'p_vehicle_id': vehicleId,
        'p_service_id': serviceId,
        'p_lat': lat,
        'p_lng': lng,
        if (address != null && address.trim().isNotEmpty)
          'p_address': address.trim(),
        if (note != null && note.trim().isNotEmpty) 'p_note': note.trim(),
        if (photoPath != null && photoPath.isNotEmpty)
          'p_photo_path': photoPath,
      },
      parse: (data) => data as String,
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<JobDetail>> cancelJob(String jobId, {String? reason}) {
    return callRpc<JobDetail>(
      _client,
      'cancel_job',
      params: {
        'p_job_id': jobId,
        if (reason != null && reason.trim().isNotEmpty)
          'p_reason': reason.trim(),
      },
      parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
      onUnknownError: (err, st) => Sentry.captureException(err, stackTrace: st),
    );
  }

  Future<Result<JobDetail>> customerConfirmJob(String jobId) =>
      callRpc<JobDetail>(
        _client,
        'customer_confirm_job',
        params: {'p_job_id': jobId},
        parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<JobDetail>> startTravel(String jobId) => callRpc<JobDetail>(
    _client,
    'start_travel',
    params: {'p_job_id': jobId},
    parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<JobDetail>> markArrived(String jobId) => callRpc<JobDetail>(
    _client,
    'mark_arrived',
    params: {'p_job_id': jobId},
    parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<JobDetail>> startInspection(String jobId) => callRpc<JobDetail>(
    _client,
    'start_inspection',
    params: {'p_job_id': jobId},
    parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<JobDetail>> beginService(String jobId) => callRpc<JobDetail>(
    _client,
    'begin_service',
    params: {'p_job_id': jobId},
    parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<JobDetail>> submitQuote(
    String jobId,
    List<Map<String, dynamic>> items,
  ) => callRpc<JobDetail>(
    _client,
    'submit_quote',
    params: {'p_job_id': jobId, 'p_items': items},
    parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<JobDetail>> respondQuote(String jobId, bool approve) =>
      callRpc<JobDetail>(
        _client,
        'respond_quote',
        params: {'p_job_id': jobId, 'p_approve': approve},
        parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<JobDetail>> addExtraItems(
    String jobId,
    List<Map<String, dynamic>> items,
  ) => callRpc<JobDetail>(
    _client,
    'add_extra_items',
    params: {'p_job_id': jobId, 'p_items': items},
    parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<JobDetail>> respondExtraItems(String jobId, bool approve) =>
      callRpc<JobDetail>(
        _client,
        'respond_extra_items',
        params: {'p_job_id': jobId, 'p_approve': approve},
        parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<JobDetail>> completeJob(String jobId) => callRpc<JobDetail>(
    _client,
    'complete_job',
    params: {'p_job_id': jobId},
    parse: (data) => JobDetail.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<JobDetail?>> fetchJob(String jobId) async {
    try {
      final row = await _client
          .from('jobs')
          .select()
          .eq('id', jobId)
          .maybeSingle();
      if (row == null) return const Ok(null);
      final job = JobDetail.fromJson(row);
      final serverAnchor = job.acceptedAt ?? job.createdAt;
      if (serverAnchor != null &&
          job.status == JobStatus.requested &&
          job.createdAt != null &&
          DateTime.now()
                  .toUtc()
                  .difference(job.createdAt!.toUtc())
                  .inSeconds
                  .abs() <
              300) {
        // Refine clock offset only if job was just created; M4+ uses dedicated sync.
        _clock.updateFromServerUtc(serverAnchor);
      }
      return Ok(job);
    } catch (error) {
      return Err(AppError.fromException(error));
    }
  }

  /// Streams job updates via Realtime + 10s fallback polling (Spec §6.3).
  Stream<JobDetail> watchJob(String jobId) {
    final controller = StreamController<JobDetail>();
    RealtimeChannel? channel;
    Timer? fallbackPoll;

    Future<void> pullLatest() async {
      final res = await fetchJob(jobId);
      res.when(
        ok: (job) {
          if (job != null && !controller.isClosed) controller.add(job);
        },
        err: (_) {},
      );
    }

    unawaited(pullLatest());

    channel = _client
        .channel('job_row_$jobId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'jobs',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: jobId,
          ),
          callback: (payload) {
            if (!controller.isClosed && payload.newRecord.isNotEmpty) {
              controller.add(JobDetail.fromJson(payload.newRecord));
            }
          },
        )
        .subscribe();

    fallbackPoll = Timer.periodic(
      const Duration(seconds: 10),
      (_) => unawaited(pullLatest()),
    );

    controller.onCancel = () async {
      fallbackPoll?.cancel();
      await channel?.unsubscribe();
    };

    return controller.stream;
  }

  /// Receives the mechanic's short-lived location updates for this job.
  ///
  /// The channel is private; Supabase RLS decides whether the signed-in user
  /// may receive it. The subscription is torn down with the returned stream.
  Stream<LiveLocation> watchMechanicLocation(String jobId) {
    final controller = StreamController<LiveLocation>();
    final channel = _client
        .channel('job:$jobId', opts: const RealtimeChannelConfig(private: true))
        .onBroadcast(
          event: 'loc',
          callback: (payload) {
            final raw = payload['payload'];
            final data = raw is Map
                ? Map<String, dynamic>.from(raw)
                : Map<String, dynamic>.from(payload);
            final location = LiveLocation.tryParse(data);
            if (location != null && !controller.isClosed) {
              controller.add(location);
            }
          },
        )
        .subscribe();

    controller.onCancel = () async {
      await channel.unsubscribe();
    };
    return controller.stream;
  }
}
