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
  String get cancel => 'ரத்து செய்';

  @override
  String get saveAndContinue => 'சேமித்து தொடரவும்';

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
  String get languageLabel => 'மொழி';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get welcomeHeadline => 'நீங்கள் எங்கிருந்தாலும் விரைவான சாலையோர உதவி';

  @override
  String get welcomeSubhead =>
      'சரிபார்க்கப்பட்ட அருகிலுள்ள மெக்கானிக்குகள், தெளிவான கட்டணம் மற்றும் நேரடி கண்காணிப்பு.';

  @override
  String get welcomePermLocationTitle => 'இருப்பிட அனுமதி';

  @override
  String get welcomePermLocationBody =>
      'உங்கள் இடத்தை வரைபடத்தில் காட்டவும் அருகிலுள்ள மெக்கானிக்குகளை இணைக்கவும் மட்டுமே பயன்படும்.';

  @override
  String get welcomePermNotifTitle => 'சேவை & கட்டண அறிவிப்புகள்';

  @override
  String get welcomePermNotifBody =>
      'மெக்கானிக் ஏற்றவுடன், வந்தவுடன் அல்லது மதிப்பீடு அனுப்பியவுடன் உடனடி தகவல் பெற.';

  @override
  String get welcomeGetStarted => 'தொடங்கவும்';

  @override
  String get signInTitle => 'VLink-இல் உள்நுழையவும்';

  @override
  String get signInSubtitle =>
      'கடவுச்சொல் இல்லாமல் விரைவாக உள்நுழைய Google கணக்கைப் பயன்படுத்தவும்.';

  @override
  String get signInCancelled =>
      'உள்நுழைவு ரத்து செய்யப்பட்டது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get signInMissingConfig =>
      'பின்புல அமைப்பு விடுபட்டுள்ளது. --dart-define உடன் இயக்கவும்.';

  @override
  String get signInUseBrowserFallback => 'உலாவி மூலம் உள்நுழைகிறது…';

  @override
  String get completeProfileTitle => 'உங்கள் சுயவிவரத்தை நிறைவு செய்யவும்';

  @override
  String get completeProfileSubtitle =>
      'கோரிக்கையை ஏற்ற பிறகு மெக்கானிக் இந்த எண்ணில் அழைப்பார்.';

  @override
  String get fullNameLabel => 'முழு பெயர்';

  @override
  String get fullNameHint => 'உங்கள் பெயரை உள்ளிடவும்';

  @override
  String get fullNameRequired => 'உங்கள் முழு பெயரை உள்ளிடவும்.';

  @override
  String get phoneLabel => 'கைபேசி எண்';

  @override
  String get phoneHint => '10 இலக்க இந்திய கைபேசி எண்';

  @override
  String get phoneInvalid => 'சரியான 10 இலக்க கைபேசி எண்ணை உள்ளிடவும்.';

  @override
  String get emailLabel => 'Google கணக்கு';

  @override
  String get accountBlockedTitle => 'கணக்கு முடக்கப்பட்டுள்ளது';

  @override
  String get accountBlockedBody =>
      'உங்கள் VLink கணக்கு தற்போது முடக்கப்பட்டுள்ளது. உதவிக்கு ஆதரவைத் தொடர்பு கொள்ளவும்.';

  @override
  String get adminMobileNoticeTitle =>
      'VLink நிர்வாக இணையத்தைப் பயன்படுத்தவும்';

  @override
  String get adminMobileNoticeBody =>
      'நிர்வாக கணக்குகள் VLink Admin இணையப் பலகையில் மட்டுமே இயங்கும்.';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navHistory => 'வரலாறு';

  @override
  String get navProfile => 'சுயவிவரம்';

  @override
  String get customerHomeTitle => 'சாலையோர உதவி கோரவும்';

  @override
  String get customerHomeReady =>
      'வாடிக்கையாளராக உள்நுழைந்துள்ளீர்கள். வாகனங்கள் & உதவி கோரிக்கை M2-இல் சேர்க்கப்படும்.';

  @override
  String customerActiveJobFound(String jobId, String status) {
    return 'செயலில் உள்ள சேவை #$jobId ($status)';
  }

  @override
  String customerOpenFeeWarning(String amount) {
    return 'உங்களிடம் நிலுவையில் உள்ள ரத்து கட்டணம் $amount உள்ளது.';
  }

  @override
  String get mechanicPendingTitle => 'சரிபார்ப்பு நடைபெறுகிறது';

  @override
  String get mechanicPendingBody =>
      'உங்கள் ஆவணங்களைப் பரிசீலிக்கிறோம். ஒப்புதல் கிடைத்தவுடன் அறிவிப்பு வரும்.';

  @override
  String get mechanicRejectedBody =>
      'உங்கள் மெக்கானிக் விண்ணப்பம் ஏற்கப்படவில்லை. ஆதரவைத் தொடர்பு கொள்ளவும்.';

  @override
  String get mechanicSuspendedBody =>
      'உங்கள் மெக்கானிக் கணக்கு தற்காலிகமாக நிறுத்தப்பட்டுள்ளது.';

  @override
  String get mechanicHomeTitle => 'மெக்கானிக் முகப்பு';

  @override
  String get mechanicHomeReady =>
      'ஒப்புதல் பெற்ற மெக்கானிக் பக்கம் தயார். கட்டண அட்டை & ஆன்லைன் நிலை M3-இல் வரும்.';

  @override
  String get refreshStatus => 'நிலையைப் புதுப்பிக்கவும்';

  @override
  String get vehiclesTitle => 'என் வாகனங்கள்';

  @override
  String get manageVehicles => 'வாகனங்களை நிர்வகிக்கவும்';

  @override
  String get addVehicle => 'வாகனம் சேர்க்கவும்';

  @override
  String get editVehicle => 'வாகனத்தைத் திருத்தவும்';

  @override
  String get deleteVehicle => 'வாகனத்தை நீக்கவும்';

  @override
  String get deleteVehicleConfirm =>
      'இந்த வாகனத்தை உங்கள் கணக்கிலிருந்து நீக்கவா?';

  @override
  String get vehicleTypeLabel => 'வாகன வகை';

  @override
  String get vehicleBike => 'இருசக்கர வாகனம்';

  @override
  String get vehicleCar => 'நான்கு சக்கர வாகனம்';

  @override
  String get makeLabel => 'நிறுவனம்';

  @override
  String get makeHint => 'எ.கா. Honda, Hyundai';

  @override
  String get modelLabel => 'மாடல்';

  @override
  String get modelHint => 'எ.கா. Activa, i20';

  @override
  String get regNumberLabel => 'பதிவு எண்';

  @override
  String get regNumberHint => 'எ.கா. TN09AB1234';

  @override
  String get noVehiclesTitle => 'வாகனங்கள் இன்னும் சேர்க்கப்படவில்லை';

  @override
  String get noVehiclesSubtitle =>
      'மெக்கானிக் சரியான கருவிகளுடன் வர உங்கள் வாகனத்தைச் சேர்க்கவும்.';

  @override
  String get save => 'சேமி';

  @override
  String get delete => 'நீக்கு';

  @override
  String get getHelpNow => 'உடனே உதவி பெறவும்';

  @override
  String get recenterMap => 'வரைபடத்தை மையப்படுத்தவும்';

  @override
  String get locationDisabledBanner =>
      'இருப்பிடம் முடக்கப்பட்டுள்ளது. பின் இடத்தை நகர்த்தவும் அல்லது முகவரியைத் தேடவும்.';

  @override
  String get requestHelpTitle => 'சாலையோர உதவி கோரவும்';

  @override
  String stepCounter(int current, int total) {
    return 'படி $current / $total';
  }

  @override
  String get stepChooseVehicle => 'வாகனத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get stepChooseService => 'சேவையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get stepConfirmPin => 'இடத்தை உறுதிப்படுத்தவும்';

  @override
  String get stepReviewSend => 'சரிபார்த்து அனுப்பவும்';

  @override
  String get nextStep => 'அடுத்து';

  @override
  String get backStep => 'பின்செல்';

  @override
  String usuallyRange(String min, String max) {
    return 'பொதுவாக $min – $max';
  }

  @override
  String get quoteAfterInspection => 'பரிசோதனைக்குப் பிறகு மதிப்பீடு';

  @override
  String get searchAddressHint => 'தெரு அல்லது அடையாளத்தைத் தேடவும்…';

  @override
  String get selectedAddressLabel => 'உதவி இடம்';

  @override
  String get fetchingAddress => 'முகவரியைக் கண்டறிகிறது…';

  @override
  String get landmarkNoteLabel => 'அடையாளம் / பழுது குறிப்பு (விருப்பம்)';

  @override
  String get landmarkNoteHint =>
      'எ.கா. டோல் பிளாசா அருகில், பின்புற டயர் பஞ்சர்';

  @override
  String get addIssuePhoto => 'புகைப்படம் சேர்க்கவும் (விருப்பம்)';

  @override
  String get photoAttached => 'புகைப்படம் இணைக்கப்பட்டது';

  @override
  String get removePhoto => 'புகைப்படத்தை நீக்கு';

  @override
  String get photoTooLargeError =>
      'படத்தை 500 KB-க்குள் சுருக்க முடியவில்லை. வேறு படத்தை முயற்சிக்கவும்.';

  @override
  String cancelFeeNotice(String amount) {
    return 'மெக்கானிக் வந்த பிறகு ரத்து செய்தால் தூரத்தைப் பொறுத்து சுமார் $amount கட்டணம் வசூலிக்கப்படும். வருவதற்கு முன் ரத்து இலவசம்.';
  }

  @override
  String get sendRequest => 'கோரிக்கையை அனுப்பவும்';

  @override
  String get searchingTitle => 'அருகிலுள்ள மெக்கானிக்கைத் தேடுகிறது';

  @override
  String get searchingSubtitle =>
      'உங்கள் இடத்திற்கு அருகிலுள்ள மெக்கானிக்குகளுக்குத் தகவல் அனுப்பப்படுகிறது…';

  @override
  String timeLeftLabel(String mmSs) {
    return 'முடியும் நேரம்: $mmSs';
  }

  @override
  String get cancelRequest => 'கோரிக்கையை ரத்து செய் (இலவசம்)';

  @override
  String get confirmCancelSearchTitle => 'உதவி கோரிக்கையை ரத்து செய்யவா?';

  @override
  String get confirmCancelSearchBody =>
      'தேடும் போது ரத்து செய்வது முற்றிலும் இலவசம்.';

  @override
  String get confirmCancelAction => 'ஆம், ரத்து செய்';

  @override
  String get noMechanicAvailable => 'தற்போது மெக்கானிக் கிடைக்கவில்லை';

  @override
  String get noMechanicAvailableHint =>
      'அருகிலுள்ள அனைத்து மெக்கானிக்குகளும் பணியில் இருக்கலாம். மீண்டும் முயற்சிக்கலாம்.';

  @override
  String get tryAgain => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get payFeeNow => 'நிலுவைக் கட்டணத்தைச் செலுத்தவும்';

  @override
  String get errNotAuthenticated => 'மீண்டும் உள்நுழையவும்.';

  @override
  String get errCustomersOnlyOrBlocked =>
      'உங்கள் கணக்கிற்கு இந்த செயல் அனுமதிக்கப்படவில்லை.';

  @override
  String get errBadLocation =>
      'உங்கள் இருப்பிடத்தை படிக்க முடியவில்லை. பின் இடத்தை நகர்த்தி முயற்சிக்கவும்.';

  @override
  String get errVehicleNotFound =>
      'உங்கள் வாகனங்களில் ஒன்றைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get errServiceUnavailable => 'இந்த சேவை தற்போது கிடைக்கவில்லை.';

  @override
  String get errUnpaidCancellationFee =>
      'நிலுவையில் உள்ள ரத்து கட்டணத்தை முதலில் செலுத்தவும்.';

  @override
  String get errTooManyCancellations =>
      'இன்று அதிக முறை ரத்து செய்துள்ளீர்கள். சிறிது நேரம் கழித்து முயற்சிக்கவும்.';

  @override
  String get errActiveJobExists =>
      'உங்களுக்கு ஏற்கனவே ஒரு செயலில் உள்ள கோரிக்கை உள்ளது.';

  @override
  String get errNotApprovedMechanic =>
      'உங்கள் மெக்கானிக் கணக்கு இன்னும் ஒப்புதல் பெறவில்லை.';

  @override
  String get errMechanicOffline => 'கோரிக்கைகளை ஏற்க ஆன்லைனுக்குச் செல்லவும்.';

  @override
  String get errLocationStale =>
      'புதிய GPS இடம் கிடைக்கவில்லை. இருப்பிடம் இயக்கப்பட்டுள்ளதா எனச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errDuesLimitReached =>
      'அனுமதிக்கப்பட்ட வரம்பை விட அதிக நிலுவைத் தொகை உள்ளது. புதிய கோரிக்கைகளைப் பெற நிலுவையைச் செலுத்தவும்.';

  @override
  String get errNoValidOffer => 'இந்த கோரிக்கை இப்போது கிடைக்கவில்லை.';

  @override
  String get errJobAlreadyTaken =>
      'வேறு மெக்கானிக் இந்த சேவையை ஏற்றுக்கொண்டார்.';

  @override
  String get errAlreadyOnJob => 'முதலில் உங்கள் தற்போதைய சேவையை முடிக்கவும்.';

  @override
  String get errRateCardMissing =>
      'கட்டண அட்டையில் இந்த சேவைக்கான விலையைச் சேர்க்கவும்.';

  @override
  String get errCannotConfirm => 'இந்த கோரிக்கையை இனி உறுதிப்படுத்த முடியாது.';

  @override
  String get errConfirmWindowActiveOrInvalid =>
      'வாடிக்கையாளர் உறுதிப்படுத்தும் வரை காத்திருக்கவும்.';

  @override
  String get errInvalidState =>
      'இந்த படி தற்போது கிடைக்கவில்லை. புதுப்பிக்க கீழே இழுக்கவும்.';

  @override
  String get errNotAtPickup =>
      'வாடிக்கையாளர் இடத்திற்கு அருகில் இன்னும் வரவில்லை.';

  @override
  String get errInvalidItems =>
      'பொருட்களைச் சரிபார்க்கவும்: ஒவ்வொன்றிற்கும் விவரம் மற்றும் விலை தேவை.';

  @override
  String get errPendingItems =>
      'கூடுதல் பொருட்களுக்கு வாடிக்கையாளரின் முடிவிற்காகக் காத்திருக்கிறது.';

  @override
  String get errNothingToBill =>
      'முடிப்பதற்கு முன் குறைந்தபட்சம் ஒரு ஒப்புதல் பெற்ற சேவையைச் சேர்க்கவும்.';

  @override
  String get errCannotCancelNow =>
      'இந்த சேவையை இப்போது ரத்து செய்ய முடியாது. ஆதரவைத் தொடர்பு கொள்ளவும்.';

  @override
  String get errNotYourJob => 'இந்த சேவை உங்களுடையது அல்ல.';

  @override
  String get errJobNotFound => 'இந்த சேவையைக் கண்டறிய முடியவில்லை.';

  @override
  String get errNotAwaitingPayment =>
      'இந்த சேவை கட்டணத்திற்காகக் காத்திருக்கவில்லை.';

  @override
  String get errAlreadyDeclared =>
      'இந்த கட்டணத்தை நீங்கள் ஏற்கனவே உறுதிப்படுத்தியுள்ளீர்கள்.';

  @override
  String get errDeclarationWindowClosed =>
      'இந்த கட்டணத்தை உறுதிப்படுத்தும் நேரம் முடிந்துவிட்டது.';

  @override
  String get errJobNotReviewable =>
      'கட்டணம் செலுத்திய பிறகே மதிப்பீடு வழங்க முடியும்.';

  @override
  String get errAlreadyReviewed =>
      'இந்த சேவைக்கு நீங்கள் ஏற்கனவே மதிப்பீடு வழங்கியுள்ளீர்கள்.';

  @override
  String get errAlreadyHasRole => 'இந்த கணக்கு ஏற்கனவே அமைக்கப்பட்டுள்ளது.';

  @override
  String get errAccountHasCustomerJobs =>
      'இந்த கணக்கில் வாடிக்கையாளர் சேவை வரலாறு உள்ளதால் மெக்கானிக் கணக்காக மாற்ற முடியாது.';

  @override
  String get errPriceRequired => 'விலையை உள்ளிடவும்.';

  @override
  String get errPriceBandNotConfigured =>
      'இந்த சேவைக்கு இன்னும் விலை வரம்பு அமைக்கப்படவில்லை.';

  @override
  String errPriceOutOfBand(String range) {
    return 'விலை அனுமதிக்கப்பட்ட வரம்பிற்குள் இருக்க வேண்டும்$range.';
  }

  @override
  String get errAdminOnly => 'இதைச் செய்ய உங்களுக்கு அனுமதி இல்லை.';

  @override
  String get errMechanicNotFound => 'மெக்கானிக் கிடைக்கவில்லை.';

  @override
  String get errNothingToPay =>
      'இந்த மெக்கானிக்கிற்கு செலுத்த வேண்டிய தொகை எதுவுமில்லை.';

  @override
  String get errReferenceRequired => 'கட்டண குறிப்பு எண்ணை உள்ளிடவும்.';

  @override
  String get errNoteRequired => 'குறிப்பைச் சேர்க்கவும்.';

  @override
  String get errNetwork => 'இணையப் பிழை. இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get errUnknown => 'ஏதோ தவறு ஏற்பட்டது. மீண்டும் முயற்சிக்கவும்.';
}
