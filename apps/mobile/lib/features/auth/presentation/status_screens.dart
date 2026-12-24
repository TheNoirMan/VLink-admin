import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colors.brandDeep),
            const SizedBox(height: 16),
            Text(l10n.loading, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class AccountBlockedScreen extends ConsumerWidget {
  const AccountBlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    return VScaffold(
      title: l10n.appTitle,
      showBack: false,
      children: [
        VCard(
          color: colors.error.withAlpha(18),
          child: VEmptyState(
            icon: Icons.block,
            title: l10n.accountBlockedTitle,
            message: l10n.accountBlockedBody,
          ),
        ),
        const SizedBox(height: 16),
        VButton(
          label: l10n.signOut,
          icon: Icons.logout,
          kind: VButtonKind.outline,
          onPressed: () =>
              ref.read(sessionControllerProvider.notifier).signOut(),
        ),
      ],
    );
  }
}

class AdminOnMobileScreen extends ConsumerWidget {
  const AdminOnMobileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    return VScaffold(
      title: l10n.appTitle,
      showBack: false,
      children: [
        VCard(
          child: VEmptyState(
            icon: Icons.admin_panel_settings_outlined,
            title: l10n.adminMobileNoticeTitle,
            message: l10n.adminMobileNoticeBody,
          ),
        ),
        const SizedBox(height: 16),
        VButton(
          label: l10n.signOut,
          icon: Icons.logout,
          kind: VButtonKind.outline,
          onPressed: () =>
              ref.read(sessionControllerProvider.notifier).signOut(),
        ),
      ],
    );
  }
}

class SessionErrorScreen extends ConsumerWidget {
  const SessionErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = VLinkLocalizations.of(context);
    final err = ref.watch(sessionControllerProvider).error;
    final msg = err != null ? localizeAppError(err, l10n) : l10n.errUnknown;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Column(
        children: [
          Expanded(
            child: ErrorState(
              message: msg,
              onRetry: () =>
                  ref.read(sessionControllerProvider.notifier).refresh(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SecondaryButton(
              label: l10n.signOut,
              icon: Icons.logout,
              onPressed: () =>
                  ref.read(sessionControllerProvider.notifier).signOut(),
            ),
          ),
        ],
      ),
    );
  }
}
