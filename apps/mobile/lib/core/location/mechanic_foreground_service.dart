import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

@immutable
class MechanicPresenceState {
  const MechanicPresenceState({
    this.isOnline = false,
    this.gpsDisabled = false,
    this.lowAccuracy = false,
    this.currentPoint,
    this.accuracyMeters,
    this.activeBroadcastJobId,
  });

  final bool isOnline;
  final bool gpsDisabled;
  final bool lowAccuracy;
  final GeoPoint? currentPoint;
  final double? accuracyMeters;
  final String? activeBroadcastJobId;

  MechanicPresenceState copyWith({
    bool? isOnline,
    bool? gpsDisabled,
    bool? lowAccuracy,
    GeoPoint? currentPoint,
    double? accuracyMeters,
    String? activeBroadcastJobId,
    bool clearActiveBroadcast = false,
  }) {
    return MechanicPresenceState(
      isOnline: isOnline ?? this.isOnline,
      gpsDisabled: gpsDisabled ?? this.gpsDisabled,
      lowAccuracy: lowAccuracy ?? this.lowAccuracy,
      currentPoint: currentPoint ?? this.currentPoint,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      activeBroadcastJobId: clearActiveBroadcast
          ? null
          : (activeBroadcastJobId ?? this.activeBroadcastJobId),
    );
  }
}

/// Manages mechanic foreground location tracking, 15-20s RPC location heartbeats,
/// and 3-5s private Broadcast location pings during an active job (Spec §6.4).
class MechanicForegroundService {
  MechanicForegroundService();

  bool _initialized = false;
  StreamSubscription<Position>? _posSub;
  Timer? _rpcTimer;
  DateTime? _lastBroadcastAt;
  Position? _latestPosition;
  RealtimeChannel? _broadcastChannel;
  String? _broadcastJobId;

  void _ensureInit() {
    if (_initialized) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'vlink_mechanic_online',
        channelName: 'VLink Mechanic Online',
        channelDescription:
            'Keeps location active while you are online for roadside jobs.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(15000),
        autoRunOnBoot: false,
        allowWakeLock: true,
      ),
    );
    _initialized = true;
  }

  Future<bool> startOnlineTracking({
    required SupabaseClient client,
    required void Function(MechanicPresenceState) onState,
    String? activeJobId,
  }) async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        onState(const MechanicPresenceState(gpsDisabled: true));
        return false;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        onState(const MechanicPresenceState(gpsDisabled: true));
        return false;
      }

      _ensureInit();
      if (!(await FlutterForegroundTask.isRunningService)) {
        await FlutterForegroundTask.startService(
          serviceTypes: [ForegroundServiceTypes.location],
          notificationTitle: "VLink: you're online",
          notificationText: 'Ready to receive nearby breakdown requests.',
        );
      }
    } catch (_) {
      // Foreground service call safely ignored on unsupported test hosts.
    }

    await setActiveBroadcastJob(client, activeJobId);

    await _posSub?.cancel();
    _posSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((pos) {
          _latestPosition = pos;
          final point = GeoPoint(pos.latitude, pos.longitude);
          onState(
            MechanicPresenceState(
              isOnline: true,
              gpsDisabled: false,
              lowAccuracy: pos.accuracy > 50,
              currentPoint: point,
              accuracyMeters: pos.accuracy,
              activeBroadcastJobId: _broadcastJobId,
            ),
          );
          _maybeBroadcastLocation(pos);
        });

    // Immediate initial location push + 18s server heartbeat.
    try {
      final initial = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 6),
        ),
      );
      _latestPosition = initial;
      await _pushServerLocation(client, initial);
      onState(
        MechanicPresenceState(
          isOnline: true,
          gpsDisabled: false,
          lowAccuracy: initial.accuracy > 50,
          currentPoint: GeoPoint(initial.latitude, initial.longitude),
          accuracyMeters: initial.accuracy,
          activeBroadcastJobId: _broadcastJobId,
        ),
      );
    } catch (_) {}

    _rpcTimer?.cancel();
    _rpcTimer = Timer.periodic(const Duration(seconds: 18), (_) async {
      final pos = _latestPosition;
      if (pos != null) {
        await _pushServerLocation(client, pos);
      }
    });

    return true;
  }

  Future<void> setActiveBroadcastJob(
    SupabaseClient client,
    String? jobId,
  ) async {
    if (_broadcastJobId == jobId && _broadcastChannel != null) return;
    await _broadcastChannel?.unsubscribe();
    _broadcastChannel = null;
    _broadcastJobId = jobId;
    if (jobId == null) return;

    _broadcastChannel = client
        .channel('job:$jobId', opts: const RealtimeChannelConfig(private: true))
        .subscribe();
  }

  void _maybeBroadcastLocation(Position pos) {
    final channel = _broadcastChannel;
    if (channel == null || _broadcastJobId == null) return;
    final now = DateTime.now();
    if (_lastBroadcastAt != null &&
        now.difference(_lastBroadcastAt!).inSeconds < 3) {
      return;
    }
    _lastBroadcastAt = now;
    unawaited(
      channel.sendBroadcastMessage(
        event: 'loc',
        payload: {
          'lat': pos.latitude,
          'lng': pos.longitude,
          'heading': pos.heading,
          'speed': pos.speed,
          'ts': now.millisecondsSinceEpoch,
        },
      ),
    );
  }

  Future<void> _pushServerLocation(SupabaseClient client, Position pos) async {
    try {
      await client.rpc<dynamic>(
        'update_my_location',
        params: {'p_lat': pos.latitude, 'p_lng': pos.longitude},
      );
    } catch (_) {
      // Retries automatically on next 18s tick.
    }
  }

  Future<void> stop() async {
    _rpcTimer?.cancel();
    _rpcTimer = null;
    await _posSub?.cancel();
    _posSub = null;
    await _broadcastChannel?.unsubscribe();
    _broadcastChannel = null;
    _broadcastJobId = null;
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (_) {}
  }
}

final mechanicForegroundServiceProvider = Provider<MechanicForegroundService>((
  ref,
) {
  final svc = MechanicForegroundService();
  ref.onDispose(() => unawaited(svc.stop()));
  return svc;
});
