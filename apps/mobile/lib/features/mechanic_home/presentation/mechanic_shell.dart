import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/core/location/mechanic_foreground_service.dart';
import 'package:vlink_mobile/features/mechanic_onboarding/data/mechanic_repository.dart';

/// M3 Pending / Rejected / Suspended status screen.
class MechanicPendingScreen extends ConsumerWidget {
  const MechanicPendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    final mechanic = ref.watch(sessionControllerProvider).mechanic;
    final status = mechanic?.status ?? MechanicStatus.pending;

    final body = switch (status) {
      MechanicStatus.rejected => l10n.mechanicRejectedBody,
      MechanicStatus.suspended => l10n.mechanicSuspendedBody,
      _ => l10n.mechanicPendingBody,
    };

    final pending = status == MechanicStatus.pending;
    return VScaffold(
      title: l10n.mechanicPendingTitle,
      children: [
        VOverline('Verification status', icon: Icons.verified_user_outlined),
        const SizedBox(height: 12),
        VCard(
          color: pending ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.errorContainer,
          child: Column(
            children: [
              Icon(pending ? Icons.hourglass_top_outlined : Icons.warning_amber_rounded, size: 52, color: pending ? colors.brandDeep : colors.error),
              const SizedBox(height: 12),
              Text(
                switch (status) {
                  MechanicStatus.pending => 'Pending admin review',
                  MechanicStatus.rejected => 'Application needs attention',
                  MechanicStatus.suspended => 'Account suspended',
                  _ => status.wireValue,
                },
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(body, textAlign: TextAlign.center),
            ],
          ),
        ),
        const SizedBox(height: 16),
        VButton(label: l10n.refreshStatus, icon: Icons.refresh, onPressed: () => ref.read(sessionControllerProvider.notifier).refresh()),
        const SizedBox(height: 10),
        VButton(label: l10n.signOut, icon: Icons.logout, kind: VButtonKind.outline, onPressed: () => ref.read(sessionControllerProvider.notifier).signOut()),
      ],
    );
  }
}

/// Approved Mechanic shell (M1 placeholder expanded in M3/M4/M5/M8).
class MechanicShell extends ConsumerStatefulWidget {
  const MechanicShell({super.key});

  @override
  ConsumerState<MechanicShell> createState() => _MechanicShellState();
}

