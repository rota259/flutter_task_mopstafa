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
}
