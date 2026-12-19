import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

/// C2 Sign-in screen (Google OAuth only per Spec §2).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _signingIn = false;

  Future<void> _handleSignIn() async {
    if (_signingIn) return;
    setState(() => _signingIn = true);
    await ref.read(sessionControllerProvider.notifier).signInWithGoogle();
    if (mounted) {
      setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    final session = ref.watch(sessionControllerProvider);
    final isOffline = ref.watch(isOfflineProvider).value ?? false;

    String? feedbackMessage;
    bool isError = false;
    if (session.error != null) {
      isError = true;
      feedbackMessage = session.error!.code == 'sign_in_missing_config'
          ? l10n.signInMissingConfig
          : localizeAppError(session.error!, l10n);
    } else if (session.infoMessageKey == 'signInCancelled') {
      feedbackMessage = l10n.signInCancelled;
    } else if (session.infoMessageKey == 'signInUseBrowserFallback') {
      feedbackMessage = l10n.signInUseBrowserFallback;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Column(
        children: [
          if (isOffline) const OfflineBanner(),
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    StatusChip(
                      label: l10n.tagline,
                      icon: Icons.verified_user_outlined,
                      color: colors.brandDeep,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.signInTitle,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.signInSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (feedbackMessage != null) ...[
                      const SizedBox(height: 20),
                      InfoCard(
                        color: isError
                            ? colors.error.withAlpha(20)
                            : colors.brand.withAlpha(60),
                        child: Row(
                          children: [
                            Icon(
                              isError
                                  ? Icons.error_outline
                                  : Icons.info_outline,
                              color: isError ? colors.error : colors.brandInk,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(feedbackMessage)),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(),
                    PrimaryButton(
                      label: l10n.signInWithGoogle,
                      icon: Icons.login,
                      isLoading: _signingIn,
                      onPressed: isOffline ? null : _handleSignIn,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
