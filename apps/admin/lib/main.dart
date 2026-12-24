import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

import 'admin_dashboard.dart';
import 'admin_records.dart';
import 'admin_finance.dart';
import 'admin_audit.dart';
import 'admin_login.dart';
import 'admin_services.dart';
import 'admin_settings.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    redirect: (_, state) {
      final signedIn = Supabase.instance.client.auth.currentSession != null;
      if (!signedIn && state.matchedLocation != '/login') return '/login';
      if (signedIn && state.matchedLocation == '/login') return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const AdminLogin()),
      GoRoute(path: '/', builder: (context, state) => const AdminDashboard()),
      GoRoute(path: '/records', builder: (_, _) => const AdminRecords()),
      GoRoute(path: '/finance', builder: (_, _) => const AdminFinance()),
      GoRoute(path: '/audit', builder: (_, _) => const AdminAudit()),
      GoRoute(path: '/services', builder: (_, _) => const AdminServices()),
      GoRoute(path: '/settings', builder: (_, _) => const AdminSettings()),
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

  if (EnvConfig.hasSentryDsn) {
    await SentryFlutter.init(
      (options) => options.dsn = EnvConfig.sentryDsn,
      appRunner: () => runApp(const ProviderScope(child: VLinkAdminApp())),
    );
  } else {
    runApp(const ProviderScope(child: VLinkAdminApp()));
  }
}

class VLinkAdminApp extends ConsumerWidget {
  const VLinkAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminRouterProvider);

    return MaterialApp.router(
      title: 'VLink Admin',
      debugShowCheckedModeBanner: false,
      theme: VLinkTheme.light(),
      darkTheme: VLinkTheme.dark(),
      themeMode: ThemeMode.system,
      supportedLocales: VLinkLocalizations.supportedLocales,
      localizationsDelegates: VLinkLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
