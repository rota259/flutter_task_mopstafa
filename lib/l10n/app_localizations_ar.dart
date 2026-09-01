// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Za2zo2a';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionRetry => 'حاول تاني';

  @override
  String get actionConfirm => 'تأكيد';

  @override
  String get actionDone => 'تم';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSectionPreferences => 'التفضيلات';

  @override
  String get settingsSectionSavedLocations => 'الأماكن المحفوظة';

  @override
  String get settingsDarkMode => 'الوضع الليلي';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsManageSavedPlaces => 'إدارة الأماكن المحفوظة';

  @override
  String get settingsManageSavedPlacesSubtitle => 'البيت والشغل وأماكن تانية';

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String settingsVersion(String version, String build) {
    return 'ZA2ZO2A الإصدار $version (بناء $build)';
  }

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get fallbackUserName => 'مستخدم';

  @override
  String get driverProfileTitle => 'الحساب والملف الشخصي';

  @override
  String get driverSwitchToRider => 'حوّل لحساب الراكب';

  @override
  String get driverSignOut => 'تسجيل الخروج';

  @override
  String get driverCurrentVehicle => 'السيارة الحالية';

  @override
  String get driverTapToAddVehicle => 'اضغط لإضافة سيارة';

  @override
  String driverUploadFailed(String error) {
    return 'فشل رفع الملف: $error';
  }

  @override
  String get chatTitle => 'المحادثة';

  @override
  String get chatInputHint => 'اكتب رسالة…';

  @override
  String get chatTyping => 'بيكتب…';

  @override
  String get chatEmpty => 'لسه مفيش رسايل — سلّم عليه 👋';

  @override
  String get chatLoadEarlier => 'عرض الرسايل الأقدم';

  @override
  String get chatClosedTripEnded => 'المحادثة اتقفلت — الرحلة خلصت';

  @override
  String get chatSafetyClosedRider =>
      'تم إغلاق هذه المحادثة من أجل سلامتك، وفريقنا بيراجع الرحلة دي.';

  @override
  String get chatVoiceMessage => 'رسالة صوتية';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get chatRecording => 'بيسجل…';

  @override
  String get chatSlideToCancel => 'اسحب للإلغاء';

  @override
  String get chatTapToRetry => 'اضغط للمحاولة تاني';

  @override
  String get chatMicPermission =>
      'لازم تسمح بالوصول للميكروفون عشان تسجّل رسايل صوتية. فعّله من الإعدادات.';

  @override
  String get chatSourceCamera => 'الكاميرا';

  @override
  String get chatSourceGallery => 'المعرض';

  @override
  String get chatSendImageTitle => 'ابعت صورة';

  @override
  String get safetyCheckTitle => 'مطلوب التحقق من الهوية';

  @override
  String get safetyCheckBody =>
      'من أجل سلامة الجميع، محتاجين نتأكد إنك فعلاً إنت قبل ما تكمّل. من فضلك صوّر سيلفي سريع.';

  @override
  String safetyCheckTimeLeft(String time) {
    return 'الوقت المتبقّي: $time';
  }

  @override
  String get safetyCheckTakeSelfie => 'صوّر سيلفي';

  @override
  String get safetyCheckRetake => 'صوّر تاني';

  @override
  String get safetyCheckSubmit => 'إرسال';

  @override
  String get safetyCheckUploading => 'جاري الإرسال…';

  @override
  String get safetyCheckSubmittedTitle => 'شكرًا — تحت المراجعة';

  @override
  String get safetyCheckSubmittedBody =>
      'تم إرسال التحقق من هويتك، وفريقنا بيراجعه دلوقتي.';

  @override
  String get safetyCheckContinue => 'متابعة';

  @override
  String get safetyCheckCameraError =>
      'لازم تسمح بالوصول للكاميرا عشان تكمّل الخطوة دي. فعّلها من الإعدادات.';
}
