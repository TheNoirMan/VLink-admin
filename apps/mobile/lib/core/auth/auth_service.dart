import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/notifications/push_token_service.dart';

enum SignInOutcome { signedIn, cancelled, browserFlowStarted }

/// Handles Google OAuth sign-in via native token exchange and Supabase cleanup.
class AuthService {
  AuthService({PushTokenService? pushTokenService})
    : _pushTokenService = pushTokenService ?? PushTokenService();

  final PushTokenService _pushTokenService;
  bool _googleInitialized = false;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: EnvConfig.googleWebClientId.isNotEmpty
          ? EnvConfig.googleWebClientId
          : null,
    );
    _googleInitialized = true;
  }

  Future<Result<SignInOutcome>> signInWithGoogle(SupabaseClient? client) async {
    if (client == null) {
      return const Err(AppError(code: 'sign_in_missing_config'));
    }

    try {
      await _ensureGoogleInitialized();
      if (GoogleSignIn.instance.supportsAuthenticate()) {
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken != null && idToken.isNotEmpty) {
          await client.auth.signInWithIdToken(
            provider: OAuthProvider.google,
            idToken: idToken,
          );
          return const Ok(SignInOutcome.signedIn);
        }
      }
      // Fallback when native ID token is unavailable (e.g. missing SHA-1 client).
      final launched = await client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.vlink://login-callback',
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      if (launched) {
        return const Ok(SignInOutcome.browserFlowStarted);
      }
      return const Err(AppError(code: 'unknown'));
    } on GoogleSignInException catch (error, stack) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        return const Ok(SignInOutcome.cancelled);
      }
      await Sentry.captureException(error, stackTrace: stack);
      return Err(AppError(code: 'unknown', detail: error.description));
    } catch (error, stack) {
      final appError = AppError.fromException(error);
      if (!appError.isKnownBackendCode) {
        await Sentry.captureException(error, stackTrace: stack);
      }
      return Err(appError);
    }
  }

  Future<Result<bool>> signInWithEmail(
    SupabaseClient? client, {
    required String email,
    required String password,
  }) async {
    if (client == null) {
      return const Err(AppError(code: 'sign_in_missing_config'));
    }
    try {
      await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return const Ok(true);
    } catch (error, stack) {
      await Sentry.captureException(error, stackTrace: stack);
      if (error is AuthException &&
          error.message.toLowerCase().contains('email not confirmed')) {
        return const Err(AppError(code: 'email_confirmation_required'));
      }
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<bool>> signUpWithEmail(
    SupabaseClient? client, {
    required String email,
    required String password,
    required String fullName,
    required String accountType,
  }) async {
    if (client == null) {
      return const Err(AppError(code: 'sign_in_missing_config'));
    }
    try {
      final result = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'account_type': accountType,
        },
      );
      return Ok(result.session != null);
    } catch (error, stack) {
      await Sentry.captureException(error, stackTrace: stack);
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<bool>> resetPassword(
    SupabaseClient? client, {
    required String email,
  }) async {
    if (client == null) {
      return const Err(AppError(code: 'sign_in_missing_config'));
    }
    try {
      await client.auth.resetPasswordForEmail(email.trim());
      return const Ok(true);
    } catch (error, stack) {
      await Sentry.captureException(error, stackTrace: stack);
      return Err(AppError.fromException(error));
    }
  }

  Future<Result<bool>> resendSignupConfirmation(
    SupabaseClient? client, {
    required String email,
  }) async {
    if (client == null) {
      return const Err(AppError(code: 'sign_in_missing_config'));
    }
    try {
      await client.auth.resend(type: OtpType.signup, email: email.trim());
      return const Ok(true);
    } catch (error, stack) {
      await Sentry.captureException(error, stackTrace: stack);
      return Err(AppError.fromException(error));
    }
  }

  Future<void> signOut(SupabaseClient? client) async {
    if (client != null) {
      await _pushTokenService.removeCurrentToken(client);
    }
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (_) {
      // Foreground service not running or unsupported in tests.
    }
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Ignore Google sign-out failures on logout.
    }
    await client?.auth.signOut();
  }
}
