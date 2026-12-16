// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class VLinkLocalizationsTa extends VLinkLocalizations {
  VLinkLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'VLink';

  @override
  String get adminTitle => 'VLink நிர்வாகம்';

  @override
  String get tagline => 'சாலையோர உதவி & வாகன சேவை';

  @override
  String get loading => 'ஏற்றுகிறது…';

  @override
  String get retry => 'மீண்டும் முயற்சி';

  @override
  String get signInWithGoogle => 'Google மூலம் தொடரவும்';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get mapPreview => 'வரைபட முன்னோட்டம்';

  @override
  String envLabel(String env) {
    return 'சூழல்: $env';
  }

  @override
  String get offlineBanner => 'இணைய இணைப்பு இல்லை. சில செயல்கள் இயங்காது.';

  @override
  String get errJobAlreadyTaken =>
      'வேறு மெக்கானிக் இந்த கோரிக்கையை ஏற்றுக்கொண்டார்.';

  @override
  String get errActiveJobExists =>
      'உங்களுக்கு ஏற்கனவே ஒரு செயலில் உள்ள சேவை உள்ளது.';

  @override
  String get errUnpaidFee =>
      'முதலில் நிலுவையில் உள்ள ரத்து கட்டணத்தைச் செலுத்தவும்.';

  @override
  String get errTooManyCancellations =>
      'சமீபத்தில் அதிக முறை ரத்து செய்யப்பட்டுள்ளது. சிறிது நேரம் கழித்து முயற்சிக்கவும்.';

  @override
  String get errServiceUnavailable => 'இந்த சேவை தற்போது கிடைக்கவில்லை.';

  @override
  String get errUnauthorized => 'தொடர மீண்டும் உள்நுழையவும்.';

  @override
  String get errNetwork => 'இணையப் பிழை. இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get errUnknown => 'ஏதோ தவறு ஏற்பட்டது. மீண்டும் முயற்சிக்கவும்.';
}
