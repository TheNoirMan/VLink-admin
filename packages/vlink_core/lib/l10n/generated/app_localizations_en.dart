// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class VLinkLocalizationsEn extends VLinkLocalizations {
  VLinkLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'VLink';

  @override
  String get adminTitle => 'VLink Admin';

  @override
  String get tagline => 'Roadside help & vehicle service';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signOut => 'Sign out';

  @override
  String get mapPreview => 'Map preview';

  @override
  String envLabel(String env) {
    return 'Environment: $env';
  }

  @override
  String get offlineBanner => 'You are offline. Some actions are unavailable.';

  @override
  String get errJobAlreadyTaken =>
      'Another mechanic just accepted this request.';

  @override
  String get errActiveJobExists =>
      'You already have an active job in progress.';

  @override
  String get errUnpaidFee =>
      'Please clear your pending cancellation fee first.';

  @override
  String get errTooManyCancellations =>
      'Too many recent cancellations. Please try again later.';

  @override
  String get errServiceUnavailable => 'This service is currently unavailable.';

  @override
  String get errUnauthorized => 'Please sign in again to continue.';

  @override
  String get errNetwork => 'Network error. Please check your connection.';

  @override
  String get errUnknown => 'Something went wrong. Please try again.';
}
