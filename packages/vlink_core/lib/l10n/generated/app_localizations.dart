import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of VLinkLocalizations
/// returned by `VLinkLocalizations.of(context)`.
///
/// Applications need to include `VLinkLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: VLinkLocalizations.localizationsDelegates,
///   supportedLocales: VLinkLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the VLinkLocalizations.supportedLocales
/// property.
abstract class VLinkLocalizations {
  VLinkLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static VLinkLocalizations of(BuildContext context) {
    return Localizations.of<VLinkLocalizations>(context, VLinkLocalizations)!;
  }

  static const LocalizationsDelegate<VLinkLocalizations> delegate =
      _VLinkLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'VLink'**
  String get appTitle;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'VLink Admin'**
  String get adminTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Roadside help & vehicle service'**
  String get tagline;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @mapPreview.
  ///
  /// In en, this message translates to:
  /// **'Map preview'**
  String get mapPreview;

  /// No description provided for @envLabel.
  ///
  /// In en, this message translates to:
  /// **'Environment: {env}'**
  String envLabel(String env);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Some actions are unavailable.'**
  String get offlineBanner;

  /// No description provided for @errJobAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'Another mechanic just accepted this request.'**
  String get errJobAlreadyTaken;

  /// No description provided for @errActiveJobExists.
  ///
  /// In en, this message translates to:
  /// **'You already have an active job in progress.'**
  String get errActiveJobExists;

  /// No description provided for @errUnpaidFee.
  ///
  /// In en, this message translates to:
  /// **'Please clear your pending cancellation fee first.'**
  String get errUnpaidFee;

  /// No description provided for @errTooManyCancellations.
  ///
  /// In en, this message translates to:
  /// **'Too many recent cancellations. Please try again later.'**
  String get errTooManyCancellations;

  /// No description provided for @errServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This service is currently unavailable.'**
  String get errServiceUnavailable;

  /// No description provided for @errUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get errUnauthorized;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get errNetwork;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errUnknown;
}

class _VLinkLocalizationsDelegate
    extends LocalizationsDelegate<VLinkLocalizations> {
  const _VLinkLocalizationsDelegate();

  @override
  Future<VLinkLocalizations> load(Locale locale) {
    return SynchronousFuture<VLinkLocalizations>(
      lookupVLinkLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_VLinkLocalizationsDelegate old) => false;
}

VLinkLocalizations lookupVLinkLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return VLinkLocalizationsEn();
    case 'ta':
      return VLinkLocalizationsTa();
  }

  throw FlutterError(
    'VLinkLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
