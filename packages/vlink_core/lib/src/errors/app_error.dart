import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Application error wrapping a backend error code and technical detail.
class AppError implements Exception {
  const AppError({required this.code, this.detail, this.extra});

  final String code;
  final String? detail;
  final String? extra;

  bool get isKnownBackendCode => knownBackendCodes.contains(code);

  static const Set<String> knownBackendCodes = {
    'not_authenticated',
    'customers_only_or_blocked',
    'bad_location',
    'vehicle_not_found',
    'service_unavailable',
    'unpaid_cancellation_fee',
    'too_many_cancellations',
    'active_job_exists',
    'not_approved_mechanic',
    'mechanic_offline',
    'location_stale',
    'dues_limit_reached',
    'no_valid_offer',
    'job_already_taken',
    'already_on_job',
    'rate_card_missing',
    'cannot_confirm',
    'confirm_window_active_or_invalid',
    'invalid_state',
    'not_at_pickup',
    'invalid_items',
    'pending_items',
    'nothing_to_bill',
    'cannot_cancel_now',
    'not_your_job',
    'job_not_found',
    'not_awaiting_payment',
    'already_declared',
    'declaration_window_closed',
    'job_not_reviewable',
    'already_reviewed',
    'already_has_role',
    'account_has_customer_jobs',
    'price_required',
    'price_band_not_configured',
    'price_out_of_band',
    'admin_only',
    'mechanic_not_found',
    'nothing_to_pay',
    'reference_required',
    'note_required',
    'unauthorized',
    'network_error',
    'unknown',
  };

  /// Converts a Supabase / network exception into a typed [AppError].
  factory AppError.fromException(Object error) {
    if (error is AppError) return error;
    if (error is SocketException) {
      return AppError(code: 'network_error', detail: error.message);
    }
    if (error is PostgrestException) {
      final raw = error.message.trim();
      if (raw.startsWith('price_out_of_band')) {
        final rangeSuffix = raw.substring('price_out_of_band'.length).trim();
        return AppError(
          code: 'price_out_of_band',
          detail: error.details?.toString(),
          extra: rangeSuffix.isEmpty ? null : ' $rangeSuffix',
        );
      }
      if (knownBackendCodes.contains(raw)) {
        return AppError(code: raw, detail: error.details?.toString());
      }
      return AppError(
        code: raw.isNotEmpty ? raw : 'unknown',
        detail: error.hint,
      );
    }
    if (error is AuthException) {
      return AppError(code: 'not_authenticated', detail: error.message);
    }
    return AppError(code: 'unknown', detail: error.toString());
  }

  @override
  String toString() => 'AppError(code: $code, extra: $extra, detail: $detail)';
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
