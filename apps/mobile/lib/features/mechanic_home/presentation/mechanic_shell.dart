import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mechanicPendingTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                status == MechanicStatus.pending
                    ? Icons.hourglass_top
                    : Icons.warning_amber_rounded,
                size: 56,
                color: colors.brandDeep,
              ),
              const SizedBox(height: 16),
              StatusChip(label: status.wireValue, icon: Icons.verified_outlined),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: l10n.refreshStatus,
                icon: Icons.refresh,
                onPressed: () =>
                    ref.read(sessionControllerProvider.notifier).refresh(),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: l10n.signOut,
                icon: Icons.logout,
                onPressed: () =>
                    ref.read(sessionControllerProvider.notifier).signOut(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Approved Mechanic shell (M1 placeholder expanded in M3/M4/M5/M8).
class MechanicShell extends ConsumerWidget {
  const MechanicShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  Text(
                    session.mechanic?.shopName ??
                        session.profile?.fullName ??
                        l10n.mechanicHomeTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.mechanicHomeReady,
                    style: Theme.of(context).textTheme.bodyMedium,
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
