import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';

final welcomePermissionsRequesterProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    await [Permission.locationWhenInUse, Permission.notification].request();
  },
);

/// C1 Welcome & Permissions explanation screen.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _submitting = false;

  Future<void> _continue() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await ref.read(welcomePermissionsRequesterProvider)();
    } catch (_) {
      // Permission plugin unavailable or denied; proceed cleanly to Sign-In.
    }
    if (!mounted) return;
    ref.read(sessionControllerProvider.notifier).completeWelcome();
    setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.brand,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.build_circle_outlined,
                      color: colors.brandInk,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.appTitle,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ],
              ),
                  const Spacer(flex: 2),
                  Text(
                    l10n.welcomeHeadline,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.welcomeSubhead,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const Spacer(),
                  SingleChildScrollView(
                    child: Column(
                      children: [
                      _PermissionRow(
                        icon: Icons.location_on_outlined,
                        title: l10n.welcomePermLocationTitle,
                        body: l10n.welcomePermLocationBody,
                      ),
                      const SizedBox(height: 12),
                      _PermissionRow(
                        icon: Icons.notifications_active_outlined,
                        title: l10n.welcomePermNotifTitle,
                        body: l10n.welcomePermNotifBody,
                      ),
                    ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: l10n.welcomeGetStarted,
                    icon: Icons.arrow_forward,
                    isLoading: _submitting,
                    onPressed: _continue,
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'I already have an account',
                    icon: Icons.person_outline,
                    onPressed: _submitting ? null : _continue,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: Divider(color: colors.brandDeep.withAlpha(80))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'CUSTOMER  ·  MECHANIC',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: colors.brandDeep,
                                fontWeight: FontWeight.w700,
                                letterSpacing: .8,
                              ),
                        ),
                      ),
                      Expanded(child: Divider(color: colors.brandDeep.withAlpha(80))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.vlinkColors;
    return InfoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.brand.withAlpha(80),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colors.brandInk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
