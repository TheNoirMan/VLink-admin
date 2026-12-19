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
  String get cancel => 'Cancel';

  @override
  String get saveAndContinue => 'Save & continue';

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
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get welcomeHeadline =>
      'Fast roadside assistance, wherever you break down';

  @override
  String get welcomeSubhead =>
      'Verified nearby mechanics, transparent pricing, and live in-app tracking.';

  @override
  String get welcomePermLocationTitle => 'Location access';

  @override
  String get welcomePermLocationBody =>
      'Used only to centre the map on your breakdown spot and match nearby mechanics.';

  @override
  String get welcomePermNotifTitle => 'Job & quote updates';

  @override
  String get welcomePermNotifBody =>
      'Instant alerts when a mechanic accepts, arrives, or sends a repair quote.';

  @override
  String get welcomeGetStarted => 'Get started';

  @override
  String get signInTitle => 'Sign in to VLink';

  @override
  String get signInSubtitle =>
      'Use your Google account for quick, passwordless access.';

  @override
  String get signInCancelled =>
      'Sign-in was cancelled. Tap below to try again.';

  @override
  String get signInMissingConfig =>
      'App backend configuration is missing. Launch with --dart-define keys.';

  @override
  String get signInUseBrowserFallback => 'Signing in with browser…';

  @override
  String get completeProfileTitle => 'Complete your profile';

  @override
  String get completeProfileSubtitle =>
      'Mechanics call this number after accepting your request.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your name';

  @override
  String get fullNameRequired => 'Please enter your full name.';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '10-digit Indian mobile number';

  @override
  String get phoneInvalid => 'Enter a valid 10-digit mobile number.';

  @override
  String get emailLabel => 'Google account';

  @override
  String get accountBlockedTitle => 'Account suspended';

  @override
  String get accountBlockedBody =>
      'Your VLink account is currently blocked. Please contact support for assistance.';

  @override
  String get adminMobileNoticeTitle => 'Use VLink Admin Web';

  @override
  String get adminMobileNoticeBody =>
      'Admin accounts manage operations from the VLink Admin web panel.';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navProfile => 'Profile';

  @override
  String get customerHomeTitle => 'Request roadside help';

  @override
  String get customerHomeReady =>
      'Signed in as customer. Vehicle & request flow arrives in M2.';

  @override
  String customerActiveJobFound(String jobId, String status) {
    return 'Active job #$jobId ($status)';
  }

  @override
  String customerOpenFeeWarning(String amount) {
    return 'You have an open cancellation fee of $amount.';
  }

  @override
  String get mechanicPendingTitle => 'Verification in progress';

  @override
  String get mechanicPendingBody =>
      'We are reviewing your mechanic documents. You will be notified once approved.';

  @override
  String get mechanicRejectedBody =>
      'Your mechanic application was not approved. Please contact VLink support.';

  @override
  String get mechanicSuspendedBody =>
      'Your mechanic account is temporarily suspended.';

  @override
  String get mechanicHomeTitle => 'Mechanic console';

  @override
  String get mechanicHomeReady =>
      'Approved mechanic shell ready. Rate card & online mode arrive in M3.';

  @override
  String get refreshStatus => 'Refresh status';

  @override
  String get vehiclesTitle => 'My vehicles';

  @override
  String get manageVehicles => 'Manage vehicles';

  @override
  String get addVehicle => 'Add vehicle';

  @override
  String get editVehicle => 'Edit vehicle';

  @override
  String get deleteVehicle => 'Delete vehicle';

  @override
  String get deleteVehicleConfirm => 'Remove this vehicle from your account?';

  @override
  String get vehicleTypeLabel => 'Vehicle type';

  @override
  String get vehicleBike => 'Two-wheeler';

  @override
  String get vehicleCar => 'Four-wheeler';

  @override
  String get makeLabel => 'Brand / Make';

  @override
  String get makeHint => 'e.g. Honda, Hyundai';

  @override
  String get modelLabel => 'Model';

  @override
  String get modelHint => 'e.g. Activa, i20';

  @override
  String get regNumberLabel => 'Registration number';

  @override
  String get regNumberHint => 'e.g. TN09AB1234';

  @override
  String get noVehiclesTitle => 'No vehicles added yet';

  @override
  String get noVehiclesSubtitle =>
      'Add your bike or car so mechanics bring the right tools.';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get getHelpNow => 'Get help now';

  @override
  String get recenterMap => 'Recentre map';

  @override
  String get locationDisabledBanner =>
      'Location off. Drag the map pin or search an address.';

  @override
  String get requestHelpTitle => 'Request roadside help';

  @override
  String stepCounter(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get stepChooseVehicle => 'Choose vehicle';

  @override
  String get stepChooseService => 'Choose service';

  @override
  String get stepConfirmPin => 'Confirm breakdown pin';

  @override
  String get stepReviewSend => 'Review & send';

  @override
  String get nextStep => 'Next';

  @override
  String get backStep => 'Back';

  @override
  String usuallyRange(String min, String max) {
    return 'Usually $min – $max';
  }

  @override
  String get quoteAfterInspection => 'Quote after inspection';

  @override
  String get searchAddressHint => 'Search street or landmark…';

  @override
  String get selectedAddressLabel => 'Pickup location';

  @override
  String get fetchingAddress => 'Finding address…';

  @override
  String get landmarkNoteLabel => 'Landmark / issue note (optional)';

  @override
  String get landmarkNoteHint => 'e.g. Parked near Toll Plaza, rear flat tyre';

  @override
  String get addIssuePhoto => 'Add issue photo (optional)';

  @override
  String get photoAttached => 'Photo attached';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoTooLargeError =>
      'Image could not be compressed under 500 KB. Try another photo.';

  @override
  String cancelFeeNotice(String amount) {
    return 'Cancelling after the mechanic arrives costs about $amount (based on distance). Cancelling before arrival is free.';
  }

  @override
  String get sendRequest => 'Send request';

  @override
  String get searchingTitle => 'Finding a mechanic nearby';

  @override
  String get searchingSubtitle => 'Notifying online mechanics near your pin…';

  @override
  String timeLeftLabel(String mmSs) {
    return 'Expires in $mmSs';
  }

  @override
  String get cancelRequest => 'Cancel request (free)';

  @override
  String get confirmCancelSearchTitle => 'Cancel help request?';

  @override
  String get confirmCancelSearchBody =>
      'Cancelling while searching is completely free.';

  @override
  String get confirmCancelAction => 'Yes, cancel';

  @override
  String get noMechanicAvailable => 'No mechanic available right now';

  @override
  String get noMechanicAvailableHint =>
      'All nearby mechanics may be busy. You can try sending the request again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get payFeeNow => 'Pay pending fee';

  @override
  String get errNotAuthenticated => 'Please sign in again.';

  @override
  String get errCustomersOnlyOrBlocked =>
      'This action isn\'t available for your account.';

  @override
  String get errBadLocation =>
      'We couldn\'t read your location. Move the pin and try again.';

  @override
  String get errVehicleNotFound => 'Please choose one of your vehicles.';

  @override
  String get errServiceUnavailable =>
      'This service isn\'t available right now.';

  @override
  String get errUnpaidCancellationFee =>
      'You have an unpaid cancellation fee. Please pay it to request help.';

  @override
  String get errTooManyCancellations =>
      'You\'ve cancelled several requests today. Please try again later.';

  @override
  String get errActiveJobExists => 'You already have an active request.';

  @override
  String get errNotApprovedMechanic =>
      'Your mechanic account isn\'t approved yet.';

  @override
  String get errMechanicOffline => 'Go online to accept requests.';

  @override
  String get errLocationStale =>
      'We couldn\'t get a fresh location. Check that GPS is on and try again.';

  @override
  String get errDuesLimitReached =>
      'You owe VLink more than the allowed amount. Clear your dues to receive new requests.';

  @override
  String get errNoValidOffer => 'This request is no longer available.';

  @override
  String get errJobAlreadyTaken => 'Another mechanic got this job.';

  @override
  String get errAlreadyOnJob => 'Finish your current job first.';

  @override
  String get errRateCardMissing => 'Add your price for this service in Rates.';

  @override
  String get errCannotConfirm => 'This request can\'t be confirmed anymore.';

  @override
  String get errConfirmWindowActiveOrInvalid =>
      'Please wait for the customer to confirm.';

  @override
  String get errInvalidState =>
      'This step isn\'t available right now. Pull to refresh.';

  @override
  String get errNotAtPickup =>
      'You\'re not close enough to the customer\'s location yet.';

  @override
  String get errInvalidItems =>
      'Check the items: each needs a description and a price.';

  @override
  String get errPendingItems =>
      'Waiting for the customer to decide on the extra items.';

  @override
  String get errNothingToBill =>
      'Add at least one approved item before completing.';

  @override
  String get errCannotCancelNow =>
      'This job can\'t be cancelled now. Please contact support.';

  @override
  String get errNotYourJob => 'This job isn\'t yours.';

  @override
  String get errJobNotFound => 'We couldn\'t find this job.';

  @override
  String get errNotAwaitingPayment => 'This job isn\'t waiting for payment.';

  @override
  String get errAlreadyDeclared => 'You\'ve already confirmed this payment.';

  @override
  String get errDeclarationWindowClosed =>
      'The time to confirm this payment has passed.';

  @override
  String get errJobNotReviewable => 'You can review a job after it is paid.';

  @override
  String get errAlreadyReviewed => 'You\'ve already reviewed this job.';

  @override
  String get errAlreadyHasRole => 'This account is already set up.';

  @override
  String get errAccountHasCustomerJobs =>
      'This account has customer history, so it can\'t become a mechanic account.';

  @override
  String get errPriceRequired => 'Enter a price.';

  @override
  String get errPriceBandNotConfigured =>
      'This service doesn\'t have a price range yet.';

  @override
  String errPriceOutOfBand(String range) {
    return 'Price must be inside the allowed range$range.';
  }

  @override
  String get errAdminOnly => 'You don\'t have permission to do this.';

  @override
  String get errMechanicNotFound => 'Mechanic not found.';

  @override
  String get errNothingToPay =>
      'There is nothing to pay out for this mechanic.';

  @override
  String get errReferenceRequired => 'Enter the payment reference.';

  @override
  String get errNoteRequired => 'Please add a note.';

  @override
  String get errNetwork => 'Network error. Please check your connection.';

  @override
  String get errUnknown => 'Something went wrong. Please try again.';
}
