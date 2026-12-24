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
import 'package:vlink_mobile/features/customer_payment/presentation/payment_screen.dart';
import 'package:vlink_mobile/features/mechanic_home/presentation/mechanic_shell.dart';
import 'package:vlink_mobile/features/profile/presentation/complete_profile_screen.dart';
import 'package:vlink_mobile/features/vehicles/presentation/vehicles_screen.dart';
import 'package:vlink_mobile/features/mechanic_rates/presentation/rate_card_screen.dart';
import 'package:vlink_mobile/features/customer_tracking/presentation/tracking_screen.dart';
import 'package:vlink_mobile/features/mechanic_job/presentation/job_service_screen.dart';
import 'package:vlink_mobile/features/chat/presentation/chat_screen.dart';
import 'package:vlink_mobile/features/notifications/presentation/notifications_screen.dart';
import 'package:vlink_mobile/features/reviews/presentation/review_screen.dart';
import 'package:vlink_mobile/features/mechanic_earnings/presentation/earnings_screen.dart';
import 'package:vlink_mobile/features/history/presentation/history_screen.dart';
import 'package:vlink_mobile/features/mechanic_profile/presentation/mechanic_profile_screen.dart';
import 'package:vlink_mobile/features/mechanic_onboarding/presentation/become_mechanic_screen.dart';
import 'package:vlink_mobile/features/ui_gallery/presentation/ui_gallery_screen.dart';
import 'package:vlink_mobile/features/settings/presentation/settings_screen.dart';
import 'package:vlink_mobile/features/settings/presentation/settings_info_screen.dart';
import 'package:vlink_mobile/features/mechanic_profile/presentation/mechanic_profile_detail_screen.dart';
import 'package:vlink_mobile/features/history/presentation/job_detail_screen.dart';
import 'package:vlink_mobile/features/support/presentation/support_screen.dart';
import 'package:vlink_mobile/features/support/presentation/report_problem_screen.dart';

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
  static const payment = '/customer/payment';
  static const mechanicPending = '/mechanic/pending';
  static const mechanicApplication = '/mechanic/application';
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

      if (kDebugMode && loc == '/__ui_gallery') return null;

      if (session.phase == AuthPhase.customer) {
        final active = session.activeJob;
        if (active != null &&
            active.status == JobStatus.requested &&
            !loc.startsWith('/customer/searching/')) {
          return '/customer/searching/${active.id}';
        }
        if (active != null &&
            active.status != JobStatus.requested &&
            active.status != JobStatus.completed &&
            !loc.startsWith('/customer/tracking/')) {
          return '/customer/tracking/${active.id}';
        }
        if (loc.startsWith('/customer')) return null;
        return AppRoutes.customer;
      }

      if (session.phase == AuthPhase.mechanicApproved &&
          session.activeJob != null &&
          session.activeJob!.status != JobStatus.completed &&
          !loc.startsWith('/mechanic/job/')) {
        return '/mechanic/job/${session.activeJob!.id}';
      }

      final target = switch (session.phase) {
        AuthPhase.initializing => AppRoutes.splash,
        AuthPhase.welcome => AppRoutes.welcome,
        AuthPhase.unauthenticated => AppRoutes.signIn,
        AuthPhase.blocked => AppRoutes.blocked,
        AuthPhase.incompleteProfile => AppRoutes.completeProfile,
        AuthPhase.adminOnMobile => AppRoutes.adminNotice,
        AuthPhase.customer => AppRoutes.customer,
        AuthPhase.mechanicPending =>
          session.mechanic?.shopName == null
              ? AppRoutes.mechanicApplication
              : AppRoutes.mechanicPending,
        AuthPhase.mechanicApproved => AppRoutes.mechanic,
        AuthPhase.error => AppRoutes.error,
      };

      if (loc == target) return null;
      return target;
    },
    routes: [
      if (kDebugMode)
        GoRoute(
          path: '/__ui_gallery',
          builder: (_, _) => const UiGalleryScreen(),
        ),
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(path: AppRoutes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(
        path: AppRoutes.completeProfile,
        builder: (_, _) => const CompleteProfileScreen(),
      ),
      GoRoute(
        path: '/customer/profile/edit',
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
        path: AppRoutes.payment,
        builder: (_, state) => PaymentScreen(job: state.extra! as JobDetail),
      ),
      GoRoute(
        path: '/customer/searching/:jobId',
        builder: (_, state) =>
            SearchingScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(
        path: '/customer/tracking/:jobId',
        builder: (_, state) =>
            TrackingScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(
        path: AppRoutes.mechanicApplication,
        builder: (_, _) => const BecomeMechanicScreen(),
      ),
      GoRoute(
        path: AppRoutes.mechanicPending,
        builder: (_, _) => const MechanicPendingScreen(),
      ),
      GoRoute(
        path: AppRoutes.mechanic,
        builder: (_, _) => const MechanicShell(),
      ),
      GoRoute(
        path: '/mechanic/rates',
        builder: (_, _) => const RateCardScreen(),
      ),
      GoRoute(
        path: '/mechanic/job/:jobId',
        builder: (_, state) =>
            JobServiceScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(
        path: '/job/:jobId/chat',
        builder: (_, state) =>
            ChatScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: '/support', builder: (_, _) => const SupportScreen()),
      GoRoute(path: '/feedback', builder: (_, _) => const FeedbackScreen()),
      GoRoute(path: '/job/:jobId/report', builder: (_, state) => ReportProblemScreen(jobId: state.pathParameters['jobId']!)),
      GoRoute(
        path: '/review/:jobId',
        builder: (_, state) =>
            ReviewScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(
        path: '/mechanic/earnings',
        builder: (_, _) => const EarningsScreen(),
      ),
      GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
      GoRoute(
        path: '/job/:jobId/detail',
        builder: (_, state) =>
            JobDetailScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/settings/privacy',
        builder: (_, _) => const SettingsInfoScreen(
          title: 'Privacy and your data',
          sections: [
            SettingsInfoSection(
              'Your choices',
              'Manage marketing preferences, request a copy or correction of your data, and contact support about account privacy.',
            ),
            SettingsInfoSection(
              'Account deletion',
              'Account deletion is permanent and may be subject to active-job, payment, and legal record requirements. Contact support before requesting deletion.',
            ),
          ],
        ),
      ),
      GoRoute(
        path: '/settings/policies',
        builder: (_, _) => const SettingsInfoScreen(
          title: 'Policies',
          sections: [
            SettingsInfoSection(
              'Cancellation',
              'Cancellation is free before the mechanic arrives. After GPS-verified arrival, a distance-based convenience fee may apply and is shown before confirmation.',
            ),
            SettingsInfoSection(
              'Refunds',
              'Online payment outcomes are confirmed by the server. Contact support with the job reference for a payment or refund question.',
            ),
          ],
        ),
      ),
      GoRoute(
        path: '/settings/help',
        builder: (_, _) => const SettingsInfoScreen(
          title: 'Help and support',
          sections: [
            SettingsInfoSection(
              'Frequently asked questions',
              'You can track an active mechanic, message or call from the live job screen, and find receipts in job history.',
            ),
            SettingsInfoSection(
              'Contact support',
              'When contacting support, include the job reference, a short description, and any relevant screenshot. Never share your password or payment PIN.',
            ),
          ],
        ),
      ),
      GoRoute(
        path: '/settings/legal',
        builder: (_, _) => const SettingsInfoScreen(
          title: 'Terms, privacy and About',
          sections: [
            SettingsInfoSection('VLink', 'Version 1.0.0'),
            SettingsInfoSection(
              'Terms and privacy',
              'VLink uses your account, location, job, payment, and communication data to provide roadside assistance. The full legal documents should be reviewed before release.',
            ),
          ],
        ),
      ),
      GoRoute(
        path: '/mechanic/profile',
        builder: (_, _) => const MechanicProfileScreen(),
      ),
      GoRoute(
        path: '/mechanic/profile/shop',
        builder: (_, _) => const MechanicProfileDetailScreen(documents: false),
      ),
      GoRoute(
        path: '/mechanic/profile/documents',
        builder: (_, _) => const MechanicProfileDetailScreen(documents: true),
      ),
    ],
  );
});
