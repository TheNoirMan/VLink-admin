import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const _AdminHomeScreen(),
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
      supportedLocales: VLinkLocalizations.supportedLocales,
      localizationsDelegates: VLinkLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}

class _AdminHomeScreen extends StatelessWidget {
  const _AdminHomeScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(
              label: l10n.envLabel(EnvConfig.env),
              icon: Icons.admin_panel_settings_outlined,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.tagline,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const PriceText(4500),
          ],
        ),
      ),
    );
  }
}
