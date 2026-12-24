import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/features/auth/presentation/welcome_screen.dart';
import 'package:vlink_mobile/main.dart';

class _FakeSessionController extends SessionController {
  _FakeSessionController(this._initial);
  final VLinkSessionState _initial;

  @override
  VLinkSessionState build() => _initial;

  @override
  Future<void> refresh() async {}

  @override
  Future<void> signOut() async {
    state = const VLinkSessionState(phase: AuthPhase.unauthenticated);
  }
}

class _FixedLocaleNotifier extends LocaleNotifier {
  _FixedLocaleNotifier(this._locale);
  final Locale _locale;

  @override
  Locale build() => _locale;
}

Widget _appWithSession(
  VLinkSessionState initial, {
  required String testKey,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    key: ValueKey(testKey),
    overrides: [
      sessionControllerProvider.overrideWith(
        () => _FakeSessionController(initial),
      ),
      localeProvider.overrideWith(() => _FixedLocaleNotifier(locale)),
      isOfflineProvider.overrideWith((ref) => Stream.value(false)),
      welcomePermissionsRequesterProvider.overrideWithValue(() async {}),
    ],
    child: const VLinkMobileApp(),
  );
}

void main() {
  testWidgets('Welcome flow transitions to Sign In on Get Started', (
    tester,
  ) async {
    await tester.pumpWidget(
      _appWithSession(
        const VLinkSessionState(phase: AuthPhase.welcome),
        testKey: 'welcome',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Location access'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to VLink'), findsOneWidget);
    expect(
      find.text('Continue with Google'),
      EnvConfig.googleWebClientId.isEmpty ? findsNothing : findsOneWidget,
    );
  });

  testWidgets('Complete Profile validates phone in English and Tamil', (
    tester,
  ) async {
    const incomplete = Profile(
      id: 'u1',
      role: UserRole.customer,
      fullName: 'Kavin',
      email: 'kavin@example.com',
    );
    await tester.pumpWidget(
      _appWithSession(
        const VLinkSessionState(
          phase: AuthPhase.incompleteProfile,
          profile: incomplete,
        ),
        testKey: 'complete-en',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Complete your profile'), findsOneWidget);
    await tester.tap(find.text('Save & continue'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);

    await tester.pumpWidget(
      _appWithSession(
        const VLinkSessionState(
          phase: AuthPhase.incompleteProfile,
          profile: incomplete,
        ),
        testKey: 'complete-ta',
        locale: const Locale('ta'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('உங்கள் சுயவிவரத்தை நிறைவு செய்யவும்'), findsOneWidget);
  });

  testWidgets(
    'Role routing shows Blocked, Admin notice, Customer & Mechanic shells',
    (tester) async {
      await tester.pumpWidget(
        _appWithSession(
          const VLinkSessionState(
            phase: AuthPhase.blocked,
            profile: Profile(
              id: 'u1',
              role: UserRole.customer,
              isBlocked: true,
            ),
          ),
          testKey: 'blocked',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Account suspended'), findsOneWidget);

      await tester.pumpWidget(
        _appWithSession(
          const VLinkSessionState(
            phase: AuthPhase.adminOnMobile,
            profile: Profile(
              id: 'a1',
              role: UserRole.admin,
              fullName: 'Admin',
              phone: '9876543210',
            ),
          ),
          testKey: 'admin',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Use VLink Admin Web'), findsOneWidget);

      await tester.pumpWidget(
        _appWithSession(
          const VLinkSessionState(
            phase: AuthPhase.mechanicPending,
            profile: Profile(
              id: 'm1',
              role: UserRole.mechanic,
              fullName: 'Suresh',
              phone: '9876543210',
            ),
            mechanic: MechanicProfile(
              userId: 'm1',
              status: MechanicStatus.pending,
              shopName: 'Suresh Auto Care',
            ),
          ),
          testKey: 'mech-pending',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Verification in progress'), findsOneWidget);

      await tester.pumpWidget(
        _appWithSession(
          const VLinkSessionState(
            phase: AuthPhase.customer,
            profile: Profile(
              id: 'c1',
              role: UserRole.customer,
              fullName: 'Priya',
              phone: '9876543210',
            ),
          ),
          testKey: 'customer',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Request roadside help'), findsOneWidget);
    },
  );
}
