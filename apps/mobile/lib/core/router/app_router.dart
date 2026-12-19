import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/features/auth/presentation/sign_in_screen.dart';
import 'package:vlink_mobile/features/auth/presentation/status_screens.dart';
import 'package:vlink_mobile/features/auth/presentation/welcome_screen.dart';
import 'package:vlink_mobile/features/customer_home/presentation/customer_shell.dart';
import 'package:vlink_mobile/features/customer_request/presentation/request_flow_screen.dart';
import 'package:vlink_mobile/features/customer_request/presentation/searching_screen.dart';
import 'package:vlink_mobile/features/mechanic_home/presentation/mechanic_shell.dart';
import 'package:vlink_mobile/features/profile/presentation/complete_profile_screen.dart';
import 'package:vlink_mobile/features/vehicles/presentation/vehicles_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const splash = '/';
  static const welcome = '/welcome';
  static const signIn = '/signin';
  static const completeProfile = '/complete-profile';
  static const blocked = '/blocked';
  static const adminNotice = '/admin-notice';
  static const error = '/session-error';
  static const customer = '/customer';
  static const vehicles = '/customer/vehicles';
  static const requestFlow = '/customer/request';
  static const mechanicPending = '/mechanic/pending';
  static const mechanic = '/mechanic';
}

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this.ref) {
    ref.listen<VLinkSessionState>(sessionControllerProvider, (_, _) {
      notifyListeners();
    });
  }

  final Ref ref;
}

final mobileRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      final loc = state.matchedLocation;

      if (session.phase == AuthPhase.customer) {
        final active = session.activeJob;
        if (active != null &&
            active.status == JobStatus.requested &&
            !loc.startsWith('/customer/searching/')) {
          return '/customer/searching/${active.id}';
        }
        if (loc.startsWith('/customer')) return null;
        return AppRoutes.customer;
      }

      final target = switch (session.phase) {
        AuthPhase.initializing => AppRoutes.splash,
        AuthPhase.welcome => AppRoutes.welcome,
        AuthPhase.unauthenticated => AppRoutes.signIn,
        AuthPhase.blocked => AppRoutes.blocked,
        AuthPhase.incompleteProfile => AppRoutes.completeProfile,
        AuthPhase.adminOnMobile => AppRoutes.adminNotice,
        AuthPhase.customer => AppRoutes.customer,
        AuthPhase.mechanicPending => AppRoutes.mechanicPending,
        AuthPhase.mechanicApproved => AppRoutes.mechanic,
        AuthPhase.error => AppRoutes.error,
      };

      if (loc == target) return null;
      return target;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, _) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.completeProfile,
        builder: (_, _) => const CompleteProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.blocked,
        builder: (_, _) => const AccountBlockedScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminNotice,
        builder: (_, _) => const AdminOnMobileScreen(),
      ),
      GoRoute(
        path: AppRoutes.error,
        builder: (_, _) => const SessionErrorScreen(),
      ),
      GoRoute(
        path: AppRoutes.customer,
        builder: (_, _) => const CustomerShell(),
      ),
      GoRoute(
        path: AppRoutes.vehicles,
        builder: (_, _) => const VehiclesScreen(),
      ),
      GoRoute(
        path: AppRoutes.requestFlow,
        builder: (_, state) => RequestFlowScreen(
          initialPoint: state.extra is GeoPoint
              ? state.extra! as GeoPoint
              : null,
        ),
      ),
      GoRoute(
        path: '/customer/searching/:jobId',
        builder: (_, state) => SearchingScreen(
          jobId: state.pathParameters['jobId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.mechanicPending,
        builder: (_, _) => const MechanicPendingScreen(),
      ),
      GoRoute(
        path: AppRoutes.mechanic,
        builder: (_, _) => const MechanicShell(),
      ),
    ],
  );
});
