import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:video_player/video_player.dart';

/// C2 Sign-in screen (Google OAuth only per Spec §2).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({this.initialAccountType = 'customer', super.key});

  final String initialAccountType;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  late final VideoPlayerController _video;
  bool _videoReady = false;
  bool _signingIn = false;
  bool _createAccount = false;
  bool _showPassword = false;
  late String _accountType = widget.initialAccountType;
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _video = VideoPlayerController.asset('assets/videos/vlink_road.mp4');
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      await _video.initialize();
      await _video.setLooping(true);
      await _video.setVolume(0);
      if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
      await _video.play();
      if (mounted) setState(() => _videoReady = true);
    } catch (_) {}
  }

  @override
  void dispose() {
    unawaited(_video.dispose());
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_signingIn) return;
    setState(() => _signingIn = true);
    await ref.read(sessionControllerProvider.notifier).signInWithGoogle();
    if (mounted) {
      setState(() => _signingIn = false);
    }
  }

  Future<void> _handleEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid email address.')),
      );
      return;
    }
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters.'),
        ),
      );
      return;
    }
    if (_createAccount && _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter your full name.')));
      return;
    }
    if (_createAccount && password != confirmPassword) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match.')));
      return;
    }
    setState(() => _signingIn = true);
    final controller = ref.read(sessionControllerProvider.notifier);
    if (_createAccount) {
      await controller.signUpWithEmail(
        email: email,
        password: password,
        fullName: _nameController.text.trim(),
        accountType: _accountType,
      );
    } else {
      await controller.signInWithEmail(email: email, password: password);
    }
    if (mounted) setState(() => _signingIn = false);
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email address first.')),
      );
      return;
    }
    setState(() => _signingIn = true);
    await ref
        .read(sessionControllerProvider.notifier)
        .resetPassword(email: email);
    if (mounted) setState(() => _signingIn = false);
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
      feedbackMessage = session.error!.code == 'wrong_password'
          ? 'The email or password is incorrect.'
          : session.error!.code == 'email_already_registered'
          ? 'This email is already registered. Sign in instead.'
          : session.error!.code == 'weak_password'
          ? 'Choose a stronger password with at least 6 characters.'
          : session.error!.code == 'email_confirmation_required'
          ? 'Please confirm your email address before signing in.'
          : session.error!.code == 'sign_in_missing_config'
          ? l10n.signInMissingConfig
          : localizeAppError(session.error!, l10n);
    } else if (session.infoMessageKey == 'signInCancelled') {
      feedbackMessage = l10n.signInCancelled;
    } else if (session.infoMessageKey == 'signInUseBrowserFallback') {
      feedbackMessage = l10n.signInUseBrowserFallback;
    } else if (session.infoMessageKey == 'emailConfirmationRequired') {
      feedbackMessage = 'Account created. Check your email to confirm your address, then sign in.';
    } else if (session.infoMessageKey == 'passwordResetSent') {
      feedbackMessage = 'Check your email for a password reset link.';
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF031511)),
          if (_videoReady)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _video.value.size.width,
                height: _video.value.size.height,
                child: VideoPlayer(_video),
              ),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x33031511), Color(0xEE031511)],
              ),
            ),
          ),
          Column(
            children: [
          if (isOffline) const OfflineBanner(),
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'customer', label: Text('Customer'), icon: Icon(Icons.person_outline)),
                        ButtonSegment(value: 'mechanic', label: Text('Mechanic'), icon: Icon(Icons.build_outlined)),
                      ],
                      selected: {_accountType},
                      onSelectionChanged: _signingIn
                          ? null
                          : (value) => setState(() => _accountType = value.first),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _accountType == 'mechanic'
                          ? 'Mechanic account'
                          : 'Customer account',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: colors.brand,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 16),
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
                      if (session.infoMessageKey == 'emailConfirmationRequired')
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _signingIn
                                ? null
                                : () => ref
                                    .read(sessionControllerProvider.notifier)
                                    .resendSignupConfirmation(
                                      email: _emailController.text.trim(),
                                    ),
                            child: const Text('Resend confirmation email'),
                          ),
                        ),
                    ],
                    const SizedBox(height: 20),
                    if (_createAccount) ...[
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: !_showPassword,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: 'Password',
                        helperText: 'At least 6 characters',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _showPassword ? 'Hide password' : 'Show password',
                          onPressed: () => setState(() => _showPassword = !_showPassword),
                          icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!_createAccount)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _signingIn ? null : _forgotPassword,
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    if (_createAccount) ...[
                      TextField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    PrimaryButton(
                      label: _createAccount
                          ? 'Create account'
                          : 'Sign in with email',
                      icon: _createAccount
                          ? Icons.person_add_alt_1
                          : Icons.login,
                      isLoading: _signingIn,
                      onPressed: isOffline ? null : _handleEmail,
                    ),
                    Center(
                      child: TextButton(
                        onPressed: _signingIn
                            ? null
                            : () => setState(
                                () => _createAccount = !_createAccount,
                              ),
                        child: Text(
                          _createAccount
                              ? 'Already have an account? Sign in'
                              : 'New to VLink? Create an account',
                        ),
                      ),
                    ),
                    if (EnvConfig.googleWebClientId.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: colors.brandDeep,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: isOffline || _signingIn
                            ? null
                            : _handleSignIn,
                        icon: const Icon(Icons.login),
                        label: Text(l10n.signInWithGoogle),
                      ),
                    ],
                    ],
                  ),
                ),
              ),
            ),
          ),
            ],
          ),
        ],
      ),
    );
  }
}
