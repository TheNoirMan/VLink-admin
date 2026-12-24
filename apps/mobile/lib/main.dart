import 'dart:async';
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/router/app_router.dart';

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;
  void setDark(bool dark) => state = dark ? ThemeMode.dark : ThemeMode.light;
}

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final code = ui.PlatformDispatcher.instance.locale.languageCode;
    return code == 'ta' ? const Locale('ta') : const Locale('en');
  }

  void setLocale(Locale locale) {
    state = locale.languageCode == 'ta'
        ? const Locale('ta')
        : const Locale('en');
  }

  void toggle() {
    state = state.languageCode == 'en'
        ? const Locale('ta')
        : const Locale('en');
  }
}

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

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    await FirebaseMessaging.instance.getInitialMessage();
  } catch (_) {
    // Firebase plugin skipped when google-services resources are absent (e.g. dev).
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

class VLinkMobileApp extends ConsumerStatefulWidget {
  const VLinkMobileApp({super.key});

  @override
  ConsumerState<VLinkMobileApp> createState() => _VLinkMobileAppState();
}

class _VLinkMobileAppState extends ConsumerState<VLinkMobileApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(sessionControllerProvider.notifier).refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(mobileRouterProvider);

    return MaterialApp.router(
      title: 'VLink',
      debugShowCheckedModeBanner: false,
      theme: VLinkTheme.light(),
      darkTheme: VLinkTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: VLinkLocalizations.supportedLocales,
      localizationsDelegates: VLinkLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
