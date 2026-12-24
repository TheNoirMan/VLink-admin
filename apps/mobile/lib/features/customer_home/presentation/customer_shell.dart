import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/location/location_service.dart';
import 'package:vlink_mobile/core/router/app_router.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/main.dart' show localeProvider;

/// C4 Customer Home map shell + History + Profile tabs.
class CustomerShell extends ConsumerStatefulWidget {
  const CustomerShell({super.key});

  @override
  ConsumerState<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends ConsumerState<CustomerShell> {
  int _tabIndex = 0;
  GeoPoint _userCenter = LocationService.defaultFallbackChennai;
  bool _hasLocationPermission = true;
  final ViewportController _viewportController = ViewportController();

  @override
  void initState() {
    super.initState();
    Future.microtask(_locateUser);
  }

  @override
  void dispose() {
    _viewportController.dispose();
    super.dispose();
  }

  Future<void> _locateUser() async {
    final res = await ref.read(locationServiceProvider).getCurrentOrFallback();
    if (!mounted) return;
    setState(() {
      _userCenter = res.point;
      _hasLocationPermission = res.hasPermission;
    });
    _viewportController.moveTo(
      CameraViewportState(
        center: Point(coordinates: Position(res.point.lng, res.point.lat)),
        zoom: 14.5,
      ),
    );
  }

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
            child: switch (_tabIndex) {
              0 => _buildHomeTab(l10n, colors, session, isOffline),
              1 => EmptyState(icon: Icons.history, title: l10n.navHistory),
              _ => _buildProfileTab(l10n, session),
            },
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

  Widget _buildHomeTab(
    VLinkLocalizations l10n,
    VLinkColors colors,
    VLinkSessionState session,
    bool isOffline,
  ) {
    return Stack(
      children: [
        Positioned(
          top: 100,
          left: 16,
          right: 16,
          height: 380,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: EnvConfig.hasMapboxToken
                ? MapWidget(
                    styleUri: EnvConfig.mapboxStyleUrl,
                    viewport: CameraViewportState(
                      center: Point(
                        coordinates: Position(_userCenter.lng, _userCenter.lat),
                      ),
                      zoom: 14.5,
                    ),
                    viewportController: _viewportController,
                  )
                : Container(
                    color: colors.brandTint,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.map_outlined,
                      size: 72,
                      color: colors.brandDeep.withAlpha(110),
                    ),
                  ),
          ),
        ),
        Positioned(
          top: 20,
          left: 16,
          right: 16,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good evening',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          'Hi, ${session.profile?.fullName?.split(' ').first ?? 'there'}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Theme.of(context).colorScheme.surface,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: IconButton(
                      tooltip: 'Notifications',
                      onPressed: () => context.push('/notifications'),
                      icon: const Icon(Icons.notifications_none_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Material(
                  elevation: 3,
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: _locateUser,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: colors.brandDeep,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _hasLocationPermission
                                ? 'Current location'
                                : 'Location access needed',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (!_hasLocationPermission)
                VLinkStatusBanner(
                  label: 'Location is off',
                  message: l10n.locationDisabledBanner,
                  icon: Icons.location_off,
                  color: colors.warning,
                ),
              if (session.openFees.isNotEmpty) ...[
                const SizedBox(height: 8),
                VLinkStatusBanner(
                  label: 'Payment required',
                  message:
                      l10n.customerOpenFeeWarning(
                        VLinkFormatters.inr(session.openFees.first.amount),
                      )
                      ' · Job ${session.openFees.first.jobId.substring(0, 8)}',
                  icon: Icons.warning_amber,
                  color: colors.warning,
                ),
              ],
              if (session.activeJob != null) ...[
                const SizedBox(height: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    final job = session.activeJob!;
                    if (job.status == JobStatus.requested) {
                      context.push('/customer/searching/${job.id}');
                    } else if (job.status == JobStatus.completed &&
                        job.paymentStatus == PaymentStatus.pending) {
                      context.push(AppRoutes.payment, extra: job);
                    }
                  },
                  child: VLinkStatusBanner(
                    label: 'Active service',
                    message: l10n.customerActiveJobFound(
                      session.activeJob!.id.substring(0, 8),
                      session.activeJob!.status.wireValue,
                    ),
                    icon: Icons.directions_car_outlined,
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 16,
          top: 432,
          child: FloatingActionButton.small(
            heroTag: 'recenter_home',
            backgroundColor: Colors.white,
            foregroundColor: colors.brandDeep,
            tooltip: l10n.recenterMap,
            onPressed: _locateUser,
            child: const Icon(Icons.my_location),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 496,
          child: InfoCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.brandDeep.withAlpha(90),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.customerHomeTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Roadside help, right where you are',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 132,
                  child: Row(
                    children: [
                      Expanded(
                        child: VActionTile(
                          label: 'Report a breakdown',
                          subtitle: 'Get help now',
                          icon: Icons.build_outlined,
                          emphasized: true,
                          onTap: isOffline
                              ? null
                              : () => context.push(
                                  AppRoutes.requestFlow,
                                  extra: _userCenter,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: VActionTile(
                          label: 'Nearby centers',
                          subtitle: 'Find trusted help',
                          icon: Icons.location_on_outlined,
                          onTap: _locateUser,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                VLinkSectionHeader(
                  title: 'Last vehicle service',
                  subtitle: session.activeJob == null
                      ? 'No completed services yet.'
                      : 'Active service in progress',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab(VLinkLocalizations l10n, VLinkSessionState session) {
    final profile = session.profile;
    final colors = Theme.of(context).colorScheme;
    final items = <(IconData, String, VoidCallback)>[
      (
        Icons.edit_outlined,
        'Edit personal details',
        () => context.push('/customer/profile/edit'),
      ),
      (
        Icons.directions_car_outlined,
        l10n.manageVehicles,
        () => context.push(AppRoutes.vehicles),
      ),
      (
        Icons.history_outlined,
        'Service history',
        () => setState(() => _tabIndex = 1),
      ),
      (
        Icons.help_outline,
        'Help and support',
        () => context.push('/settings/help'),
      ),
      (
        Icons.policy_outlined,
        'Policies',
        () => context.push('/settings/policies'),
      ),
      (Icons.settings_outlined, 'Settings', () => context.push('/settings')),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        VCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              VAvatar(
                name: profile?.fullName ?? 'VLink customer',
                size: 72,
                verified: true,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CUSTOMER PROFILE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile?.fullName ?? 'Your profile',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (profile?.email?.isNotEmpty == true)
                      Text(
                        profile!.email!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (profile?.phone?.isNotEmpty == true)
                      Text(
                        profile!.phone!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const VSectionTitle('Your account'),
        VCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                ListTile(
                  minTileHeight: 58,
                  leading: Icon(items[i].$1, color: colors.primary),
                  title: Text(items[i].$2),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: items[i].$3,
                ),
                if (i < items.length - 1) const Divider(height: 1, indent: 64),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        VButton(
          label: l10n.signOut,
          icon: Icons.logout,
          kind: VButtonKind.danger,
          onPressed: () =>
              ref.read(sessionControllerProvider.notifier).signOut(),
        ),
      ],
    );
  }
}