class _MechanicShellState extends ConsumerState<MechanicShell> {
  StreamSubscription<void>? _offerSubscription;
  List<MechanicOffer> _offers = const [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_subscribeToOffers);
  }

  Future<void> _subscribeToOffers() async {
    final repo = ref.read(mechanicRepositoryProvider);
    final id = ref.read(sessionControllerProvider).profile?.id;
    if (repo == null || id == null) return;
    _offerSubscription = repo.watchOffers(id).listen((_) async {
      final result = await repo.fetchNearbyRequests();
      if (!mounted) return;
      result.when(
        ok: (offers) => setState(() => _offers = offers),
        err: (_) {},
      );
    });
    final result = await repo.fetchNearbyRequests();
    if (mounted) {
      result.when(
        ok: (offers) => setState(() => _offers = offers),
        err: (_) {},
      );
    }
  }

  @override
  void dispose() {
    _offerSubscription?.cancel();
    super.dispose();
  }

  Future<void> _setOnline(bool online) async {
    final repo = ref.read(mechanicRepositoryProvider);
    final client = ref.read(supabaseClientProvider);
    if (repo == null || client == null) return;
    setState(() => _busy = true);
    if (online) {
      final started = await ref
          .read(mechanicForegroundServiceProvider)
          .startOnlineTracking(client: client, onState: (_) {});
      if (!started) {
        if (mounted) setState(() => _busy = false);
        return;
      }
    } else {
      await ref.read(mechanicForegroundServiceProvider).stop();
    }
    final result = await repo.setOnline(online);
    if (!mounted) return;
    result.when(
      ok: (_) {
        setState(() => _busy = false);
        unawaited(ref.read(sessionControllerProvider.notifier).refresh());
      },
      err: (error) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizeAppError(error, VLinkLocalizations.of(context)),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final session = ref.watch(sessionControllerProvider);
    final isOffline = ref.watch(isOfflineProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mechanicHomeTitle),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isOffline) const OfflineBanner(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: context.vlinkColors.brand,
                          child: Icon(Icons.build_outlined,
                              color: context.vlinkColors.brandInk),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.mechanic?.shopName ??
                                    session.profile?.fullName ??
                                    l10n.mechanicHomeTitle,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                session.mechanic?.isOnline == true
                                    ? 'Ready for nearby jobs'
                                    : 'Turn on availability to receive jobs',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          session.mechanic?.isOnline == true
                              ? Icons.circle
                              : Icons.circle_outlined,
                          size: 14,
                          color: session.mechanic?.isOnline == true
                              ? context.vlinkColors.success
                              : context.vlinkColors.warning,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    session.mechanic?.shopName ??
                        session.profile?.fullName ??
                        l10n.mechanicHomeTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  VToggleTile(
                    icon: Icons.online_prediction_outlined,
                    title: session.mechanic?.isOnline == true
                        ? 'Online for nearby jobs'
                        : 'Go online to receive jobs',
                    subtitle: isOffline
                        ? 'Connection required to change availability.'
                        : 'Your location is shared only while you are online or on a job.',
                    value: session.mechanic?.isOnline ?? false,
                    onChanged: isOffline || _busy ? (_) {} : _setOnline,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'nearby',
                        label: Text('Nearby'),
                        icon: Icon(Icons.near_me_outlined),
                      ),
                      ButtonSegment(
                        value: 'available',
                        label: Text('Available'),
                        icon: Icon(Icons.check_circle_outline),
                      ),
                    ],
                    selected: const {'nearby'},
                    onSelectionChanged: (_) {},
                  ),
                  const SizedBox(height: 8),
                  VLinkStatusBanner(
                    label: session.mechanic?.isOnline == true
                        ? 'You are online'
                        : 'You are offline',
                    message: session.mechanic?.isOnline == true
                        ? 'Nearby service requests can reach you now.'
                        : l10n.mechanicHomeReady,
                    icon: session.mechanic?.isOnline == true
                        ? Icons.wifi_tethering
                        : Icons.pause_circle_outline,
                    color: session.mechanic?.isOnline == true
                        ? context.vlinkColors.success
                        : context.vlinkColors.brandDeep,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 116,
                    child: Row(
                      children: [
                        Expanded(
                          child: VActionTile(
                            label: 'Rate card',
                            subtitle: 'Set prices',
                            icon: Icons.price_change_outlined,
                            onTap: () => context.push('/mechanic/rates'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: VActionTile(
                            label: 'Earnings',
                            subtitle: 'View payouts',
                            icon: Icons.account_balance_wallet_outlined,
                            onTap: () => context.push('/mechanic/earnings'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  VLinkSectionHeader(
                    title: 'Incoming requests',
                    subtitle: 'Accept the request that best fits your route.',
                  ),
                  const SizedBox(height: 8),
                  if (_offers.isEmpty)
                    const VCard(
                      child: VEmptyState(
                        icon: Icons.search_off_outlined,
                        title: 'No nearby requests',
                        message: 'Stay online and we will notify you when a suitable job arrives.',
                      ),
                    ),
                  ..._offers.map(
                    (offer) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: VCard(
                        child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(offer.serviceName, style: Theme.of(context).textTheme.titleMedium)),
                              VStatusChip(VStatus.pending, label: offer.requiresQuote ? 'Quote' : 'Fixed price'),
                        ],
                        ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.near_me_outlined, size: 18),
                              const SizedBox(width: 6),
                              Text('${offer.distanceKm.toStringAsFixed(1)} km away'),
                              const SizedBox(width: 16),
                              Icon(offer.vehicleType == VehicleType.bike ? Icons.two_wheeler : Icons.directions_car_outlined, size: 18),
                              const SizedBox(width: 6),
                              Text(offer.vehicleType.wireValue),
                              const Spacer(),
                              if (offer.offeredPrice != null) Text(VLinkFormatters.inr(offer.offeredPrice!), style: Theme.of(context).textTheme.titleMedium),
                            ],
                          ),
                          const SizedBox(height: 12),
                          VButton(
                            label: 'Accept request',
                            icon: Icons.check_circle_outline,
                          onPressed: _busy
                              ? null
                              : () async {
                                  final repo = ref.read(
                                    mechanicRepositoryProvider,
                                  );
                                  if (repo == null) return;
                                  setState(() => _busy = true);
                                  final result = await repo.acceptJob(
                                    offer.jobId,
                                  );
                                  if (!mounted) return;
                                  result.when(
                                    ok: (_) {
                                      setState(() => _busy = false);
                                      unawaited(
                                        ref
                                            .read(
                                              sessionControllerProvider
                                                  .notifier,
                                            )
                                            .refresh(),
                                      );
                                    },
                                    err: (e) {
                                      setState(() => _busy = false);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                localizeAppError(e, l10n),
                                              ),
                                            ),
                                          );
                                    },
                                  );
                                },
                          ),
                        ],
                        ),
                      ),
                    ),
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
