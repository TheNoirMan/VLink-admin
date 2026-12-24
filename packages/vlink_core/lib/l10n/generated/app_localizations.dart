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

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & continue'**
  String get saveAndContinue;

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

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Fast roadside assistance, wherever you break down'**
  String get welcomeHeadline;

  /// No description provided for @welcomeSubhead.
  ///
  /// In en, this message translates to:
  /// **'Verified nearby mechanics, transparent pricing, and live in-app tracking.'**
  String get welcomeSubhead;

  /// No description provided for @welcomePermLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location access'**
  String get welcomePermLocationTitle;

  /// No description provided for @welcomePermLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Used only to centre the map on your breakdown spot and match nearby mechanics.'**
  String get welcomePermLocationBody;

  /// No description provided for @welcomePermNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Job & quote updates'**
  String get welcomePermNotifTitle;

  /// No description provided for @welcomePermNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Instant alerts when a mechanic accepts, arrives, or sends a repair quote.'**
  String get welcomePermNotifBody;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeGetStarted;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to VLink'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your Google account for quick, passwordless access.'**
  String get signInSubtitle;

  /// No description provided for @signInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled. Tap below to try again.'**
  String get signInCancelled;

  /// No description provided for @signInMissingConfig.
  ///
  /// In en, this message translates to:
  /// **'App backend configuration is missing. Launch with --dart-define keys.'**
  String get signInMissingConfig;

  /// No description provided for @signInUseBrowserFallback.
  ///
  /// In en, this message translates to:
  /// **'Signing in with browser…'**
  String get signInUseBrowserFallback;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mechanics call this number after accepting your request.'**
  String get completeProfileSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get fullNameHint;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get fullNameRequired;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit Indian mobile number'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get phoneInvalid;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get emailLabel;

  /// No description provided for @accountBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account suspended'**
  String get accountBlockedTitle;

  /// No description provided for @accountBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Your VLink account is currently blocked. Please contact support for assistance.'**
  String get accountBlockedBody;

  /// No description provided for @adminMobileNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Use VLink Admin Web'**
  String get adminMobileNoticeTitle;

  /// No description provided for @adminMobileNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Admin accounts manage operations from the VLink Admin web panel.'**
  String get adminMobileNoticeBody;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @customerHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Request roadside help'**
  String get customerHomeTitle;

  /// No description provided for @customerHomeReady.
  ///
  /// In en, this message translates to:
  /// **'Signed in as customer. Vehicle & request flow arrives in M2.'**
  String get customerHomeReady;

  /// No description provided for @customerActiveJobFound.
  ///
  /// In en, this message translates to:
  /// **'Active job #{jobId} ({status})'**
  String customerActiveJobFound(String jobId, String status);

  /// No description provided for @customerOpenFeeWarning.
  ///
  /// In en, this message translates to:
  /// **'You have an open cancellation fee of {amount}.'**
  String customerOpenFeeWarning(String amount);

  /// No description provided for @mechanicPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress'**
  String get mechanicPendingTitle;

  /// No description provided for @mechanicPendingBody.
  ///
  /// In en, this message translates to:
  /// **'We are reviewing your mechanic documents. You will be notified once approved.'**
  String get mechanicPendingBody;

  /// No description provided for @mechanicRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your mechanic application was not approved. Please contact VLink support.'**
  String get mechanicRejectedBody;

  /// No description provided for @mechanicSuspendedBody.
  ///
  /// In en, this message translates to:
  /// **'Your mechanic account is temporarily suspended.'**
  String get mechanicSuspendedBody;

  /// No description provided for @mechanicHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mechanic console'**
  String get mechanicHomeTitle;

  /// No description provided for @mechanicHomeReady.
  ///
  /// In en, this message translates to:
  /// **'Approved mechanic shell ready. Rate card & online mode arrive in M3.'**
  String get mechanicHomeReady;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get refreshStatus;

  /// No description provided for @vehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'My vehicles'**
  String get vehiclesTitle;

  /// No description provided for @manageVehicles.
  ///
  /// In en, this message translates to:
  /// **'Manage vehicles'**
  String get manageVehicles;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get addVehicle;

  /// No description provided for @editVehicle.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get editVehicle;

  /// No description provided for @deleteVehicle.
  ///
  /// In en, this message translates to:
  /// **'Delete vehicle'**
  String get deleteVehicle;

  /// No description provided for @deleteVehicleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this vehicle from your account?'**
  String get deleteVehicleConfirm;

  /// No description provided for @vehicleTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicleTypeLabel;

  /// No description provided for @vehicleBike.
  ///
  /// In en, this message translates to:
  /// **'Two-wheeler'**
  String get vehicleBike;

  /// No description provided for @vehicleCar.
  ///
  /// In en, this message translates to:
  /// **'Four-wheeler'**
  String get vehicleCar;

  /// No description provided for @makeLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand / Make'**
  String get makeLabel;

  /// No description provided for @makeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Honda, Hyundai'**
  String get makeHint;

  /// No description provided for @modelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get modelLabel;

  /// No description provided for @modelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Activa, i20'**
  String get modelHint;

  /// No description provided for @regNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get regNumberLabel;

  /// No description provided for @regNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. TN09AB1234'**
  String get regNumberHint;

  /// No description provided for @noVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles added yet'**
  String get noVehiclesTitle;

  /// No description provided for @noVehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your bike or car so mechanics bring the right tools.'**
  String get noVehiclesSubtitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @getHelpNow.
  ///
  /// In en, this message translates to:
  /// **'Get help now'**
  String get getHelpNow;

  /// No description provided for @recenterMap.
  ///
  /// In en, this message translates to:
  /// **'Recentre map'**
  String get recenterMap;

  /// No description provided for @locationDisabledBanner.
  ///
  /// In en, this message translates to:
  /// **'Location off. Drag the map pin or search an address.'**
  String get locationDisabledBanner;

  /// No description provided for @requestHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Request roadside help'**
  String get requestHelpTitle;

  /// No description provided for @stepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepCounter(int current, int total);

  /// No description provided for @stepChooseVehicle.
  ///
  /// In en, this message translates to:
  /// **'Choose vehicle'**
  String get stepChooseVehicle;

  /// No description provided for @stepChooseService.
  ///
  /// In en, this message translates to:
  /// **'Choose service'**
  String get stepChooseService;

  /// No description provided for @stepConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm breakdown pin'**
  String get stepConfirmPin;

  /// No description provided for @stepReviewSend.
  ///
  /// In en, this message translates to:
  /// **'Review & send'**
  String get stepReviewSend;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @backStep.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backStep;

  /// No description provided for @usuallyRange.
  ///
  /// In en, this message translates to:
  /// **'Usually {min} – {max}'**
  String usuallyRange(String min, String max);

  /// No description provided for @quoteAfterInspection.
  ///
  /// In en, this message translates to:
  /// **'Quote after inspection'**
  String get quoteAfterInspection;

  /// No description provided for @searchAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Search street or landmark…'**
  String get searchAddressHint;

  /// No description provided for @selectedAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get selectedAddressLabel;

  /// No description provided for @fetchingAddress.
  ///
  /// In en, this message translates to:
  /// **'Finding address…'**
  String get fetchingAddress;

  /// No description provided for @landmarkNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Landmark / issue note (optional)'**
  String get landmarkNoteLabel;

  /// No description provided for @landmarkNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Parked near Toll Plaza, rear flat tyre'**
  String get landmarkNoteHint;

  /// No description provided for @addIssuePhoto.
  ///
  /// In en, this message translates to:
  /// **'Add issue photo (optional)'**
  String get addIssuePhoto;

  /// No description provided for @photoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get photoAttached;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'Image could not be compressed under 500 KB. Try another photo.'**
  String get photoTooLargeError;

  /// No description provided for @cancelFeeNotice.
  ///
  /// In en, this message translates to:
  /// **'Cancelling after the mechanic arrives costs about {amount} (based on distance). Cancelling before arrival is free.'**
  String cancelFeeNotice(String amount);

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @searchingTitle.
  ///
  /// In en, this message translates to:
  /// **'Finding a mechanic nearby'**
  String get searchingTitle;

  /// No description provided for @searchingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notifying online mechanics near your pin…'**
  String get searchingSubtitle;

  /// No description provided for @timeLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires in {mmSs}'**
  String timeLeftLabel(String mmSs);

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request (free)'**
  String get cancelRequest;

  /// No description provided for @confirmCancelSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel help request?'**
  String get confirmCancelSearchTitle;

  /// No description provided for @confirmCancelSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Cancelling while searching is completely free.'**
  String get confirmCancelSearchBody;

  /// No description provided for @confirmCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get confirmCancelAction;

  /// No description provided for @noMechanicAvailable.
  ///
  /// In en, this message translates to:
  /// **'No mechanic available right now'**
  String get noMechanicAvailable;

  /// No description provided for @noMechanicAvailableHint.
  ///
  /// In en, this message translates to:
  /// **'All nearby mechanics may be busy. You can try sending the request again.'**
  String get noMechanicAvailableHint;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @payFeeNow.
  ///
  /// In en, this message translates to:
  /// **'Pay pending fee'**
  String get payFeeNow;

  /// No description provided for @becomeMechanicTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a mechanic'**
  String get becomeMechanicTitle;

  /// No description provided for @becomeMechanicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register your workshop or mobile service to receive nearby breakdown jobs.'**
  String get becomeMechanicSubtitle;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop / service name'**
  String get shopNameLabel;

  /// No description provided for @experienceYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience (years)'**
  String get experienceYearsLabel;

  /// No description provided for @vehicleTypesServed.
  ///
  /// In en, this message translates to:
  /// **'Vehicles you service'**
  String get vehicleTypesServed;

  /// No description provided for @serviceRadiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Service radius ({km} km)'**
  String serviceRadiusLabel(int km);

  /// No description provided for @uploadDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification documents & photos'**
  String get uploadDocumentsTitle;

  /// No description provided for @idProofLabel.
  ///
  /// In en, this message translates to:
  /// **'ID proof'**
  String get idProofLabel;

  /// No description provided for @licenseProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Mechanic licence'**
  String get licenseProofLabel;

  /// No description provided for @shopProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop proof'**
  String get shopProofLabel;

  /// No description provided for @profilePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhotoLabel;

  /// No description provided for @shopPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop photo'**
  String get shopPhotoLabel;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get submitApplication;

  /// No description provided for @becomeMechanicWarning.
  ///
  /// In en, this message translates to:
  /// **'Applying switches this account to mechanic mode permanently. Accounts with customer job history cannot convert.'**
  String get becomeMechanicWarning;

  /// No description provided for @rateCardTitle.
  ///
  /// In en, this message translates to:
  /// **'My rate card'**
  String get rateCardTitle;

  /// No description provided for @rateCardMissingBanner.
  ///
  /// In en, this message translates to:
  /// **'Add prices to your rate card before going online so customers can book you.'**
  String get rateCardMissingBanner;

  /// No description provided for @offerThisService.
  ///
  /// In en, this message translates to:
  /// **'Offer this service'**
  String get offerThisService;

  /// No description provided for @allowedRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Allowed range: {min} – {max}'**
  String allowedRangeHint(String min, String max);

  /// No description provided for @rateCardSaved.
  ///
  /// In en, this message translates to:
  /// **'Rate card updated.'**
  String get rateCardSaved;

  /// No description provided for @goOnline.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get goOnline;

  /// No description provided for @goOffline.
  ///
  /// In en, this message translates to:
  /// **'Go offline'**
  String get goOffline;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online · Receiving requests'**
  String get onlineStatus;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineStatus;

  /// No description provided for @locationBackgroundExplainerTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep location active while online'**
  String get locationBackgroundExplainerTitle;

  /// No description provided for @locationBackgroundExplainerBody.
  ///
  /// In en, this message translates to:
  /// **'VLink uses a foreground service notification while you are online to send nearby job offers and verify pickup arrival.'**
  String get locationBackgroundExplainerBody;

  /// No description provided for @batteryOptHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep VLink running'**
  String get batteryOptHelpTitle;

  /// No description provided for @batteryOptHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Disable battery optimization for VLink in Android Settings so your GPS keeps updating while your screen is locked.'**
  String get batteryOptHelpBody;

  /// No description provided for @duesWarningBanner.
  ///
  /// In en, this message translates to:
  /// **'Balance owed ({amount}) is nearing the {limit} limit. Clear dues to keep receiving requests.'**
  String duesWarningBanner(String amount, String limit);

  /// No description provided for @incomingRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby requests'**
  String get incomingRequestsTitle;

  /// No description provided for @noIncomingRequests.
  ///
  /// In en, this message translates to:
  /// **'No nearby requests right now'**
  String get noIncomingRequests;

  /// No description provided for @distanceKmLabel.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String distanceKmLabel(String km);

  /// No description provided for @acceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptRequest;

  /// No description provided for @declineOffer.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineOffer;

  /// No description provided for @approxAreaNotice.
  ///
  /// In en, this message translates to:
  /// **'Exact pickup pin is shared after you accept.'**
  String get approxAreaNotice;

  /// No description provided for @mechanicFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Mechanic found'**
  String get mechanicFoundTitle;

  /// No description provided for @confirmMechanic.
  ///
  /// In en, this message translates to:
  /// **'Confirm mechanic'**
  String get confirmMechanic;

  /// No description provided for @cancelFree.
  ///
  /// In en, this message translates to:
  /// **'Cancel (free)'**
  String get cancelFree;

  /// No description provided for @newOnVlink.
  ///
  /// In en, this message translates to:
  /// **'New on VLink'**
  String get newOnVlink;

  /// No description provided for @experienceLabel.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs exp'**
  String experienceLabel(int years);

  /// No description provided for @waitingCustomerConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for customer to confirm'**
  String get waitingCustomerConfirmTitle;

  /// No description provided for @waitingCustomerConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Customer has about 60 seconds to confirm or cancel free.'**
  String get waitingCustomerConfirmBody;

  /// No description provided for @startNavigation.
  ///
  /// In en, this message translates to:
  /// **'Start navigation'**
  String get startNavigation;

  /// No description provided for @callUser.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callUser;

  /// No description provided for @messageUser.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageUser;

  /// No description provided for @etaMinutes.
  ///
  /// In en, this message translates to:
  /// **'{mins} min · {km} km'**
  String etaMinutes(int mins, String km);

  /// No description provided for @iveArrived.
  ///
  /// In en, this message translates to:
  /// **'I\'ve arrived'**
  String get iveArrived;

  /// No description provided for @moveWithinArrivalRange.
  ///
  /// In en, this message translates to:
  /// **'Move within {meters} m of pin ({dist} m away)'**
  String moveWithinArrivalRange(int meters, int dist);

  /// No description provided for @mechanicArrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your mechanic has arrived'**
  String get mechanicArrivedTitle;

  /// No description provided for @inspectingVehicleStatus.
  ///
  /// In en, this message translates to:
  /// **'Inspecting your vehicle to prepare a quote…'**
  String get inspectingVehicleStatus;

  /// No description provided for @cancelWithFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel after arrival?'**
  String get cancelWithFeeTitle;

  /// No description provided for @cancelWithFeeBody.
  ///
  /// In en, this message translates to:
  /// **'Cancelling now charges a distance convenience fee of about {amount}.'**
  String cancelWithFeeBody(String amount);

  /// No description provided for @mechanicCancelWarning.
  ///
  /// In en, this message translates to:
  /// **'Cancelling returns the job to other mechanics and increases your cancel counter.'**
  String get mechanicCancelWarning;

  /// No description provided for @reconnectingMechanic.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to mechanic location…'**
  String get reconnectingMechanic;

  /// No description provided for @startService.
  ///
  /// In en, this message translates to:
  /// **'Start service'**
  String get startService;

  /// No description provided for @startInspection.
  ///
  /// In en, this message translates to:
  /// **'Start inspection'**
  String get startInspection;

  /// No description provided for @quoteBuilderTitle.
  ///
  /// In en, this message translates to:
  /// **'Build inspection quote'**
  String get quoteBuilderTitle;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @itemKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get itemKindLabel;

  /// No description provided for @kindLabour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get kindLabour;

  /// No description provided for @kindPart.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get kindPart;

  /// No description provided for @kindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kindOther;

  /// No description provided for @itemDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get itemDescLabel;

  /// No description provided for @itemQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get itemQtyLabel;

  /// No description provided for @itemUnitPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit price (₹)'**
  String get itemUnitPriceLabel;

  /// No description provided for @sendQuote.
  ///
  /// In en, this message translates to:
  /// **'Send quote'**
  String get sendQuote;

  /// No description provided for @waitingQuoteApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for customer approval'**
  String get waitingQuoteApproval;

  /// No description provided for @reviewQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Review inspection quote'**
  String get reviewQuoteTitle;

  /// No description provided for @approveQuote.
  ///
  /// In en, this message translates to:
  /// **'Approve quote'**
  String get approveQuote;

  /// No description provided for @rejectQuote.
  ///
  /// In en, this message translates to:
  /// **'Reject quote'**
  String get rejectQuote;

  /// No description provided for @rejectQuoteFeeWarning.
  ///
  /// In en, this message translates to:
  /// **'Rejecting this quote cancels the job and charges a convenience fee of about {amount}.'**
  String rejectQuoteFeeWarning(String amount);

  /// No description provided for @workInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Work in progress'**
  String get workInProgressTitle;

  /// No description provided for @addExtraItems.
  ///
  /// In en, this message translates to:
  /// **'Add extra items'**
  String get addExtraItems;

  /// No description provided for @extraItemsNeedApproval.
  ///
  /// In en, this message translates to:
  /// **'Mechanic added extra items for approval'**
  String get extraItemsNeedApproval;

  /// No description provided for @approveExtraItems.
  ///
  /// In en, this message translates to:
  /// **'Approve extras'**
  String get approveExtraItems;

  /// No description provided for @declineExtraItems.
  ///
  /// In en, this message translates to:
  /// **'Decline extras'**
  String get declineExtraItems;

  /// No description provided for @completeJob.
  ///
  /// In en, this message translates to:
  /// **'Complete job'**
  String get completeJob;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @totalBillLabel.
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get totalBillLabel;

  /// No description provided for @payWithRazorpay.
  ///
  /// In en, this message translates to:
  /// **'Pay with UPI / Razorpay'**
  String get payWithRazorpay;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'I\'ll pay cash'**
  String get payCash;

  /// No description provided for @cashInstructionHint.
  ///
  /// In en, this message translates to:
  /// **'Hand the cash to your mechanic and wait for his confirmation.'**
  String get cashInstructionHint;

  /// No description provided for @confirmingPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment…'**
  String get confirmingPayment;

  /// No description provided for @paymentPendingWebhook.
  ///
  /// In en, this message translates to:
  /// **'Payment received; confirmation pending. You will be notified shortly.'**
  String get paymentPendingWebhook;

  /// No description provided for @awaitingCustomerPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting customer payment'**
  String get awaitingCustomerPayment;

  /// No description provided for @confirmCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get confirmCashReceived;

  /// No description provided for @cashReceivedAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash received (₹)'**
  String get cashReceivedAmountLabel;

  /// No description provided for @cashCommissionNotice.
  ///
  /// In en, this message translates to:
  /// **'VLink\'s commission will be deducted from your balance for cash jobs.'**
  String get cashCommissionNotice;

  /// No description provided for @cashCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm cash paid'**
  String get cashCheckTitle;

  /// No description provided for @didYouPayQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you pay {amount} in cash?'**
  String didYouPayQuestion(String amount);

  /// No description provided for @confirmCashAmount.
  ///
  /// In en, this message translates to:
  /// **'Confirm amount'**
  String get confirmCashAmount;

  /// No description provided for @jobSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Job completed & paid'**
  String get jobSummaryTitle;

  /// No description provided for @grossAmount.
  ///
  /// In en, this message translates to:
  /// **'Gross bill'**
  String get grossAmount;

  /// No description provided for @vlinkCommission.
  ///
  /// In en, this message translates to:
  /// **'VLink commission'**
  String get vlinkCommission;

  /// No description provided for @netEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net earnings'**
  String get netEarnings;

  /// No description provided for @unpaidFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending cancellation fee'**
  String get unpaidFeeTitle;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Job chat'**
  String get chatTitle;

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get typeMessageHint;

  /// No description provided for @chatReadOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Chat is closed for completed or ended jobs.'**
  String get chatReadOnlyNotice;

  /// No description provided for @leaveReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your mechanic'**
  String get leaveReviewTitle;

  /// No description provided for @ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Tap a star to rate'**
  String get ratingLabel;

  /// No description provided for @commentOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Review comment (optional)'**
  String get commentOptionalLabel;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get submitReview;

  /// No description provided for @skipReview.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipReview;

  /// No description provided for @replyToReview.
  ///
  /// In en, this message translates to:
  /// **'Reply to review'**
  String get replyToReview;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReply;

  /// No description provided for @reportReview.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportReview;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings & payouts'**
  String get earningsTitle;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get currentBalance;

  /// No description provided for @balancePayableHint.
  ///
  /// In en, this message translates to:
  /// **'Positive balance is payable to your UPI ID.'**
  String get balancePayableHint;

  /// No description provided for @balanceOwedHint.
  ///
  /// In en, this message translates to:
  /// **'Negative balance is commission owed to VLink from cash jobs.'**
  String get balanceOwedHint;

  /// No description provided for @ledgerTitle.
  ///
  /// In en, this message translates to:
  /// **'Ledger entries'**
  String get ledgerTitle;

  /// No description provided for @payoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payout history'**
  String get payoutsTitle;

  /// No description provided for @payoutUpiLabel.
  ///
  /// In en, this message translates to:
  /// **'Payout UPI ID'**
  String get payoutUpiLabel;

  /// No description provided for @saveUpi.
  ///
  /// In en, this message translates to:
  /// **'Save UPI ID'**
  String get saveUpi;

  /// No description provided for @reviewsTab.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTab;

  /// No description provided for @jobDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Job details'**
  String get jobDetailTitle;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Request account deletion? Financial records remain archived for tax compliance.'**
  String get deleteAccountConfirm;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsOfService;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminMechanics.
  ///
  /// In en, this message translates to:
  /// **'Mechanics'**
  String get adminMechanics;

  /// No description provided for @adminCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get adminCustomers;

  /// No description provided for @adminLiveJobs.
  ///
  /// In en, this message translates to:
  /// **'Live jobs'**
  String get adminLiveJobs;

  /// No description provided for @adminServices.
  ///
  /// In en, this message translates to:
  /// **'Services & bands'**
  String get adminServices;

  /// No description provided for @adminSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get adminSettings;

  /// No description provided for @adminFlags.
  ///
  /// In en, this message translates to:
  /// **'Payment flags'**
  String get adminFlags;

  /// No description provided for @adminFees.
  ///
  /// In en, this message translates to:
  /// **'Customer fees'**
  String get adminFees;

  /// No description provided for @adminPayouts.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get adminPayouts;

  /// No description provided for @adminLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get adminLedger;

  /// No description provided for @adminReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get adminReviews;

  /// No description provided for @adminAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get adminAuditLog;

  /// No description provided for @approveAction.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveAction;

  /// No description provided for @rejectAction.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectAction;

  /// No description provided for @suspendAction.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspendAction;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockUser;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblockUser;

  /// No description provided for @waiveFee.
  ///
  /// In en, this message translates to:
  /// **'Waive fee'**
  String get waiveFee;

  /// No description provided for @resolveFlag.
  ///
  /// In en, this message translates to:
  /// **'Resolve flag'**
  String get resolveFlag;

  /// No description provided for @createPayout.
  ///
  /// In en, this message translates to:
  /// **'Create payout'**
  String get createPayout;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get markPaid;

  /// No description provided for @failPayout.
  ///
  /// In en, this message translates to:
  /// **'Mark failed'**
  String get failPayout;

  /// No description provided for @addAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Add adjustment'**
  String get addAdjustment;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @placeholderWarning.
  ///
  /// In en, this message translates to:
  /// **'Placeholder value — verify before production launch.'**
  String get placeholderWarning;

  /// No description provided for @errNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errNotAuthenticated;

  /// No description provided for @errCustomersOnlyOrBlocked.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t available for your account.'**
  String get errCustomersOnlyOrBlocked;

  /// No description provided for @errBadLocation.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read your location. Move the pin and try again.'**
  String get errBadLocation;

  /// No description provided for @errVehicleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Please choose one of your vehicles.'**
  String get errVehicleNotFound;

  /// No description provided for @errServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This service isn\'t available right now.'**
  String get errServiceUnavailable;

  /// No description provided for @errUnpaidCancellationFee.
  ///
  /// In en, this message translates to:
  /// **'You have an unpaid cancellation fee. Please pay it to request help.'**
  String get errUnpaidCancellationFee;

  /// No description provided for @errTooManyCancellations.
  ///
  /// In en, this message translates to:
  /// **'You\'ve cancelled several requests today. Please try again later.'**
  String get errTooManyCancellations;

  /// No description provided for @errActiveJobExists.
  ///
  /// In en, this message translates to:
  /// **'You already have an active request.'**
  String get errActiveJobExists;

  /// No description provided for @errNotApprovedMechanic.
  ///
  /// In en, this message translates to:
  /// **'Your mechanic account isn\'t approved yet.'**
  String get errNotApprovedMechanic;

  /// No description provided for @errMechanicOffline.
  ///
  /// In en, this message translates to:
  /// **'Go online to accept requests.'**
  String get errMechanicOffline;

  /// No description provided for @errLocationStale.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get a fresh location. Check that GPS is on and try again.'**
  String get errLocationStale;

  /// No description provided for @errDuesLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You owe VLink more than the allowed amount. Clear your dues to receive new requests.'**
  String get errDuesLimitReached;

  /// No description provided for @errNoValidOffer.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get errNoValidOffer;

  /// No description provided for @errJobAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'Another mechanic got this job.'**
  String get errJobAlreadyTaken;

  /// No description provided for @errAlreadyOnJob.
  ///
  /// In en, this message translates to:
  /// **'Finish your current job first.'**
  String get errAlreadyOnJob;

  /// No description provided for @errRateCardMissing.
  ///
  /// In en, this message translates to:
  /// **'Add your price for this service in Rates.'**
  String get errRateCardMissing;

  /// No description provided for @errCannotConfirm.
  ///
  /// In en, this message translates to:
  /// **'This request can\'t be confirmed anymore.'**
  String get errCannotConfirm;

  /// No description provided for @errConfirmWindowActiveOrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please wait for the customer to confirm.'**
  String get errConfirmWindowActiveOrInvalid;

  /// No description provided for @errInvalidState.
  ///
  /// In en, this message translates to:
  /// **'This step isn\'t available right now. Pull to refresh.'**
  String get errInvalidState;

  /// No description provided for @errNotAtPickup.
  ///
  /// In en, this message translates to:
  /// **'You\'re not close enough to the customer\'s location yet.'**
  String get errNotAtPickup;

  /// No description provided for @errInvalidItems.
  ///
  /// In en, this message translates to:
  /// **'Check the items: each needs a description and a price.'**
  String get errInvalidItems;

  /// No description provided for @errPendingItems.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the customer to decide on the extra items.'**
  String get errPendingItems;

  /// No description provided for @errNothingToBill.
  ///
  /// In en, this message translates to:
  /// **'Add at least one approved item before completing.'**
  String get errNothingToBill;

  /// No description provided for @errCannotCancelNow.
  ///
  /// In en, this message translates to:
  /// **'This job can\'t be cancelled now. Please contact support.'**
  String get errCannotCancelNow;

  /// No description provided for @errNotYourJob.
  ///
  /// In en, this message translates to:
  /// **'This job isn\'t yours.'**
  String get errNotYourJob;

  /// No description provided for @errJobNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this job.'**
  String get errJobNotFound;

  /// No description provided for @errNotAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'This job isn\'t waiting for payment.'**
  String get errNotAwaitingPayment;

  /// No description provided for @errAlreadyDeclared.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already confirmed this payment.'**
  String get errAlreadyDeclared;

  /// No description provided for @errDeclarationWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'The time to confirm this payment has passed.'**
  String get errDeclarationWindowClosed;

  /// No description provided for @errJobNotReviewable.
  ///
  /// In en, this message translates to:
  /// **'You can review a job after it is paid.'**
  String get errJobNotReviewable;

  /// No description provided for @errAlreadyReviewed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already reviewed this job.'**
  String get errAlreadyReviewed;

  /// No description provided for @errAlreadyHasRole.
  ///
  /// In en, this message translates to:
  /// **'This account is already set up.'**
  String get errAlreadyHasRole;

  /// No description provided for @errAccountHasCustomerJobs.
  ///
  /// In en, this message translates to:
  /// **'This account has customer history, so it can\'t become a mechanic account.'**
  String get errAccountHasCustomerJobs;

  /// No description provided for @errPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a price.'**
  String get errPriceRequired;

  /// No description provided for @errPriceBandNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This service doesn\'t have a price range yet.'**
  String get errPriceBandNotConfigured;

  /// No description provided for @errPriceOutOfBand.
  ///
  /// In en, this message translates to:
  /// **'Price must be inside the allowed range{range}.'**
  String errPriceOutOfBand(String range);

  /// No description provided for @errAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get errAdminOnly;

  /// No description provided for @errMechanicNotFound.
  ///
  /// In en, this message translates to:
  /// **'Mechanic not found.'**
  String get errMechanicNotFound;

  /// No description provided for @errNothingToPay.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to pay out for this mechanic.'**
  String get errNothingToPay;

  /// No description provided for @errReferenceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the payment reference.'**
  String get errReferenceRequired;

  /// No description provided for @errNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add a note.'**
  String get errNoteRequired;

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
