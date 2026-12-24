import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/auth_service.dart';
import 'package:vlink_mobile/core/notifications/push_token_service.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/features/profile/data/profile_repository.dart';

enum AuthPhase {
  initializing,
  welcome,
  unauthenticated,
  blocked,
  incompleteProfile,
  adminOnMobile,
  customer,
  mechanicPending,
  mechanicApproved,
  error,
}

@immutable
class VLinkSessionState {
  const VLinkSessionState({
    required this.phase,
    this.profile,
    this.mechanic,
    this.activeJob,
    this.openFees = const [],
    this.error,
    this.infoMessageKey,
  });

  final AuthPhase phase;
  final Profile? profile;
  final MechanicProfile? mechanic;
  final ActiveJobRef? activeJob;
  final List<OpenFeeDue> openFees;
  final AppError? error;
  final String? infoMessageKey;

  const VLinkSessionState.initializing() : this(phase: AuthPhase.initializing);

  VLinkSessionState copyWith({
    AuthPhase? phase,
    Profile? profile,
    MechanicProfile? mechanic,
    ActiveJobRef? activeJob,
    List<OpenFeeDue>? openFees,
    AppError? error,
    String? infoMessageKey,
    bool clearError = false,
    bool clearInfo = false,
  }) {
    return VLinkSessionState(
      phase: phase ?? this.phase,
      profile: profile ?? this.profile,
      mechanic: mechanic ?? this.mechanic,
      activeJob: activeJob ?? this.activeJob,
      openFees: openFees ?? this.openFees,
      error: clearError ? null : (error ?? this.error),
      infoMessageKey: clearInfo
          ? null
          : (infoMessageKey ?? this.infoMessageKey),
    );
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final pushTokenServiceProvider = Provider<PushTokenService>(
  (ref) => PushTokenService(),
);

final profileRepositoryProvider = Provider<ProfileRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return ProfileRepository(client);
});

final sessionControllerProvider =
    NotifierProvider<SessionController, VLinkSessionState>(
      SessionController.new,
    );

class SessionController extends Notifier<VLinkSessionState> {
  StreamSubscription<AuthState>? _authSub;
  bool _hasCompletedWelcome = false;
  bool _awaitingEmailConfirmation = false;

  @override
  VLinkSessionState build() {
    ref.onDispose(() {
      unawaited(_authSub?.cancel());
    });

    final client = ref.watch(supabaseClientProvider);
    if (client == null) {
      return const VLinkSessionState(phase: AuthPhase.welcome);
    }

    _authSub?.cancel();
    _authSub = client.auth.onAuthStateChange.listen((_) {
      unawaited(refresh());
    });

    Future.microtask(refresh);
    return const VLinkSessionState.initializing();
  }

  void completeWelcome() {
    _hasCompletedWelcome = true;
    if (state.phase == AuthPhase.welcome) {
      state = state.copyWith(
        phase: AuthPhase.unauthenticated,
        clearError: true,
        clearInfo: true,
      );
    }
  }

  Future<void> refresh() async {
    final client = ref.read(supabaseClientProvider);
    final repo = ref.read(profileRepositoryProvider);
    if (client == null || repo == null) {
      state = VLinkSessionState(
        phase: _hasCompletedWelcome
            ? AuthPhase.unauthenticated
            : AuthPhase.welcome,
      );
      return;
    }

    final user = client.auth.currentUser;
    if (user == null) {
      await Sentry.configureScope((s) => s.setUser(null));
      if (_awaitingEmailConfirmation) {
        state = const VLinkSessionState(
          phase: AuthPhase.unauthenticated,
          infoMessageKey: 'emailConfirmationRequired',
        );
        return;
      }
      state = VLinkSessionState(
        phase: _hasCompletedWelcome
            ? AuthPhase.unauthenticated
            : AuthPhase.welcome,
      );
      return;
    }

    await Sentry.configureScope((s) => s.setUser(SentryUser(id: user.id)));
    unawaited(
      ref.read(pushTokenServiceProvider).syncTokenForUser(client, user.id),
    );

    final profileResult = await repo.fetchMyProfile(user.id);
    await profileResult.when(
      err: (err) async {
        state = state.copyWith(phase: AuthPhase.error, error: err);
      },
      ok: (profile) async {
        if (profile == null) {
          state = const VLinkSessionState(
            phase: AuthPhase.error,
            error: AppError(code: 'not_authenticated'),
          );
          return;
        }
        if (profile.isBlocked) {
          state = VLinkSessionState(phase: AuthPhase.blocked, profile: profile);
          return;
        }
        if (!profile.isComplete) {
          state = VLinkSessionState(
            phase: AuthPhase.incompleteProfile,
            profile: profile,
          );
          return;
        }

        switch (profile.role) {
          case UserRole.admin:
            state = VLinkSessionState(
              phase: AuthPhase.adminOnMobile,
              profile: profile,
            );
          case UserRole.customer:
            final jobRes = await repo.fetchCustomerActiveJob(profile.id);
            final feesRes = await repo.fetchOpenFeesDue(profile.id);
            state = VLinkSessionState(
              phase: AuthPhase.customer,
              profile: profile,
              activeJob: jobRes.when(ok: (j) => j, err: (_) => null),
              openFees: feesRes.when(ok: (f) => f, err: (_) => const []),
            );
          case UserRole.mechanic:
            final mechRes = await repo.fetchMechanicProfile(profile.id);
            await mechRes.when(
              err: (err) async {
                state = VLinkSessionState(
                  phase: AuthPhase.error,
                  profile: profile,
                  error: err,
                );
              },
              ok: (mech) async {
                if (mech == null || mech.status != MechanicStatus.approved) {
                  state = VLinkSessionState(
                    phase: AuthPhase.mechanicPending,
                    profile: profile,
                    mechanic: mech,
                  );
                  return;
                }
                final jobRes = await repo.fetchMechanicActiveJob(profile.id);
                state = VLinkSessionState(
                  phase: AuthPhase.mechanicApproved,
                  profile: profile,
                  mechanic: mech,
                  activeJob: jobRes.when(ok: (j) => j, err: (_) => null),
                );
              },
            );
        }
      },
    );
  }

