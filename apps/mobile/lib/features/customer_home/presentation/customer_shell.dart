import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/main.dart' show localeProvider;

/// Customer shell (M1 placeholder structure expanded in M2/M4/M6/M8).
class CustomerShell extends ConsumerStatefulWidget {
  const CustomerShell({super.key});

  @override
  ConsumerState<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends ConsumerState<CustomerShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    final session = ref.watch(sessionControllerProvider);
    final isOffline = ref.watch(isOfflineProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          TextButton(
            onPressed: () => ref.read(localeProvider.notifier).toggle(),
            child: Text(
              ref.watch(localeProvider).languageCode == 'en'
                  ? l10n.languageTamil
                  : l10n.languageEnglish,
              style: TextStyle(
                color: colors.brandInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isOffline) const OfflineBanner(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: switch (_tabIndex) {
                0 => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (session.openFees.isNotEmpty) ...[
                      InfoCard(
                        color: colors.warning.withAlpha(24),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber, color: colors.warning),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.customerOpenFeeWarning(
                                  VLinkFormatters.inr(
                                    session.openFees.first.amount,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (session.activeJob != null) ...[
                      InfoCard(
                        color: colors.brand.withAlpha(65),
                        child: StatusChip(
                          label: l10n.customerActiveJobFound(
                            session.activeJob!.id.substring(0, 8),
                            session.activeJob!.status.wireValue,
                          ),
                          icon: Icons.directions_car_outlined,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      l10n.customerHomeTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.customerHomeReady,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                1 => EmptyState(
                  icon: Icons.history,
                  title: l10n.navHistory,
                ),
                _ => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoCard(
                      child: Row(
                        children: [
                          AvatarWithFallback(
                            imageUrl: session.profile?.avatarUrl,
                            name: session.profile?.fullName,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  session.profile?.fullName ?? '',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text(session.profile?.phone ?? ''),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    SecondaryButton(
                      label: l10n.signOut,
                      icon: Icons.logout,
                      onPressed: () => ref
                          .read(sessionControllerProvider.notifier)
                          .signOut(),
                    ),
                  ],
                ),
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
