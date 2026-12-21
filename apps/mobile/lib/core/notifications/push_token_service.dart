import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Manages registration and cleanup of the device's FCM token in `device_tokens`.
class PushTokenService {
  StreamSubscription<String>? _refreshSub;

  String? _currentToken;

  Future<void> syncTokenForUser(SupabaseClient client, String userId) async {
    if (Firebase.apps.isEmpty) return;
    try {
      // Backend push delivery uses classic FCM registration tokens rather than FID.
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        await _upsertToken(client, userId, token);
      }
      await _refreshSub?.cancel();
      // ignore: deprecated_member_use
      _refreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((next) {
        _currentToken = next;
        unawaited(_upsertToken(client, userId, next));
      });
    } catch (_) {
      // Non-fatal in M1; M7 wires notification permissions & tap routing.
    }
  }

  Future<void> _upsertToken(
    SupabaseClient client,
    String userId,
    String token,
  ) async {
    await client.from('device_tokens').upsert({
      'user_id': userId,
      'token': token,
      'platform': Platform.isIOS ? 'ios' : 'android',
      'last_seen_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'token');
  }

  Future<void> removeCurrentToken(SupabaseClient client) async {
    await _refreshSub?.cancel();
    _refreshSub = null;
    if (Firebase.apps.isEmpty) return;
    try {
      // ignore: deprecated_member_use
      final token =
          _currentToken ?? await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await client.from('device_tokens').delete().eq('token', token);
      }
      _currentToken = null;
    } catch (_) {
      // Ignore cleanup errors if offline during sign-out.
    }
  }
}