  Future<void> signInWithGoogle() async {
    _hasCompletedWelcome = true;
    final client = ref.read(supabaseClientProvider);
    final authService = ref.read(authServiceProvider);
    state = state.copyWith(clearError: true, clearInfo: true);

    final result = await authService.signInWithGoogle(client);
    await result.when(
      err: (error) async {
        state = state.copyWith(error: error);
      },
      ok: (outcome) async {
        switch (outcome) {
          case SignInOutcome.signedIn:
            await refresh();
          case SignInOutcome.cancelled:
            state = state.copyWith(infoMessageKey: 'signInCancelled');
          case SignInOutcome.browserFlowStarted:
            state = state.copyWith(infoMessageKey: 'signInUseBrowserFallback');
        }
      },
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _hasCompletedWelcome = true;
    _awaitingEmailConfirmation = false;
    state = state.copyWith(clearError: true, clearInfo: true);
    final result = await ref
        .read(authServiceProvider)
        .signInWithEmail(
          ref.read(supabaseClientProvider),
          email: email,
          password: password,
        );
    await result.when(
      err: (error) async => state = state.copyWith(error: error),
      ok: (_) async => refresh(),
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String accountType,
  }) async {
    _hasCompletedWelcome = true;
    _awaitingEmailConfirmation = false;
    state = state.copyWith(clearError: true, clearInfo: true);
    final result = await ref
        .read(authServiceProvider)
        .signUpWithEmail(
          ref.read(supabaseClientProvider),
          email: email,
          password: password,
          fullName: fullName,
          accountType: accountType,
        );
    await result.when(
      err: (error) async => state = state.copyWith(error: error),
      ok: (created) async {
        if (created) {
          await refresh();
        } else {
          _awaitingEmailConfirmation = true;
          state = state.copyWith(infoMessageKey: 'emailConfirmationRequired');
        }
      },
    );
  }

  Future<void> resetPassword({required String email}) async {
    state = state.copyWith(clearError: true, clearInfo: true);
    final result = await ref
        .read(authServiceProvider)
        .resetPassword(ref.read(supabaseClientProvider), email: email);
    await result.when(
      err: (error) async => state = state.copyWith(error: error),
      ok: (_) async =>
          state = state.copyWith(infoMessageKey: 'passwordResetSent'),
    );
  }

  Future<void> resendSignupConfirmation({required String email}) async {
    state = state.copyWith(clearError: true, clearInfo: true);
    final result = await ref
        .read(authServiceProvider)
        .resendSignupConfirmation(
          ref.read(supabaseClientProvider),
          email: email,
        );
    await result.when(
      err: (error) async => state = state.copyWith(error: error),
      ok: (_) async => state = state.copyWith(
        infoMessageKey: 'emailConfirmationRequired',
      ),
    );
  }

  Future<Result<Profile>> saveProfile({
    required String fullName,
    required String phone,
  }) async {
    final repo = ref.read(profileRepositoryProvider);
    final userId =
        state.profile?.id ??
        ref.read(supabaseClientProvider)?.auth.currentUser?.id;
    if (repo == null || userId == null) {
      return const Err(AppError(code: 'not_authenticated'));
    }

    final result = await repo.updateMyProfile(
      userId: userId,
      fullName: fullName,
      phone: phone,
    );
    await result.when(ok: (_) => refresh(), err: (_) async {});
    return result;
  }

  Future<void> signOut() async {
    _hasCompletedWelcome = true;
    final client = ref.read(supabaseClientProvider);
    await ref.read(authServiceProvider).signOut(client);
    await Sentry.configureScope((s) => s.setUser(null));
    state = const VLinkSessionState(phase: AuthPhase.unauthenticated);
  }
}
