import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/router/app_router.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';

/// C7 Searching screen with server-synced expiry timer and free cancellation.
class SearchingScreen extends ConsumerStatefulWidget {
  const SearchingScreen({super.key, required this.jobId});

  final String jobId;

  @override
  ConsumerState<SearchingScreen> createState() => _SearchingScreenState();
}

class _SearchingScreenState extends ConsumerState<SearchingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarCtrl;
  StreamSubscription<JobDetail>? _jobSub;
  Timer? _tickTimer;
  JobDetail? _job;
  bool _cancelling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    final repo = ref.read(requestRepositoryProvider);
    if (repo != null) {
      _jobSub = repo.watchJob(widget.jobId).listen((job) {
        if (!mounted) return;
        setState(() => _job = job);
        if (job.status != JobStatus.requested &&
            job.status != JobStatus.expired &&
            job.status != JobStatus.cancelled) {
          unawaited(ref.read(sessionControllerProvider.notifier).refresh());
        }
      });
    }
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    _jobSub?.cancel();
    _tickTimer?.cancel();
    super.dispose();
  }

  Future<void> _cancelSearch() async {
    final l10n = VLinkLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.confirmCancelSearchTitle,
      message: l10n.confirmCancelSearchBody,
      confirmLabel: l10n.confirmCancelAction,
    );
    if (!confirmed || !mounted) return;

    final repo = ref.read(requestRepositoryProvider);
    if (repo == null) return;
    setState(() {
      _cancelling = true;
      _error = null;
    });

    final res = await repo.cancelJob(
      widget.jobId,
      reason: 'Customer cancelled',
    );
    if (!mounted) return;
    await res.when(
      ok: (_) async {
        await ref.read(sessionControllerProvider.notifier).refresh();
        if (mounted) context.go(AppRoutes.customer);
      },
      err: (e) async {
        setState(() {
          _cancelling = false;
          _error = localizeAppError(e, l10n);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    final clock = ref.watch(serverClockProvider);
    final status = _job?.status ?? JobStatus.requested;

    if (status == JobStatus.expired || status == JobStatus.cancelled) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                VCard(
                  child: VEmptyState(
                    icon: Icons.search_off,
                    title: l10n.noMechanicAvailable,
                    message: l10n.noMechanicAvailableHint,
                    action: VButton(label: l10n.tryAgain, icon: Icons.refresh, onPressed: () => context.go(AppRoutes.requestFlow)),
                  ),
                ),
                const SizedBox(height: 12),
                VButton(label: l10n.navHome, kind: VButtonKind.outline, onPressed: () => context.go(AppRoutes.customer)),
              ],
            ),
          ),
        ),
      );
    }

    final expiresAt = _job?.expiresAt;
    final remaining = expiresAt == null
        ? const Duration(minutes: 3)
        : clock.remainingUntil(expiresAt);
    final mm = remaining.inMinutes.toString().padLeft(2, '0');
    final ss = (remaining.inSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchingTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              AnimatedBuilder(
                animation: _radarCtrl,
                builder: (context, _) {
                  final scale = 0.75 + (_radarCtrl.value * 0.45);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.brand.withAlpha(
                              ((1 - _radarCtrl.value) * 140).round(),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.brand,
                        ),
                        child: Icon(
                          Icons.handyman_outlined,
                          size: 36,
                          color: colors.brandInk,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Text(
                l10n.searchingTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.searchingSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              StatusChip(
                label: l10n.timeLeftLabel('$mm:$ss'),
                icon: Icons.timer_outlined,
                color: colors.brandDeep,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: colors.error)),
              ],
              const Spacer(),
              VCard(
                child: Column(
                  children: [
                    VStatusChip(VStatus.inProgress, label: 'Searching nearby'),
                    const SizedBox(height: 10),
                    Text(
                      l10n.searchingSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: l10n.cancelRequest,
                isLoading: _cancelling,
                onPressed: _cancelSearch,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
