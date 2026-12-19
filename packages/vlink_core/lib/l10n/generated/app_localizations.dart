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
