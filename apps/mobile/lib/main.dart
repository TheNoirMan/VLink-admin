import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('en');

  void toggle() {
    state = state.languageCode == 'en'
        ? const Locale('ta')
        : const Locale('en');
  }
}

final mobileRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const _M0BootstrapScreen(),
      ),
      GoRoute(
        path: '/map-preview',
        builder: (context, state) => const _M0MapPreviewScreen(),
      ),
    ],
  );
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (EnvConfig.hasSupabaseConfig) {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabaseAnonKey,
    );
  }

  if (EnvConfig.hasMapboxToken) {
    MapboxOptions.setAccessToken(EnvConfig.mapboxPublicToken);
  }

  // Firebase initialization requires google-services.json; guard until provided.
  if (Firebase.apps.isNotEmpty) {
    await FirebaseMessaging.instance.getInitialMessage();
  }

  if (EnvConfig.hasSentryDsn) {
    await SentryFlutter.init(
      (options) => options.dsn = EnvConfig.sentryDsn,
      appRunner: () => runApp(const ProviderScope(child: VLinkMobileApp())),
    );
  } else {
    runApp(const ProviderScope(child: VLinkMobileApp()));
  }
}

class VLinkMobileApp extends ConsumerWidget {
  const VLinkMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(mobileRouterProvider);

    return MaterialApp.router(
      title: 'VLink',
      debugShowCheckedModeBanner: false,
      theme: VLinkTheme.light(),
      locale: locale,
      supportedLocales: VLinkLocalizations.supportedLocales,
      localizationsDelegates: VLinkLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}

class _M0BootstrapScreen extends ConsumerWidget {
  const _M0BootstrapScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          TextButton(
            onPressed: () => ref.read(localeProvider.notifier).toggle(),
            child: Text(
              ref.watch(localeProvider).languageCode.toUpperCase(),
              style: TextStyle(
                color: colors.brandInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(
              label: l10n.envLabel(EnvConfig.env),
              icon: Icons.verified_outlined,
              color: colors.brandDeep,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.tagline,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            const PriceText(1234),
            const SizedBox(height: 24),
            PrimaryButton(
              label: l10n.signInWithGoogle,
              icon: Icons.login,
              onPressed: () => _probeCoreBindings(context),
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: l10n.mapPreview,
              icon: Icons.map_outlined,
              onPressed: () => context.push('/map-preview'),
            ),
          ],
        ),
      ),
    );
  }

  /// References core platform plugins so release size measurement reflects M0.
  Future<void> _probeCoreBindings(BuildContext context) async {
    final razorpay = Razorpay();
    razorpay.clear();
    final _ = GoogleSignIn.instance;
    await Connectivity().checkConnectivity();
    await Geolocator.isLocationServiceEnabled();
    FlutterForegroundTask.initCommunicationPort();
  }
}

class _M0MapPreviewScreen extends StatelessWidget {
  const _M0MapPreviewScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: EnvConfig.hasMapboxToken
          ? MapWidget(styleUri: EnvConfig.mapboxStyleUrl)
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.offlineBanner),
              ),
            ),
    );
  }
}
