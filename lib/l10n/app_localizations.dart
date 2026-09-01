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
