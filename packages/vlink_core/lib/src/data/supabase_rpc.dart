import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/src/errors/app_error.dart';

/// Calls a Supabase RPC and wraps the result in a typed [Result].
///
/// Unknown backend errors can optionally be forwarded via [onUnknownError]
/// (for Sentry reporting in the host app).
Future<Result<T>> callRpc<T>(
  SupabaseClient client,
  String functionName, {
  Map<String, dynamic>? params,
  required T Function(dynamic data) parse,
  void Function(Object error, StackTrace stack)? onUnknownError,
}) async {
  try {
    final data = await client.rpc<dynamic>(functionName, params: params);
    return Ok(parse(data));
  } catch (error, stack) {
    final appError = AppError.fromException(error);
    if (!appError.isKnownBackendCode) {
      onUnknownError?.call(error, stack);
    }
    return Err(appError);
  }
}
