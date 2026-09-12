// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Za2zo2a';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionDone => 'Done';

  @override
  String get actionClose => 'Close';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionPreferences => 'PREFERENCES';

  @override
  String get settingsSectionSavedLocations => 'SAVED LOCATIONS';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsManageSavedPlaces => 'Manage saved places';

  @override
  String get settingsManageSavedPlacesSubtitle =>
      'Home, Work and custom places';

  @override
  String get settingsSignOut => 'Sign Out';

  @override
  String get settingsDeleteAccount => 'Delete Account';

  @override
  String settingsVersion(String version, String build) {
    return 'ZA2ZO2A VERSION $version (BUILD $build)';
  }

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get fallbackUserName => 'User';

  @override
  String get authWelcomeBack => 'Welcome Back';

  @override
  String get authLoginSubtitle => 'Log in to your Za2zo2a account';

  @override
  String get authEmail => 'Email';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authEmailAddressHint => 'Email address';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authLogin => 'Login';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authSignUpButton => 'Sign Up';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authBecomeDriver => 'Become a driver';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account? ';

  @override
  String get authHaveAccountPrompt => 'Already have an account? ';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authSignupSubtitle => 'Sign up to book rides';

  @override
  String get authFullName => 'Full Name';

  @override
  String get authPhoneHint => 'Phone Number (01XXXXXXXXX)';

  @override
  String get otpVerifyTitle => 'Verify your email';

  @override
  String get otpSentTo => 'We sent a 6-digit code to';

  @override
  String get otpVerify => 'Verify';

  @override
  String get otpResendCode => 'Resend code';

  @override
  String otpResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get otpSending => 'Sending…';

  @override
  String get otpNewCodeSent => 'A new code was sent to your email.';

  @override
  String get otpResendFailed => 'Could not resend the code. Please try again.';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name!';
  }

  @override
  String get homeGuestName => 'there';

  @override
  String get homeWhereToGo => 'Where would you like to go?';

  @override
  String get homeEnterDestination => 'Enter destination';

  @override
  String get homeSavedHome => 'Home';

  @override
  String get homeSetHomeAddress => 'Set home address';

  @override
  String get homeSavedWork => 'Work';

  @override
  String get homeSetWorkAddress => 'Set work address';

  @override
  String homeRating(String rating) {
    return 'Rating $rating';
  }

  @override
  String get drawerPayments => 'Payments';

  @override
  String get drawerNotifications => 'Notifications';

  @override
  String get drawerAccount => 'Account';

  @override
  String get drawerTripHistory => 'Trip History';

  @override
  String get drawerBecomeDriver => 'Become a Driver';

  @override
  String get drawerHelpSupport => 'Help & Support';

  @override
  String get drawerEarnWithUs => 'Earn with us';

  @override
  String get drawerNew => 'NEW';

  @override
  String get drawerSafetyCenter => 'SAFETY CENTER';

  @override
  String get drawerSafetyServices => 'Safety Services';

  @override
  String get drawerCallEmergencyContacts => 'Call Emergency Contacts';

  @override
  String get drawerCall122 => 'Call 122';

  @override
  String get drawerSafetySupport => 'Safety Support';

  @override
  String get notifInbox => 'Inbox';

  @override
  String get notifEmptyTitle => 'No notifications yet';

  @override
  String get notifEmptyMessage =>
      'Trip updates, offers and safety alerts will appear here.';

  @override
  String get searchWhereTo => 'Where to?';

  @override
  String get searchSetHomeAddress => 'Set Home Address';

  @override
  String get searchSetWorkAddress => 'Set Work Address';

  @override
  String get searchHint => 'Search places in Egypt…';

  @override
  String get searchPickOnMap => 'Pick on map';

  @override
  String get searchPickOnMapSubtitle => 'Tap to choose a location on the map';

  @override
  String get searchSavedPlaces => 'Saved places';

  @override
  String get searchUnavailable =>
      'Search is temporarily unavailable. Please try again shortly.';

  @override
  String get searchPrompt => 'Search for a city, street, or landmark in Egypt.';

  @override
  String get pinnedLocation => 'Pinned location';

  @override
  String get bookingConfirmRequest => 'Confirm & Request Ride';

  @override
  String get bookingEstimatedFare => 'Estimated fare';

  @override
  String get bookingGoToTrip => 'Go to trip';

  @override
  String get bookingLocationLoading => 'Location is still loading';

  @override
  String get bookingOngoingTrip => 'Ongoing trip';

  @override
  String get bookingPickDestination => 'Please search or pick a destination';

  @override
  String get bookingRechargeRequired => 'Recharge required';

  @override
  String get bookingRechargeToContinue =>
      'Recharge to continue requesting trips.';

  @override
  String get bookingRecharge => 'Recharge';

  @override
  String get bookingStayHere => 'Stay here';

  @override
  String get bookingActiveTripComplete =>
      'You already have an active trip. Complete or cancel it first.';

  @override
  String get bookingActiveTripTrack =>
      'You already have an active trip. Would you like to track it?';

  @override
  String bookingWalletBalance(String balance) {
    return 'Your wallet balance is EGP $balance. ';
  }

  @override
  String get tripAddComment => 'Add a comment (optional)';

  @override
  String get tripCancelConfirmBody =>
      'Are you sure you want to cancel this trip?';

  @override
  String get tripBackToHome => 'Back to home';

  @override
  String get tripCancelRequest => 'Cancel request';

  @override
  String get tripCancelTrip => 'Cancel trip';

  @override
  String get tripCancelTripQ => 'Cancel trip?';

  @override
  String get tripCancelledByRider => 'Cancelled by rider';

  @override
  String get tripDestination => 'Destination';

  @override
  String get tripDriverOnWay => 'Driver on the way';

  @override
  String get tripDriverArrived => 'Your driver has arrived';

  @override
  String get tripDriver => 'Driver';

  @override
  String get tripKeepSearching => 'Keep searching';

  @override
  String get tripLookingForDriver => 'Looking for a driver…';

  @override
  String get tripNoDriversNearby => 'No drivers found nearby';

  @override
  String get tripNoKeepIt => 'No, keep it';

  @override
  String get tripOnTheWay => 'On the way to your destination';

  @override
  String get tripPickup => 'Pickup';

  @override
  String tripPlate(String plate) {
    return 'Plate: $plate';
  }

  @override
  String get tripRateYourDriver => 'Rate your driver';

  @override
  String tripCancelReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get tripSharePin => 'Share this PIN with your driver';

  @override
  String get tripSubmitRating => 'Submit rating';

  @override
  String get tripThanksFeedback => 'Thanks for your feedback!';

  @override
  String get tripCancelled => 'Trip cancelled';

  @override
  String get tripCompleted => 'Trip completed';

  @override
  String get tripYesCancel => 'Yes, cancel';

  @override
  String get profileTitle => 'Rider Profile';

  @override
  String get profileFallbackTitle => 'Za2zo2a Rider';

  @override
  String get profileSectionPersonal => 'PERSONAL INFORMATION';

  @override
  String get profileEmail => 'Email Address';

  @override
  String get profilePhone => 'Phone Number';

  @override
  String get profileRating => 'RATING';

  @override
  String get profileTotalTrips => 'TOTAL TRIPS';

  @override
  String profilePhotoUploadError(String error) {
    return 'Could not upload photo: $error';
  }

  @override
  String get historyTitle => 'Ride History';

  @override
  String get historyRecentTrips => 'Recent Trips';

  @override
  String get historyEmptyTitle => 'No trips yet';

  @override
  String get historyEmptyMessage =>
      'Your completed rides will show up here. Book your first trip to get started!';

  @override
  String get savedEmptyTitle => 'No saved places yet';

  @override
  String get savedEmptyMessage =>
      'Add your Home, Work or any place you visit often for quicker trip booking.';

  @override
  String get savedChangeLocation => 'Change location';

  @override
  String get savedRename => 'Rename';

  @override
  String get savedDelete => 'Delete';

  @override
  String get savedDeleteTitle => 'Delete location?';

  @override
  String savedDeleteBody(String label) {
    return 'Remove \"$label\" from your saved places?';
  }

  @override
  String get savedRenameTitle => 'Rename location';

  @override
  String get savedLabel => 'Label';

  @override
  String get savedAdd => 'Add';

  @override
  String get saveLocationTitle => 'Save this location?';

  @override
  String get saveLocationOther => 'Other';

  @override
  String get saveLocationLabelHint => 'Label (e.g. Gym, Mom’s house)';

  @override
  String get saveLocationSkip => 'Skip';

  @override
  String get pickDestinationTitle => 'Pick destination';

  @override
  String get pickConfirmLocation => 'Confirm location';

  @override
  String get pickTapToPick => 'Tap on the map to pick';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get editChangePhoto => 'Change photo';

  @override
  String get editPhotoError => 'Could not upload photo. Please try again.';

  @override
  String get editAllRequired => 'All fields are required.';

  @override
  String get editSaveChanges => 'Save Changes';

  @override
  String get editGenericError => 'Something went wrong. Please try again.';

  @override
  String get walletTitle => 'Wallet';

  @override
  String get walletBalanceLabel => 'BALANCE';

  @override
  String get walletRechargeBalance => 'RECHARGE BALANCE';

  @override
  String get walletRecharge => 'RECHARGE';

  @override
  String get walletMobileWallet => 'Mobile Wallet';

  @override
  String walletCustomAmount(String currency) {
    return 'Custom amount ($currency)';
  }

  @override
  String get walletInvalidAmount => 'Enter a valid amount';

  @override
  String get walletRecentTransactions => 'Recent Transactions';

  @override
  String get walletNoTransactions => 'No transactions yet';

  @override
  String get walletPaymentFailed =>
      'Payment could not be started. Please try again.';

  @override
  String get walletPaymentNotCompleted => 'Payment was not completed.';

  @override
  String walletRechargedMsg(String currency, String amount) {
    return 'Recharged $currency $amount — new balance ';
  }

  @override
  String get driverProfileTitle => 'Profile & Account';

  @override
  String get driverSwitchToRider => 'Switch to Rider';

  @override
  String get driverSignOut => 'SIGN OUT';

  @override
  String get driverCurrentVehicle => 'CURRENT VEHICLE';

  @override
  String get driverTapToAddVehicle => 'Tap to add vehicle';

  @override
  String driverUploadFailed(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatInputHint => 'Message…';

  @override
  String get chatTyping => 'typing…';

  @override
  String get chatEmpty => 'No messages yet — say hello 👋';

  @override
  String get chatLoadEarlier => 'Load earlier messages';

  @override
  String get chatClosedTripEnded => 'Chat closed — trip ended';

  @override
  String get chatSafetyClosedRider =>
      'This chat has been closed for your safety. Our team is reviewing this trip.';

  @override
  String get chatVoiceMessage => 'Voice message';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatRecording => 'Recording…';

  @override
  String get chatSlideToCancel => 'Slide to cancel';

  @override
  String get chatTapToRetry => 'Tap to retry';

  @override
  String get chatMicPermission =>
      'Microphone access is needed to record voice notes. Enable it in Settings.';

  @override
  String get chatSourceCamera => 'Camera';

  @override
  String get chatSourceGallery => 'Gallery';

  @override
  String get chatSendImageTitle => 'Send a photo';

  @override
  String get safetyCheckTitle => 'Identity check required';

  @override
  String get safetyCheckBody =>
      'For everyone\'s safety, we need to confirm it\'s really you before you continue. Please take a quick selfie.';

  @override
  String safetyCheckTimeLeft(String time) {
    return 'Time left: $time';
  }

  @override
  String get safetyCheckTakeSelfie => 'Take selfie';

  @override
  String get safetyCheckRetake => 'Retake';

  @override
  String get safetyCheckSubmit => 'Submit';

  @override
  String get safetyCheckUploading => 'Submitting…';

  @override
  String get safetyCheckSubmittedTitle => 'Thanks — under review';

  @override
  String get safetyCheckSubmittedBody =>
      'Your identity check was submitted. Our team is reviewing it now.';

  @override
  String get safetyCheckContinue => 'Continue';

  @override
  String get safetyCheckCameraError =>
      'Camera access is needed to complete this check. Enable it in Settings.';

  @override
  String get safetyTitle => 'Safety & Emergency';

  @override
  String get safetyQuickActions => 'QUICK ACTIONS';

  @override
  String get safetyCenterTitle => 'Safety Center';

  @override
  String get safetyCenterSub => 'Read our safety guide';

  @override
  String get safetyAudioRecord => 'Audio Record';

  @override
  String get safetyAudioRecordSub => 'Securely record ride audio';

  @override
  String get safetySosTitle => 'SOS EMERGENCY';

  @override
  String get safetySosIntro =>
      'Hold the button below to instantly send your live\nlocation to every trusted contact on WhatsApp.';

  @override
  String get safetySosHold => 'HOLD TO ACTIVATE SOS';

  @override
  String get safetyCall122 => 'CALL 122 NOW';

  @override
  String get safetySosStep1 => 'Hold the SOS button for a second';

  @override
  String get safetySosStep2 => 'We grab your precise GPS location';

  @override
  String get safetySosStep3 =>
      'WhatsApp opens for every trusted contact, ready to send';

  @override
  String get safetyHowSosWorks => 'How SOS works';

  @override
  String get safetyLiveSharingActive => 'Live Sharing Active';

  @override
  String get safetyShareTripStatus => 'Share Trip Status';

  @override
  String get safetyLiveSharingActiveSub =>
      'Your live location updates automatically. Anyone with the link can follow along until you stop sharing.';

  @override
  String get safetyShareTripStatusSub =>
      'Keep your loved ones informed with a live-updating link — pick who to send it to.';

  @override
  String get safetyStopSharing => 'Stop Sharing';

  @override
  String get safetyShareWithFamily => 'Share with Family';

  @override
  String get safetyEmergencyContacts => 'Emergency Contacts';

  @override
  String get safetyAddNew => 'Add New';

  @override
  String get safetyNoContacts =>
      'No trusted contacts yet. Add at least one so SOS has\nsomeone to notify.';

  @override
  String get safetyRemoveContactTitle => 'Remove contact?';

  @override
  String get safetyRemove => 'Remove';

  @override
  String get safetySendWhatsapp => 'Send location on WhatsApp';

  @override
  String get safetyCall => 'Call';

  @override
  String get safetyCouldNotOpenLink => 'Could not open that link';

  @override
  String get safetyResources => 'SAFETY RESOURCES';

  @override
  String get safetyReportComplaint => 'Report a complaint';

  @override
  String get safetyHotline => 'Hotline: 19970';

  @override
  String get safetyPolicy => 'Safety policy';

  @override
  String get safetyInsurance => 'Insurance info';

  @override
  String safetyRemoveContactMsg(String name) {
    return '$name will no longer receive SOS alerts.';
  }

  @override
  String get actionContinue => 'Continue';

  @override
  String get cpAddTrusted => 'Add trusted contact';

  @override
  String get cpChooseFromContacts => 'Choose from Contacts';

  @override
  String get cpEnterManually => 'Enter Manually';

  @override
  String get cpEnterManuallySub => 'Type the name and phone number';

  @override
  String get cpNoPhone => 'That contact has no phone number.';

  @override
  String get cpUnnamed => 'Unnamed contact';

  @override
  String get cpPermDisabled =>
      'Contacts permission is disabled. Enable it from app settings to pick a contact.';

  @override
  String get cpPermNeeded =>
      'Contacts permission is needed to pick from your contacts.';

  @override
  String get cpOpenSettings => 'Open Settings';

  @override
  String get vrRecordFailed => 'Recording failed — no audio captured.';

  @override
  String get vrShareSubject => 'Ride recording — Za2zo2a';

  @override
  String get vrRecording => 'Recording…';

  @override
  String get vrStopSend => 'Stop & Send';

  @override
  String get vrUploading => 'Uploading recording…';

  @override
  String get vrUploaded => 'Recording uploaded';

  @override
  String get vrAddContactHint =>
      'Add a trusted contact to send it to, or share it with anyone.';

  @override
  String get vrWhoReceive => 'Who should receive this recording?';

  @override
  String get vrShareElse => 'Share with someone else';

  @override
  String get ecTrustedContact => 'Trusted contact';

  @override
  String get ecEditTitle => 'Edit trusted contact';

  @override
  String get ecName => 'Name';

  @override
  String get ecPhone => 'Phone number';

  @override
  String get ecRelation => 'Relation (optional)';

  @override
  String get ecRelationHint => 'Wife, Brother, Friend…';

  @override
  String get ecAddContact => 'Add contact';

  @override
  String get daTitle => 'Delete account?';

  @override
  String get daBody =>
      'This is permanent. Your account, trips and data will be removed and cannot be recovered.';

  @override
  String get daConfirmPassword => 'Confirm your password';

  @override
  String get daPasswordRequired => 'Password is required';

  @override
  String get daDeletePermanently => 'Delete permanently';

  @override
  String get roleDriver => 'Driver';

  @override
  String get roleDriverSub => 'Drive and earn money';

  @override
  String get roleActivePartner => 'ACTIVE PARTNER';

  @override
  String get roleRider => 'Rider';

  @override
  String get roleRiderSub => 'Book rides easily';

  @override
  String get roleTerms => 'BY CONTINUING YOU AGREE TO THE TERMS OF SERVICE';

  @override
  String get roleChooseTitle => 'Choose Your Role';

  @override
  String get roleChooseSub => 'How would you like to use Za2zo2a today?';

  @override
  String get tdTitle => 'Trip Details';

  @override
  String get tdNotFound => 'Trip not found';

  @override
  String get tdCancelled => 'Cancelled';

  @override
  String get tdCompleted => 'Completed';

  @override
  String get tdDate => 'Date';

  @override
  String get tdDistance => 'Distance';

  @override
  String get tdRoute => 'Route';

  @override
  String get tdDropoff => 'Drop-off';

  @override
  String get tdPeople => 'People';

  @override
  String vrUploadFailed(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get cpPickFromList => 'Pick from your phone\'s contact list';

  @override
  String get cpCouldNotOpen =>
      'Couldn\'t open your contacts. Please try again.';

  @override
  String get walletStillConfirming =>
      'Still confirming your payment — your balance updates automatically once it clears.';

  @override
  String get walletNegativeBalance =>
      'Your balance is negative — recharge to keep requesting trips.';

  @override
  String get walletCardMethod => 'Card';

  @override
  String get vrMicRequired =>
      'Microphone access is required to record audio. Check the app\'s microphone permission in Settings.';

  @override
  String vrStartFailed(String error) {
    return 'Couldn\'t start recording: $error';
  }

  @override
  String get dsuTitle => 'Driver Sign Up';

  @override
  String get dsuYourDetails => 'Your details';

  @override
  String get dsuPhoneHint => 'Phone Number (01XXXXXXXXX)';

  @override
  String get dsuEmailHint => 'Email address';

  @override
  String get dsuLicenseVehicle => 'License & vehicle';

  @override
  String get dsuLicenseNumber => 'License Number';

  @override
  String get dsuMake => 'Make';

  @override
  String get dsuModel => 'Model';

  @override
  String get dsuColor => 'Color';

  @override
  String get dsuYear => 'Year';

  @override
  String get dsuPlate => 'Plate Number';

  @override
  String get dsuCreateAccount => 'Create Driver Account';
}
