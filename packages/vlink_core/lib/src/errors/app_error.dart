import 'package:supabase_flutter/supabase_flutter.dart';

/// Application error wrapping a backend error code and technical detail.
class AppError implements Exception {
  const AppError({required this.code, this.detail});

  final String code;
  final String? detail;

  bool get isKnownBackendCode => knownBackendCodes.contains(code);

  static const Set<String> knownBackendCodes = {
    'job_already_taken',
    'active_job_exists',
    'unpaid_cancellation_fee',
    'too_many_cancellations',
    'service_unavailable',
    'unauthorized',
    'network_error',
    'unknown',
  };

  /// Converts a Supabase / network exception into a typed [AppError].
  factory AppError.fromException(Object error) {
    if (error is AppError) return error;
    if (error is PostgrestException) {
      final raw = error.message.trim();
      if (knownBackendCodes.contains(raw)) {
        return AppError(code: raw, detail: error.details?.toString());
      }
      return AppError(code: raw.isNotEmpty ? raw : 'unknown', detail: error.hint);
    }
    if (error is AuthException) {
      return AppError(code: 'unauthorized', detail: error.message);
    }
    return AppError(code: 'unknown', detail: error.toString());
  }

  @override
  String toString() => 'AppError(code: $code, detail: $detail)';
}

/// Discriminated union for async repository and RPC calls.
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T data) ok,
    required R Function(AppError error) err,
  }) => switch (this) {
    Ok<T>(:final data) => ok(data),
    Err<T>(:final error) => err(error),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.data);
  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.error);
  final AppError error;
}
