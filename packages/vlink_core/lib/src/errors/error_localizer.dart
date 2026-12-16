import 'package:vlink_core/l10n/generated/app_localizations.dart';
import 'package:vlink_core/src/errors/app_error.dart';

/// Maps an [AppError] to a user-facing localized message.
String localizeAppError(AppError error, VLinkLocalizations l10n) {
  return switch (error.code) {
    'job_already_taken' => l10n.errJobAlreadyTaken,
    'active_job_exists' => l10n.errActiveJobExists,
    'unpaid_cancellation_fee' => l10n.errUnpaidFee,
    'too_many_cancellations' => l10n.errTooManyCancellations,
    'service_unavailable' => l10n.errServiceUnavailable,
    'unauthorized' => l10n.errUnauthorized,
    'network_error' => l10n.errNetwork,
    _ => l10n.errUnknown,
  };
}
