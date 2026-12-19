import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

/// Provides the initialized [SupabaseClient], or `null` in unconfigured widget tests.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!EnvConfig.hasSupabaseConfig) return null;
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
});

/// Emits `true` when the device currently appears offline.
final isOfflineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  final initial = await connectivity.checkConnectivity();
  yield initial.every((r) => r == ConnectivityResult.none);
  await for (final results in connectivity.onConnectivityChanged) {
    yield results.every((r) => r == ConnectivityResult.none);
  }
});
