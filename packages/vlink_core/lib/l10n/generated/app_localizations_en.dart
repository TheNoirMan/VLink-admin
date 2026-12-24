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
  String get becomeMechanicTitle => 'Become a mechanic';

  @override
  String get becomeMechanicSubtitle =>
      'Register your workshop or mobile service to receive nearby breakdown jobs.';

  @override
  String get shopNameLabel => 'Shop / service name';

  @override
  String get experienceYearsLabel => 'Experience (years)';

  @override
  String get vehicleTypesServed => 'Vehicles you service';

  @override
  String serviceRadiusLabel(int km) {
    return 'Service radius ($km km)';
  }

  @override
  String get uploadDocumentsTitle => 'Verification documents & photos';

  @override
  String get idProofLabel => 'ID proof';

  @override
  String get licenseProofLabel => 'Mechanic licence';

  @override
  String get shopProofLabel => 'Shop proof';

  @override
  String get profilePhotoLabel => 'Profile photo';

  @override
  String get shopPhotoLabel => 'Shop photo';

  @override
  String get submitApplication => 'Submit application';

  @override
  String get becomeMechanicWarning =>
      'Applying switches this account to mechanic mode permanently. Accounts with customer job history cannot convert.';

  @override
  String get rateCardTitle => 'My rate card';

  @override
  String get rateCardMissingBanner =>
      'Add prices to your rate card before going online so customers can book you.';

  @override
  String get offerThisService => 'Offer this service';

  @override
  String allowedRangeHint(String min, String max) {
    return 'Allowed range: $min – $max';
  }

  @override
  String get rateCardSaved => 'Rate card updated.';

  @override
  String get goOnline => 'Go online';

  @override
  String get goOffline => 'Go offline';

  @override
  String get onlineStatus => 'Online · Receiving requests';

  @override
  String get offlineStatus => 'Offline';

  @override
  String get locationBackgroundExplainerTitle =>
      'Keep location active while online';

  @override
  String get locationBackgroundExplainerBody =>
      'VLink uses a foreground service notification while you are online to send nearby job offers and verify pickup arrival.';

  @override
  String get batteryOptHelpTitle => 'Keep VLink running';

  @override
  String get batteryOptHelpBody =>
      'Disable battery optimization for VLink in Android Settings so your GPS keeps updating while your screen is locked.';

  @override
  String duesWarningBanner(String amount, String limit) {
    return 'Balance owed ($amount) is nearing the $limit limit. Clear dues to keep receiving requests.';
  }

  @override
  String get incomingRequestsTitle => 'Nearby requests';

  @override
  String get noIncomingRequests => 'No nearby requests right now';

  @override
  String distanceKmLabel(String km) {
    return '$km km away';
  }

  @override
  String get acceptRequest => 'Accept';

  @override
  String get declineOffer => 'Decline';

  @override
  String get approxAreaNotice => 'Exact pickup pin is shared after you accept.';

  @override
  String get mechanicFoundTitle => 'Mechanic found';

  @override
  String get confirmMechanic => 'Confirm mechanic';

  @override
  String get cancelFree => 'Cancel (free)';

  @override
  String get newOnVlink => 'New on VLink';

  @override
  String experienceLabel(int years) {
    return '$years yrs exp';
  }

  @override
  String get waitingCustomerConfirmTitle => 'Waiting for customer to confirm';

  @override
  String get waitingCustomerConfirmBody =>
      'Customer has about 60 seconds to confirm or cancel free.';

  @override
  String get startNavigation => 'Start navigation';

  @override
  String get callUser => 'Call';

  @override
  String get messageUser => 'Message';

  @override
  String etaMinutes(int mins, String km) {
    return '$mins min · $km km';
  }

  @override
  String get iveArrived => 'I\'ve arrived';

  @override
  String moveWithinArrivalRange(int meters, int dist) {
    return 'Move within $meters m of pin ($dist m away)';
  }

  @override
  String get mechanicArrivedTitle => 'Your mechanic has arrived';

  @override
  String get inspectingVehicleStatus =>
      'Inspecting your vehicle to prepare a quote…';

  @override
  String get cancelWithFeeTitle => 'Cancel after arrival?';

  @override
  String cancelWithFeeBody(String amount) {
    return 'Cancelling now charges a distance convenience fee of about $amount.';
  }

  @override
  String get mechanicCancelWarning =>
      'Cancelling returns the job to other mechanics and increases your cancel counter.';

  @override
  String get reconnectingMechanic => 'Reconnecting to mechanic location…';

  @override
  String get startService => 'Start service';

  @override
  String get startInspection => 'Start inspection';

  @override
  String get quoteBuilderTitle => 'Build inspection quote';

  @override
  String get addItem => 'Add item';

  @override
  String get itemKindLabel => 'Type';

  @override
  String get kindLabour => 'Labour';

  @override
  String get kindPart => 'Part';

  @override
  String get kindOther => 'Other';

  @override
  String get itemDescLabel => 'Description';

  @override
  String get itemQtyLabel => 'Qty';

  @override
  String get itemUnitPriceLabel => 'Unit price (₹)';

  @override
  String get sendQuote => 'Send quote';

  @override
  String get waitingQuoteApproval => 'Waiting for customer approval';

  @override
  String get reviewQuoteTitle => 'Review inspection quote';

  @override
  String get approveQuote => 'Approve quote';

  @override
  String get rejectQuote => 'Reject quote';

  @override
  String rejectQuoteFeeWarning(String amount) {
    return 'Rejecting this quote cancels the job and charges a convenience fee of about $amount.';
  }

  @override
  String get workInProgressTitle => 'Work in progress';

  @override
  String get addExtraItems => 'Add extra items';

  @override
  String get extraItemsNeedApproval =>
      'Mechanic added extra items for approval';

  @override
  String get approveExtraItems => 'Approve extras';

  @override
  String get declineExtraItems => 'Decline extras';

  @override
  String get completeJob => 'Complete job';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get totalBillLabel => 'Total payable';

  @override
  String get payWithRazorpay => 'Pay with UPI / Razorpay';

  @override
  String get payCash => 'I\'ll pay cash';

  @override
  String get cashInstructionHint =>
      'Hand the cash to your mechanic and wait for his confirmation.';

  @override
  String get confirmingPayment => 'Confirming your payment…';

  @override
  String get paymentPendingWebhook =>
      'Payment received; confirmation pending. You will be notified shortly.';

  @override
  String get awaitingCustomerPayment => 'Awaiting customer payment';

  @override
  String get confirmCashReceived => 'Cash received';

  @override
  String get cashReceivedAmountLabel => 'Cash received (₹)';

  @override
  String get cashCommissionNotice =>
      'VLink\'s commission will be deducted from your balance for cash jobs.';

  @override
  String get cashCheckTitle => 'Confirm cash paid';

  @override
  String didYouPayQuestion(String amount) {
    return 'Did you pay $amount in cash?';
  }

  @override
  String get confirmCashAmount => 'Confirm amount';

  @override
  String get jobSummaryTitle => 'Job completed & paid';

  @override
  String get grossAmount => 'Gross bill';

  @override
  String get vlinkCommission => 'VLink commission';

  @override
  String get netEarnings => 'Net earnings';

  @override
  String get unpaidFeeTitle => 'Pending cancellation fee';

  @override
  String get payNow => 'Pay now';

  @override
  String get chatTitle => 'Job chat';

  @override
  String get typeMessageHint => 'Write a message…';

  @override
  String get chatReadOnlyNotice =>
      'Chat is closed for completed or ended jobs.';

  @override
  String get leaveReviewTitle => 'Rate your mechanic';

  @override
  String get ratingLabel => 'Tap a star to rate';

  @override
  String get commentOptionalLabel => 'Review comment (optional)';

  @override
  String get submitReview => 'Submit review';

  @override
  String get skipReview => 'Skip';

  @override
  String get replyToReview => 'Reply to review';

  @override
  String get sendReply => 'Send reply';

  @override
  String get reportReview => 'Report';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get earningsTitle => 'Earnings & payouts';

  @override
  String get currentBalance => 'Current balance';

  @override
  String get balancePayableHint =>
      'Positive balance is payable to your UPI ID.';

  @override
  String get balanceOwedHint =>
      'Negative balance is commission owed to VLink from cash jobs.';

  @override
  String get ledgerTitle => 'Ledger entries';

  @override
  String get payoutsTitle => 'Payout history';

  @override
  String get payoutUpiLabel => 'Payout UPI ID';

  @override
  String get saveUpi => 'Save UPI ID';

  @override
  String get reviewsTab => 'Reviews';

  @override
  String get jobDetailTitle => 'Job details';

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm =>
      'Request account deletion? Financial records remain archived for tax compliance.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfService => 'Terms of service';

  @override
  String get adminDashboard => 'Dashboard';

  @override
  String get adminMechanics => 'Mechanics';

  @override
  String get adminCustomers => 'Customers';

  @override
  String get adminLiveJobs => 'Live jobs';

  @override
  String get adminServices => 'Services & bands';

  @override
  String get adminSettings => 'Settings';

  @override
  String get adminFlags => 'Payment flags';

  @override
  String get adminFees => 'Customer fees';

  @override
  String get adminPayouts => 'Payouts';

  @override
  String get adminLedger => 'Ledger';

  @override
  String get adminReviews => 'Reviews';

  @override
  String get adminAuditLog => 'Audit log';

  @override
  String get approveAction => 'Approve';

  @override
  String get rejectAction => 'Reject';

  @override
  String get suspendAction => 'Suspend';

  @override
  String get blockUser => 'Block';

  @override
  String get unblockUser => 'Unblock';

  @override
  String get waiveFee => 'Waive fee';

  @override
  String get resolveFlag => 'Resolve flag';

  @override
  String get createPayout => 'Create payout';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get failPayout => 'Mark failed';

  @override
  String get addAdjustment => 'Add adjustment';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get placeholderWarning =>
      'Placeholder value — verify before production launch.';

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
