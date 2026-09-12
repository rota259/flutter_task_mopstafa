import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('ar'),
    Locale('en'),
  ];

  /// Brand name. Never translated.
  ///
  /// In en, this message translates to:
  /// **'Za2zo2a'**
  String get appName;

  /// Generic cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Generic save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Generic retry button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// Generic confirm button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// Generic done button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// Generic close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Settings screen app bar title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section header, uppercase
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get settingsSectionPreferences;

  /// Settings section header, uppercase
  ///
  /// In en, this message translates to:
  /// **'SAVED LOCATIONS'**
  String get settingsSectionSavedLocations;

  /// Dark mode toggle label
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get settingsDarkMode;

  /// Language selector label and picker sheet title
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Saved places tile title
  ///
  /// In en, this message translates to:
  /// **'Manage saved places'**
  String get settingsManageSavedPlaces;

  /// Saved places tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Home, Work and custom places'**
  String get settingsManageSavedPlacesSubtitle;

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get settingsSignOut;

  /// Permanent account deletion button
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get settingsDeleteAccount;

  /// App version footer on settings
  ///
  /// In en, this message translates to:
  /// **'ZA2ZO2A VERSION {version} (BUILD {build})'**
  String settingsVersion(String version, String build);

  /// Arabic language name. Always shown in Arabic script in both locales.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// English language name. Always shown in English in both locales.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Shown when the signed-in user's name is unavailable
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get fallbackUserName;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get authWelcomeBack;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to your Za2zo2a account'**
  String get authLoginSubtitle;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get authEmailHint;

  /// No description provided for @authEmailAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailAddressHint;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authSignUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUpButton;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authBecomeDriver.
  ///
  /// In en, this message translates to:
  /// **'Become a driver'**
  String get authBecomeDriver;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get authNoAccountPrompt;

  /// No description provided for @authHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get authHaveAccountPrompt;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authSignupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up to book rides'**
  String get authSignupSubtitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullName;

  /// No description provided for @authPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (01XXXXXXXXX)'**
  String get authPhoneHint;

  /// No description provided for @otpVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get otpVerifyTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to'**
  String get otpSentTo;

  /// No description provided for @otpVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otpVerify;

  /// No description provided for @otpResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResendCode;

  /// No description provided for @otpResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String otpResendIn(String time);

  /// No description provided for @otpSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get otpSending;

  /// No description provided for @otpNewCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent to your email.'**
  String get otpNewCodeSent;

  /// No description provided for @otpResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not resend the code. Please try again.'**
  String get otpResendFailed;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String homeGreeting(String name);

  /// No description provided for @homeGuestName.
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get homeGuestName;

  /// No description provided for @homeWhereToGo.
  ///
  /// In en, this message translates to:
  /// **'Where would you like to go?'**
  String get homeWhereToGo;

  /// No description provided for @homeEnterDestination.
  ///
  /// In en, this message translates to:
  /// **'Enter destination'**
  String get homeEnterDestination;

  /// No description provided for @homeSavedHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeSavedHome;

  /// No description provided for @homeSetHomeAddress.
  ///
  /// In en, this message translates to:
  /// **'Set home address'**
  String get homeSetHomeAddress;

  /// No description provided for @homeSavedWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get homeSavedWork;

  /// No description provided for @homeSetWorkAddress.
  ///
  /// In en, this message translates to:
  /// **'Set work address'**
  String get homeSetWorkAddress;

  /// No description provided for @homeRating.
  ///
  /// In en, this message translates to:
  /// **'Rating {rating}'**
  String homeRating(String rating);

  /// No description provided for @drawerPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get drawerPayments;

  /// No description provided for @drawerNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get drawerNotifications;

  /// No description provided for @drawerAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get drawerAccount;

  /// No description provided for @drawerTripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip History'**
  String get drawerTripHistory;

  /// No description provided for @drawerBecomeDriver.
  ///
  /// In en, this message translates to:
  /// **'Become a Driver'**
  String get drawerBecomeDriver;

  /// No description provided for @drawerHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get drawerHelpSupport;

  /// No description provided for @drawerEarnWithUs.
  ///
  /// In en, this message translates to:
  /// **'Earn with us'**
  String get drawerEarnWithUs;

  /// No description provided for @drawerNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get drawerNew;

  /// No description provided for @drawerSafetyCenter.
  ///
  /// In en, this message translates to:
  /// **'SAFETY CENTER'**
  String get drawerSafetyCenter;

  /// No description provided for @drawerSafetyServices.
  ///
  /// In en, this message translates to:
  /// **'Safety Services'**
  String get drawerSafetyServices;

  /// No description provided for @drawerCallEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Call Emergency Contacts'**
  String get drawerCallEmergencyContacts;

  /// No description provided for @drawerCall122.
  ///
  /// In en, this message translates to:
  /// **'Call 122'**
  String get drawerCall122;

  /// No description provided for @drawerSafetySupport.
  ///
  /// In en, this message translates to:
  /// **'Safety Support'**
  String get drawerSafetySupport;

  /// No description provided for @notifInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get notifInbox;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notifEmptyTitle;

  /// No description provided for @notifEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Trip updates, offers and safety alerts will appear here.'**
  String get notifEmptyMessage;

  /// No description provided for @searchWhereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get searchWhereTo;

  /// No description provided for @searchSetHomeAddress.
  ///
  /// In en, this message translates to:
  /// **'Set Home Address'**
  String get searchSetHomeAddress;

  /// No description provided for @searchSetWorkAddress.
  ///
  /// In en, this message translates to:
  /// **'Set Work Address'**
  String get searchSetWorkAddress;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places in Egypt…'**
  String get searchHint;

  /// No description provided for @searchPickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get searchPickOnMap;

  /// No description provided for @searchPickOnMapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a location on the map'**
  String get searchPickOnMapSubtitle;

  /// No description provided for @searchSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get searchSavedPlaces;

  /// No description provided for @searchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search is temporarily unavailable. Please try again shortly.'**
  String get searchUnavailable;

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search for a city, street, or landmark in Egypt.'**
  String get searchPrompt;

  /// No description provided for @pinnedLocation.
  ///
  /// In en, this message translates to:
  /// **'Pinned location'**
  String get pinnedLocation;

  /// No description provided for @bookingConfirmRequest.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Request Ride'**
  String get bookingConfirmRequest;

  /// No description provided for @bookingEstimatedFare.
  ///
  /// In en, this message translates to:
  /// **'Estimated fare'**
  String get bookingEstimatedFare;

  /// No description provided for @bookingGoToTrip.
  ///
  /// In en, this message translates to:
  /// **'Go to trip'**
  String get bookingGoToTrip;

  /// No description provided for @bookingLocationLoading.
  ///
  /// In en, this message translates to:
  /// **'Location is still loading'**
  String get bookingLocationLoading;

  /// No description provided for @bookingOngoingTrip.
  ///
  /// In en, this message translates to:
  /// **'Ongoing trip'**
  String get bookingOngoingTrip;

  /// No description provided for @bookingPickDestination.
  ///
  /// In en, this message translates to:
  /// **'Please search or pick a destination'**
  String get bookingPickDestination;

  /// No description provided for @bookingRechargeRequired.
  ///
  /// In en, this message translates to:
  /// **'Recharge required'**
  String get bookingRechargeRequired;

  /// No description provided for @bookingRechargeToContinue.
  ///
  /// In en, this message translates to:
  /// **'Recharge to continue requesting trips.'**
  String get bookingRechargeToContinue;

  /// No description provided for @bookingRecharge.
  ///
  /// In en, this message translates to:
  /// **'Recharge'**
  String get bookingRecharge;

  /// No description provided for @bookingStayHere.
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get bookingStayHere;

  /// No description provided for @bookingActiveTripComplete.
  ///
  /// In en, this message translates to:
  /// **'You already have an active trip. Complete or cancel it first.'**
  String get bookingActiveTripComplete;

  /// No description provided for @bookingActiveTripTrack.
  ///
  /// In en, this message translates to:
  /// **'You already have an active trip. Would you like to track it?'**
  String get bookingActiveTripTrack;

  /// No description provided for @bookingWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'Your wallet balance is EGP {balance}. '**
  String bookingWalletBalance(String balance);

  /// No description provided for @tripAddComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)'**
  String get tripAddComment;

  /// No description provided for @tripCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this trip?'**
  String get tripCancelConfirmBody;

  /// No description provided for @tripBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get tripBackToHome;

  /// No description provided for @tripCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get tripCancelRequest;

  /// No description provided for @tripCancelTrip.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip'**
  String get tripCancelTrip;

  /// No description provided for @tripCancelTripQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip?'**
  String get tripCancelTripQ;

  /// No description provided for @tripCancelledByRider.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by rider'**
  String get tripCancelledByRider;

  /// No description provided for @tripDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get tripDestination;

  /// No description provided for @tripDriverOnWay.
  ///
  /// In en, this message translates to:
  /// **'Driver on the way'**
  String get tripDriverOnWay;

  /// No description provided for @tripDriverArrived.
  ///
  /// In en, this message translates to:
  /// **'Your driver has arrived'**
  String get tripDriverArrived;

  /// No description provided for @tripDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get tripDriver;

  /// No description provided for @tripKeepSearching.
  ///
  /// In en, this message translates to:
  /// **'Keep searching'**
  String get tripKeepSearching;

  /// No description provided for @tripLookingForDriver.
  ///
  /// In en, this message translates to:
  /// **'Looking for a driver…'**
  String get tripLookingForDriver;

  /// No description provided for @tripNoDriversNearby.
  ///
  /// In en, this message translates to:
  /// **'No drivers found nearby'**
  String get tripNoDriversNearby;

  /// No description provided for @tripNoKeepIt.
  ///
  /// In en, this message translates to:
  /// **'No, keep it'**
  String get tripNoKeepIt;

  /// No description provided for @tripOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way to your destination'**
  String get tripOnTheWay;

  /// No description provided for @tripPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get tripPickup;

  /// No description provided for @tripPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate: {plate}'**
  String tripPlate(String plate);

  /// No description provided for @tripRateYourDriver.
  ///
  /// In en, this message translates to:
  /// **'Rate your driver'**
  String get tripRateYourDriver;

  /// No description provided for @tripCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String tripCancelReason(String reason);

  /// No description provided for @tripSharePin.
  ///
  /// In en, this message translates to:
  /// **'Share this PIN with your driver'**
  String get tripSharePin;

  /// No description provided for @tripSubmitRating.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get tripSubmitRating;

  /// No description provided for @tripThanksFeedback.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback!'**
  String get tripThanksFeedback;

  /// No description provided for @tripCancelled.
  ///
  /// In en, this message translates to:
  /// **'Trip cancelled'**
  String get tripCancelled;

  /// No description provided for @tripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Trip completed'**
  String get tripCompleted;

  /// No description provided for @tripYesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get tripYesCancel;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Rider Profile'**
  String get profileTitle;

  /// No description provided for @profileFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Za2zo2a Rider'**
  String get profileFallbackTitle;

  /// No description provided for @profileSectionPersonal.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL INFORMATION'**
  String get profileSectionPersonal;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get profileEmail;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get profilePhone;

  /// No description provided for @profileRating.
  ///
  /// In en, this message translates to:
  /// **'RATING'**
  String get profileRating;

  /// No description provided for @profileTotalTrips.
  ///
  /// In en, this message translates to:
  /// **'TOTAL TRIPS'**
  String get profileTotalTrips;

  /// No description provided for @profilePhotoUploadError.
  ///
  /// In en, this message translates to:
  /// **'Could not upload photo: {error}'**
  String profilePhotoUploadError(String error);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ride History'**
  String get historyTitle;

  /// No description provided for @historyRecentTrips.
  ///
  /// In en, this message translates to:
  /// **'Recent Trips'**
  String get historyRecentTrips;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your completed rides will show up here. Book your first trip to get started!'**
  String get historyEmptyMessage;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your Home, Work or any place you visit often for quicker trip booking.'**
  String get savedEmptyMessage;

  /// No description provided for @savedChangeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get savedChangeLocation;

  /// No description provided for @savedRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get savedRename;

  /// No description provided for @savedDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get savedDelete;

  /// No description provided for @savedDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete location?'**
  String get savedDeleteTitle;

  /// No description provided for @savedDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{label}\" from your saved places?'**
  String savedDeleteBody(String label);

  /// No description provided for @savedRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename location'**
  String get savedRenameTitle;

  /// No description provided for @savedLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get savedLabel;

  /// No description provided for @savedAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get savedAdd;

  /// No description provided for @saveLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this location?'**
  String get saveLocationTitle;

  /// No description provided for @saveLocationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get saveLocationOther;

  /// No description provided for @saveLocationLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Label (e.g. Gym, Mom’s house)'**
  String get saveLocationLabelHint;

  /// No description provided for @saveLocationSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get saveLocationSkip;

  /// No description provided for @pickDestinationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick destination'**
  String get pickDestinationTitle;

  /// No description provided for @pickConfirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get pickConfirmLocation;

  /// No description provided for @pickTapToPick.
  ///
  /// In en, this message translates to:
  /// **'Tap on the map to pick'**
  String get pickTapToPick;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @editChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get editChangePhoto;

  /// No description provided for @editPhotoError.
  ///
  /// In en, this message translates to:
  /// **'Could not upload photo. Please try again.'**
  String get editPhotoError;

  /// No description provided for @editAllRequired.
  ///
  /// In en, this message translates to:
  /// **'All fields are required.'**
  String get editAllRequired;

  /// No description provided for @editSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editSaveChanges;

  /// No description provided for @editGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get editGenericError;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTitle;

  /// No description provided for @walletBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'BALANCE'**
  String get walletBalanceLabel;

  /// No description provided for @walletRechargeBalance.
  ///
  /// In en, this message translates to:
  /// **'RECHARGE BALANCE'**
  String get walletRechargeBalance;

  /// No description provided for @walletRecharge.
  ///
  /// In en, this message translates to:
  /// **'RECHARGE'**
  String get walletRecharge;

  /// No description provided for @walletMobileWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile Wallet'**
  String get walletMobileWallet;

  /// No description provided for @walletCustomAmount.
  ///
  /// In en, this message translates to:
  /// **'Custom amount ({currency})'**
  String walletCustomAmount(String currency);

  /// No description provided for @walletInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get walletInvalidAmount;

  /// No description provided for @walletRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get walletRecentTransactions;

  /// No description provided for @walletNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get walletNoTransactions;

  /// No description provided for @walletPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment could not be started. Please try again.'**
  String get walletPaymentFailed;

  /// No description provided for @walletPaymentNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Payment was not completed.'**
  String get walletPaymentNotCompleted;

  /// No description provided for @walletRechargedMsg.
  ///
  /// In en, this message translates to:
  /// **'Recharged {currency} {amount} — new balance '**
  String walletRechargedMsg(String currency, String amount);

  /// Driver profile screen app bar title
  ///
  /// In en, this message translates to:
  /// **'Profile & Account'**
  String get driverProfileTitle;

  /// Driver button to swap into the rider app
  ///
  /// In en, this message translates to:
  /// **'Switch to Rider'**
  String get driverSwitchToRider;

  /// Driver sign out button, uppercase
  ///
  /// In en, this message translates to:
  /// **'SIGN OUT'**
  String get driverSignOut;

  /// Driver vehicle card header, uppercase
  ///
  /// In en, this message translates to:
  /// **'CURRENT VEHICLE'**
  String get driverCurrentVehicle;

  /// Empty state on the driver vehicle card
  ///
  /// In en, this message translates to:
  /// **'Tap to add vehicle'**
  String get driverTapToAddVehicle;

  /// Snackbar when a driver document/photo upload fails
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String driverUploadFailed(String error);

  /// Default chat screen title
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// Chat text field placeholder
  ///
  /// In en, this message translates to:
  /// **'Message…'**
  String get chatInputHint;

  /// Shown under the name when the other party is typing
  ///
  /// In en, this message translates to:
  /// **'typing…'**
  String get chatTyping;

  /// Empty chat state
  ///
  /// In en, this message translates to:
  /// **'No messages yet — say hello 👋'**
  String get chatEmpty;

  /// Button to page older chat history
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get chatLoadEarlier;

  /// Read-only banner replacing the input once the trip is over
  ///
  /// In en, this message translates to:
  /// **'Chat closed — trip ended'**
  String get chatClosedTripEnded;

  /// Reassuring lock message shown to the rider when moderation flags the chat
  ///
  /// In en, this message translates to:
  /// **'This chat has been closed for your safety. Our team is reviewing this trip.'**
  String get chatSafetyClosedRider;

  /// Label/preview for a voice note
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get chatVoiceMessage;

  /// Label/preview for an image message
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// Shown while a voice note is being recorded
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get chatRecording;

  /// Hint while holding to record
  ///
  /// In en, this message translates to:
  /// **'Slide to cancel'**
  String get chatSlideToCancel;

  /// Shown on a failed message bubble
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get chatTapToRetry;

  /// Shown when mic permission is denied
  ///
  /// In en, this message translates to:
  /// **'Microphone access is needed to record voice notes. Enable it in Settings.'**
  String get chatMicPermission;

  /// Image source option
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get chatSourceCamera;

  /// Image source option
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get chatSourceGallery;

  /// Title of the image source picker sheet
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get chatSendImageTitle;

  /// Title of the mandatory driver safety selfie screen
  ///
  /// In en, this message translates to:
  /// **'Identity check required'**
  String get safetyCheckTitle;

  /// Explanation on the driver safety selfie screen
  ///
  /// In en, this message translates to:
  /// **'For everyone\'s safety, we need to confirm it\'s really you before you continue. Please take a quick selfie.'**
  String get safetyCheckBody;

  /// Countdown label
  ///
  /// In en, this message translates to:
  /// **'Time left: {time}'**
  String safetyCheckTimeLeft(String time);

  /// Camera capture button
  ///
  /// In en, this message translates to:
  /// **'Take selfie'**
  String get safetyCheckTakeSelfie;

  /// Retake the selfie
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get safetyCheckRetake;

  /// Submit the captured selfie
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get safetyCheckSubmit;

  /// Upload in progress
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get safetyCheckUploading;

  /// Confirmation title after submit
  ///
  /// In en, this message translates to:
  /// **'Thanks — under review'**
  String get safetyCheckSubmittedTitle;

  /// Confirmation body after submit
  ///
  /// In en, this message translates to:
  /// **'Your identity check was submitted. Our team is reviewing it now.'**
  String get safetyCheckSubmittedBody;

  /// Dismiss the confirmation
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get safetyCheckContinue;

  /// Shown when camera permission is denied
  ///
  /// In en, this message translates to:
  /// **'Camera access is needed to complete this check. Enable it in Settings.'**
  String get safetyCheckCameraError;

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety & Emergency'**
  String get safetyTitle;

  /// No description provided for @safetyQuickActions.
  ///
  /// In en, this message translates to:
  /// **'QUICK ACTIONS'**
  String get safetyQuickActions;

  /// No description provided for @safetyCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Center'**
  String get safetyCenterTitle;

  /// No description provided for @safetyCenterSub.
  ///
  /// In en, this message translates to:
  /// **'Read our safety guide'**
  String get safetyCenterSub;

  /// No description provided for @safetyAudioRecord.
  ///
  /// In en, this message translates to:
  /// **'Audio Record'**
  String get safetyAudioRecord;

  /// No description provided for @safetyAudioRecordSub.
  ///
  /// In en, this message translates to:
  /// **'Securely record ride audio'**
  String get safetyAudioRecordSub;

  /// No description provided for @safetySosTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS EMERGENCY'**
  String get safetySosTitle;

  /// No description provided for @safetySosIntro.
  ///
  /// In en, this message translates to:
  /// **'Hold the button below to instantly send your live\nlocation to every trusted contact on WhatsApp.'**
  String get safetySosIntro;

  /// No description provided for @safetySosHold.
  ///
  /// In en, this message translates to:
  /// **'HOLD TO ACTIVATE SOS'**
  String get safetySosHold;

  /// No description provided for @safetyCall122.
  ///
  /// In en, this message translates to:
  /// **'CALL 122 NOW'**
  String get safetyCall122;

  /// No description provided for @safetySosStep1.
  ///
  /// In en, this message translates to:
  /// **'Hold the SOS button for a second'**
  String get safetySosStep1;

  /// No description provided for @safetySosStep2.
  ///
  /// In en, this message translates to:
  /// **'We grab your precise GPS location'**
  String get safetySosStep2;

  /// No description provided for @safetySosStep3.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp opens for every trusted contact, ready to send'**
  String get safetySosStep3;

  /// No description provided for @safetyHowSosWorks.
  ///
  /// In en, this message translates to:
  /// **'How SOS works'**
  String get safetyHowSosWorks;

  /// No description provided for @safetyLiveSharingActive.
  ///
  /// In en, this message translates to:
  /// **'Live Sharing Active'**
  String get safetyLiveSharingActive;

  /// No description provided for @safetyShareTripStatus.
  ///
  /// In en, this message translates to:
  /// **'Share Trip Status'**
  String get safetyShareTripStatus;

  /// No description provided for @safetyLiveSharingActiveSub.
  ///
  /// In en, this message translates to:
  /// **'Your live location updates automatically. Anyone with the link can follow along until you stop sharing.'**
  String get safetyLiveSharingActiveSub;

  /// No description provided for @safetyShareTripStatusSub.
  ///
  /// In en, this message translates to:
  /// **'Keep your loved ones informed with a live-updating link — pick who to send it to.'**
  String get safetyShareTripStatusSub;

  /// No description provided for @safetyStopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop Sharing'**
  String get safetyStopSharing;

  /// No description provided for @safetyShareWithFamily.
  ///
  /// In en, this message translates to:
  /// **'Share with Family'**
  String get safetyShareWithFamily;

  /// No description provided for @safetyEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get safetyEmergencyContacts;

  /// No description provided for @safetyAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get safetyAddNew;

  /// No description provided for @safetyNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No trusted contacts yet. Add at least one so SOS has\nsomeone to notify.'**
  String get safetyNoContacts;

  /// No description provided for @safetyRemoveContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove contact?'**
  String get safetyRemoveContactTitle;

  /// No description provided for @safetyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get safetyRemove;

  /// No description provided for @safetySendWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Send location on WhatsApp'**
  String get safetySendWhatsapp;

  /// No description provided for @safetyCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get safetyCall;

  /// No description provided for @safetyCouldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open that link'**
  String get safetyCouldNotOpenLink;

  /// No description provided for @safetyResources.
  ///
  /// In en, this message translates to:
  /// **'SAFETY RESOURCES'**
  String get safetyResources;

  /// No description provided for @safetyReportComplaint.
  ///
  /// In en, this message translates to:
  /// **'Report a complaint'**
  String get safetyReportComplaint;

  /// No description provided for @safetyHotline.
  ///
  /// In en, this message translates to:
  /// **'Hotline: 19970'**
  String get safetyHotline;

  /// No description provided for @safetyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Safety policy'**
  String get safetyPolicy;

  /// No description provided for @safetyInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance info'**
  String get safetyInsurance;

  /// No description provided for @safetyRemoveContactMsg.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer receive SOS alerts.'**
  String safetyRemoveContactMsg(String name);

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @cpAddTrusted.
  ///
  /// In en, this message translates to:
  /// **'Add trusted contact'**
  String get cpAddTrusted;

  /// No description provided for @cpChooseFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Choose from Contacts'**
  String get cpChooseFromContacts;

  /// No description provided for @cpEnterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter Manually'**
  String get cpEnterManually;

  /// No description provided for @cpEnterManuallySub.
  ///
  /// In en, this message translates to:
  /// **'Type the name and phone number'**
  String get cpEnterManuallySub;

  /// No description provided for @cpNoPhone.
  ///
  /// In en, this message translates to:
  /// **'That contact has no phone number.'**
  String get cpNoPhone;

  /// No description provided for @cpUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed contact'**
  String get cpUnnamed;

  /// No description provided for @cpPermDisabled.
  ///
  /// In en, this message translates to:
  /// **'Contacts permission is disabled. Enable it from app settings to pick a contact.'**
  String get cpPermDisabled;

  /// No description provided for @cpPermNeeded.
  ///
  /// In en, this message translates to:
  /// **'Contacts permission is needed to pick from your contacts.'**
  String get cpPermNeeded;

  /// No description provided for @cpOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get cpOpenSettings;

  /// No description provided for @vrRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Recording failed — no audio captured.'**
  String get vrRecordFailed;

  /// No description provided for @vrShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Ride recording — Za2zo2a'**
  String get vrShareSubject;

  /// No description provided for @vrRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get vrRecording;

  /// No description provided for @vrStopSend.
  ///
  /// In en, this message translates to:
  /// **'Stop & Send'**
  String get vrStopSend;

  /// No description provided for @vrUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading recording…'**
  String get vrUploading;

  /// No description provided for @vrUploaded.
  ///
  /// In en, this message translates to:
  /// **'Recording uploaded'**
  String get vrUploaded;

  /// No description provided for @vrAddContactHint.
  ///
  /// In en, this message translates to:
  /// **'Add a trusted contact to send it to, or share it with anyone.'**
  String get vrAddContactHint;

  /// No description provided for @vrWhoReceive.
  ///
  /// In en, this message translates to:
  /// **'Who should receive this recording?'**
  String get vrWhoReceive;

  /// No description provided for @vrShareElse.
  ///
  /// In en, this message translates to:
  /// **'Share with someone else'**
  String get vrShareElse;

  /// No description provided for @ecTrustedContact.
  ///
  /// In en, this message translates to:
  /// **'Trusted contact'**
  String get ecTrustedContact;

  /// No description provided for @ecEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit trusted contact'**
  String get ecEditTitle;

  /// No description provided for @ecName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get ecName;

  /// No description provided for @ecPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get ecPhone;

  /// No description provided for @ecRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation (optional)'**
  String get ecRelation;

  /// No description provided for @ecRelationHint.
  ///
  /// In en, this message translates to:
  /// **'Wife, Brother, Friend…'**
  String get ecRelationHint;

  /// No description provided for @ecAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get ecAddContact;

  /// No description provided for @daTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get daTitle;

  /// No description provided for @daBody.
  ///
  /// In en, this message translates to:
  /// **'This is permanent. Your account, trips and data will be removed and cannot be recovered.'**
  String get daBody;

  /// No description provided for @daConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get daConfirmPassword;

  /// No description provided for @daPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get daPasswordRequired;

  /// No description provided for @daDeletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get daDeletePermanently;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @roleDriverSub.
  ///
  /// In en, this message translates to:
  /// **'Drive and earn money'**
  String get roleDriverSub;

  /// No description provided for @roleActivePartner.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE PARTNER'**
  String get roleActivePartner;

  /// No description provided for @roleRider.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get roleRider;

  /// No description provided for @roleRiderSub.
  ///
  /// In en, this message translates to:
  /// **'Book rides easily'**
  String get roleRiderSub;

  /// No description provided for @roleTerms.
  ///
  /// In en, this message translates to:
  /// **'BY CONTINUING YOU AGREE TO THE TERMS OF SERVICE'**
  String get roleTerms;

  /// No description provided for @roleChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Role'**
  String get roleChooseTitle;

  /// No description provided for @roleChooseSub.
  ///
  /// In en, this message translates to:
  /// **'How would you like to use Za2zo2a today?'**
  String get roleChooseSub;

  /// No description provided for @tdTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get tdTitle;

  /// No description provided for @tdNotFound.
  ///
  /// In en, this message translates to:
  /// **'Trip not found'**
  String get tdNotFound;

  /// No description provided for @tdCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tdCancelled;

  /// No description provided for @tdCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tdCompleted;

  /// No description provided for @tdDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get tdDate;

  /// No description provided for @tdDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get tdDistance;

  /// No description provided for @tdRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get tdRoute;

  /// No description provided for @tdDropoff.
  ///
  /// In en, this message translates to:
  /// **'Drop-off'**
  String get tdDropoff;

  /// No description provided for @tdPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get tdPeople;

  /// No description provided for @vrUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String vrUploadFailed(String error);

  /// No description provided for @cpPickFromList.
  ///
  /// In en, this message translates to:
  /// **'Pick from your phone\'s contact list'**
  String get cpPickFromList;

  /// No description provided for @cpCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your contacts. Please try again.'**
  String get cpCouldNotOpen;

  /// No description provided for @walletStillConfirming.
  ///
  /// In en, this message translates to:
  /// **'Still confirming your payment — your balance updates automatically once it clears.'**
  String get walletStillConfirming;

  /// No description provided for @walletNegativeBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance is negative — recharge to keep requesting trips.'**
  String get walletNegativeBalance;

  /// No description provided for @walletCardMethod.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get walletCardMethod;

  /// No description provided for @vrMicRequired.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is required to record audio. Check the app\'s microphone permission in Settings.'**
  String get vrMicRequired;

  /// No description provided for @vrStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start recording: {error}'**
  String vrStartFailed(String error);

  /// No description provided for @dsuTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver Sign Up'**
  String get dsuTitle;

  /// No description provided for @dsuYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get dsuYourDetails;

  /// No description provided for @dsuPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (01XXXXXXXXX)'**
  String get dsuPhoneHint;

  /// No description provided for @dsuEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get dsuEmailHint;

  /// No description provided for @dsuLicenseVehicle.
  ///
  /// In en, this message translates to:
  /// **'License & vehicle'**
  String get dsuLicenseVehicle;

  /// No description provided for @dsuLicenseNumber.
  ///
  /// In en, this message translates to:
  /// **'License Number'**
  String get dsuLicenseNumber;

  /// No description provided for @dsuMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get dsuMake;

  /// No description provided for @dsuModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get dsuModel;

  /// No description provided for @dsuColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get dsuColor;

  /// No description provided for @dsuYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get dsuYear;

  /// No description provided for @dsuPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate Number'**
  String get dsuPlate;

  /// No description provided for @dsuCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Driver Account'**
  String get dsuCreateAccount;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
