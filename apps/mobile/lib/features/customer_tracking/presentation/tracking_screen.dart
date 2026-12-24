import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/maps/mapbox_rest_service.dart';
import 'package:vlink_mobile/core/router/app_router.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({required this.jobId, super.key});
  final String jobId;
  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  JobDetail? _job;
  StreamSubscription<JobDetail>? _sub;
  StreamSubscription<LiveLocation>? _locationSub;
  LiveLocation? _mechanicLocation;
  CircleAnnotationManager? _locationMarkerManager;
  CircleAnnotation? _locationMarker;
  PolylineAnnotationManager? _routeManager;
  PolylineAnnotation? _routeLine;
  MapboxMap? _map;
  bool _usedStockMapStyle = false;
  DirectionsRoute? _directions;
  DateTime? _lastDirectionsAt;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final repo = ref.read(requestRepositoryProvider);
    if (repo == null) return;
    final first = await repo.fetchJob(widget.jobId);
    if (!mounted) return;
    first.when(
      ok: (job) {
        if (job != null) setState(() => _job = job);
      },
      err: (_) {},
    );
    _sub = repo.watchJob(widget.jobId).listen((job) {
      if (mounted) setState(() => _job = job);
    });
    _locationSub = repo.watchMechanicLocation(widget.jobId).listen((location) {
      if (mounted) {
        setState(() => _mechanicLocation = location);
        final map = _map;
        if (map != null) _renderLiveLocation(map);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _locationSub?.cancel();
    super.dispose();
  }

  Future<void> _transition(String action) async {
    final repo = ref.read(requestRepositoryProvider);
    if (repo == null) return;
    setState(() => _busy = true);
    final result = switch (action) {
      'confirm' => await repo.customerConfirmJob(widget.jobId),
      'travel' => await repo.startTravel(widget.jobId),
      'approve' => await repo.respondQuote(widget.jobId, true),
      'reject' => await repo.respondQuote(widget.jobId, false),
      _ => await repo.markArrived(widget.jobId),
    };
    if (!mounted) return;
    result.when(
      ok: (job) => setState(() {
        _job = job;
        _busy = false;
      }),
      err: (e) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizeAppError(e, VLinkLocalizations.of(context))),
          ),
        );
      },
    );
  }

  void _openChat(BuildContext context) {
    Navigator.of(context).pushNamed('/job/${widget.jobId}/chat');
  }

  void _fallbackMapStyle(MapLoadingErrorEventData _) {
    final map = _map;
    if (map == null || _usedStockMapStyle) return;
    _usedStockMapStyle = true;
    unawaited(map.loadStyleURI('mapbox://styles/mapbox/navigation-day-v1'));
  }

  Future<void> _renderLiveLocation(MapboxMap map) async {
    final colors = context.vlinkColors;
    _locationMarkerManager ??= await map.annotations
        .createCircleAnnotationManager();
    _routeManager ??= await map.annotations.createPolylineAnnotationManager();
    final location = _mechanicLocation;
    final pickup = _job?.pickup;
    if (location == null) return;
    final point = Point(
      coordinates: Position(location.point.lng, location.point.lat),
    );
    final markerOptions = CircleAnnotationOptions(
      geometry: point,
      circleColor: colors.brandDeep.toARGB32(),
      circleRadius: 9,
      circleStrokeColor: Colors.white.toARGB32(),
      circleStrokeWidth: 3,
    );
    if (_locationMarker == null) {
      _locationMarker = await _locationMarkerManager!.create(markerOptions);
    } else {
      _locationMarker!.geometry = point;
      await _locationMarkerManager!.update(_locationMarker!);
    }
    if (pickup == null) return;
    final now = DateTime.now();
    if (_directions == null ||
        _lastDirectionsAt == null ||
        now.difference(_lastDirectionsAt!).inSeconds >= 8) {
      _lastDirectionsAt = now;
      _directions = await ref
          .read(mapboxRestServiceProvider)
          .fetchDirections(location.point, pickup);
    }
    if (!mounted) return;
    final routePoints = _directions?.polyline.isNotEmpty == true
        ? _directions!.polyline
        : [pickup, location.point];
    final route = LineString(
      coordinates: routePoints
          .map((point) => Position(point.lng, point.lat))
          .toList(growable: false),
    );
    final routeOptions = PolylineAnnotationOptions(
      geometry: route,
      lineColor: colors.brandDeep.toARGB32(),
      lineWidth: 4,
      lineOpacity: 0.8,
    );
    if (_routeLine == null) {
      _routeLine = await _routeManager!.create(routeOptions);
    } else {
      _routeLine!.geometry = route;
      await _routeManager!.update(_routeLine!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;
    return Scaffold(
      appBar: AppBar(title: const Text('Live service')),
      body: job == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      if (EnvConfig.hasMapboxToken && job.pickup != null)
                        MapWidget(
                          styleUri: EnvConfig.mapboxStyleUrl,
                          viewport: CameraViewportState(
                            center: Point(
                              coordinates: Position(
                                job.pickup!.lng,
                                job.pickup!.lat,
                              ),
                            ),
                            zoom: 14,
                          ),
                          onMapCreated: (map) {
                            _map = map;
                            unawaited(_renderLiveLocation(map));
                          },
                          onMapLoadErrorListener: _fallbackMapStyle,
                        )
                      else
                        Container(
                          color: context.vlinkColors.brandTint,
                          alignment: Alignment.center,
                          child: const Icon(Icons.map_outlined, size: 88),
                        ),
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: VLinkStatusBanner(
                          label: 'Live service map',
                          message: job.status == JobStatus.enRoute
                              ? (_mechanicLocation == null ||
                                        _mechanicLocation!.isStale
                                    ? 'Reconnecting to mechanic location…'
                                    : _directions == null
                                    ? 'Your mechanic is travelling to your location.'
                                    : 'Your mechanic is travelling to your location. '
                                          '${(_directions!.durationSeconds / 60).ceil()} min ETA'
                                          ' · ${(_directions!.distanceMeters / 1000).toStringAsFixed(1)} km')
                              : 'Tracking will update as the service progresses.',
                          icon: Icons.navigation_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  elevation: 10,
                  color: Theme.of(context).colorScheme.surface,
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            _JobStep(label: 'Request', active: true),
                            _JobStepLine(),
                            _JobStep(
                              label: 'On the way',
                              active:
                                  job.status == JobStatus.enRoute ||
                                  job.status == JobStatus.arrived,
                            ),
                            _JobStepLine(),
                            _JobStep(
                              label: 'Service',
                              active:
                                  job.status == JobStatus.inService ||
                                  job.status == JobStatus.completed,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Service status',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            VStatusChip(
                              job.status == JobStatus.enRoute
                                  ? VStatus.inProgress
                                  : job.status == JobStatus.completed
                                  ? VStatus.completed
                                  : VStatus.info,
                              label: job.status.wireValue,
                            ),
                            IconButton(
                              tooltip: 'Open chat',
                              onPressed: () => _openChat(context),
                              icon: const Icon(Icons.chat_bubble_outline),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (job.status == JobStatus.accepted)
                          VButton(
                            label: 'Confirm mechanic',
                            icon: Icons.check_circle_outline,
                            loading: _busy,
                            onPressed: () => _transition('confirm'),
                          ),
                        if (job.status == JobStatus.accepted &&
                            job.mechanicId != null)
                          VButton(
                            label: 'Start travel',
                            kind: VButtonKind.outline,
                            onPressed: _busy
                                ? null
                                : () => _transition('travel'),
                          ),
                        if (job.status == JobStatus.enRoute)
                          VButton(
                            label: "I've arrived",
                            icon: Icons.location_on_outlined,
                            kind: VButtonKind.outline,
                            onPressed: _busy
                                ? null
                                : () => _transition('arrive'),
                          ),
                        if (job.status == JobStatus.quoted) ...[
                          VButton(
                            label: 'Approve quote',
                            icon: Icons.check_circle_outline,
                            loading: _busy,
                            onPressed: () => _transition('approve'),
                          ),
                          VButton(
                            label: 'Reject quote',
                            kind: VButtonKind.danger,
                            onPressed: _busy
                                ? null
                                : () => _transition('reject'),
                          ),
                        ],
                        if (job.status == JobStatus.arrived)
                          VCard(
                            child: Row(
                              children: [
                                const Icon(Icons.location_on_outlined),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Your mechanic has arrived and can begin inspection.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (job.status == JobStatus.inService)
                          VCard(
                            child: Row(
                              children: [
                                const Icon(Icons.handyman_outlined),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Service is in progress. Chat with your mechanic if you need help.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (job.status == JobStatus.completed &&
                            job.paymentStatus == PaymentStatus.pending)
                          VButton(
                            label: 'Pay now',
                            icon: Icons.payment_outlined,
                            onPressed: () =>
                                context.push(AppRoutes.payment, extra: job),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _JobStep extends StatelessWidget {
  const _JobStep({required this.label, required this.active});
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(
          active ? Icons.check_circle : Icons.circle_outlined,
          size: 18,
          color: active
              ? context.vlinkColors.brandDeep
              : context.vlinkColors.brandDeep.withAlpha(100),
        ),
        const SizedBox(height: 3),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}

class _JobStepLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Expanded(
    child: Divider(color: context.vlinkColors.brandDeep.withAlpha(100)),
  );
}
