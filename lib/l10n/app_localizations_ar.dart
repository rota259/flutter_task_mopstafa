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
  String get authWelcomeBack => 'أهلاً بعودتك';

  @override
  String get authLoginSubtitle => 'سجّل الدخول إلى حسابك في Za2zo2a';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authEmailAddressHint => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authPasswordHint => 'أدخل كلمة المرور';

  @override
  String get authLogin => 'تسجيل الدخول';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authSignUpButton => 'إنشاء حساب';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authBecomeDriver => 'سجّل كسائق';

  @override
  String get authNoAccountPrompt => 'ليس لديك حساب؟ ';

  @override
  String get authHaveAccountPrompt => 'لديك حساب بالفعل؟ ';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authSignupSubtitle => 'سجّل لحجز الرحلات';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authPhoneHint => 'رقم الهاتف (01XXXXXXXXX)';

  @override
  String get otpVerifyTitle => 'تأكيد بريدك الإلكتروني';

  @override
  String get otpSentTo => 'أرسلنا رمزًا من 6 أرقام إلى';

  @override
  String get otpVerify => 'تأكيد';

  @override
  String get otpResendCode => 'إعادة إرسال الرمز';

  @override
  String otpResendIn(String time) {
    return 'إعادة الإرسال خلال $time';
  }

  @override
  String get otpSending => 'جارٍ الإرسال…';

  @override
  String get otpNewCodeSent => 'تم إرسال رمز جديد إلى بريدك.';

  @override
  String get otpResendFailed => 'تعذّر إعادة إرسال الرمز. حاول مرة أخرى.';

  @override
  String homeGreeting(String name) {
    return 'أهلاً يا $name!';
  }

  @override
  String get homeGuestName => 'صديقي';

  @override
  String get homeWhereToGo => 'إلى أين تريد الذهاب؟';

  @override
  String get homeEnterDestination => 'أدخل الوجهة';

  @override
  String get homeSavedHome => 'المنزل';

  @override
  String get homeSetHomeAddress => 'حدّد عنوان المنزل';

  @override
  String get homeSavedWork => 'العمل';

  @override
  String get homeSetWorkAddress => 'حدّد عنوان العمل';

  @override
  String homeRating(String rating) {
    return 'التقييم $rating';
  }

  @override
  String get drawerPayments => 'المدفوعات';

  @override
  String get drawerNotifications => 'الإشعارات';

  @override
  String get drawerAccount => 'الحساب';

  @override
  String get drawerTripHistory => 'سجل الرحلات';

  @override
  String get drawerBecomeDriver => 'سجّل كسائق';

  @override
  String get drawerHelpSupport => 'المساعدة والدعم';

  @override
  String get drawerEarnWithUs => 'اكسب معنا';

  @override
  String get drawerNew => 'جديد';

  @override
  String get drawerSafetyCenter => 'مركز الأمان';

  @override
  String get drawerSafetyServices => 'خدمات الأمان';

  @override
  String get drawerCallEmergencyContacts => 'اتصل بجهات الطوارئ';

  @override
  String get drawerCall122 => 'اتصل بـ 122';

  @override
  String get drawerSafetySupport => 'دعم الأمان';

  @override
  String get notifInbox => 'الوارد';

  @override
  String get notifEmptyTitle => 'لا إشعارات بعد';

  @override
  String get notifEmptyMessage =>
      'تحديثات الرحلات والعروض وتنبيهات الأمان ستظهر هنا.';

  @override
  String get searchWhereTo => 'إلى أين؟';

  @override
  String get searchSetHomeAddress => 'تحديد عنوان المنزل';

  @override
  String get searchSetWorkAddress => 'تحديد عنوان العمل';

  @override
  String get searchHint => 'ابحث عن أماكن في مصر…';

  @override
  String get searchPickOnMap => 'اختر على الخريطة';

  @override
  String get searchPickOnMapSubtitle => 'اضغط لاختيار موقع على الخريطة';

  @override
  String get searchSavedPlaces => 'الأماكن المحفوظة';

  @override
  String get searchUnavailable =>
      'البحث غير متاح مؤقتًا. حاول مرة أخرى بعد قليل.';

  @override
  String get searchPrompt => 'ابحث عن مدينة أو شارع أو معلم في مصر.';

  @override
  String get pinnedLocation => 'موقع محدد';

  @override
  String get bookingConfirmRequest => 'تأكيد وطلب الرحلة';

  @override
  String get bookingEstimatedFare => 'الأجرة التقديرية';

  @override
  String get bookingGoToTrip => 'اذهب إلى الرحلة';

  @override
  String get bookingLocationLoading => 'الموقع لا يزال يُحمّل';

  @override
  String get bookingOngoingTrip => 'رحلة جارية';

  @override
  String get bookingPickDestination => 'من فضلك ابحث أو اختر وجهة';

  @override
  String get bookingRechargeRequired => 'الشحن مطلوب';

  @override
  String get bookingRechargeToContinue => 'اشحن رصيدك لمواصلة طلب الرحلات.';

  @override
  String get bookingRecharge => 'شحن';

  @override
  String get bookingStayHere => 'ابقَ هنا';

  @override
  String get bookingActiveTripComplete =>
      'لديك رحلة نشطة بالفعل. أكملها أو ألغِها أولاً.';

  @override
  String get bookingActiveTripTrack => 'لديك رحلة نشطة بالفعل. هل تريد تتبعها؟';

  @override
  String bookingWalletBalance(String balance) {
    return 'رصيد محفظتك EGP $balance. ';
  }

  @override
  String get tripAddComment => 'أضف تعليقًا (اختياري)';

  @override
  String get tripCancelConfirmBody => 'هل أنت متأكد أنك تريد إلغاء هذه الرحلة؟';

  @override
  String get tripBackToHome => 'العودة للرئيسية';

  @override
  String get tripCancelRequest => 'إلغاء الطلب';

  @override
  String get tripCancelTrip => 'إلغاء الرحلة';

  @override
  String get tripCancelTripQ => 'إلغاء الرحلة؟';

  @override
  String get tripCancelledByRider => 'أُلغيت من الراكب';

  @override
  String get tripDestination => 'الوجهة';

  @override
  String get tripDriverOnWay => 'السائق في الطريق';

  @override
  String get tripDriverArrived => 'السائق وصل — في انتظارك';

  @override
  String get tripDriver => 'السائق';

  @override
  String get tripKeepSearching => 'استمر في البحث';

  @override
  String get tripLookingForDriver => 'جارٍ البحث عن سائق…';

  @override
  String get tripNoDriversNearby => 'لا يوجد سائقون قريبون';

  @override
  String get tripNoKeepIt => 'لا، احتفظ بها';

  @override
  String get tripOnTheWay => 'في الطريق إلى وجهتك';

  @override
  String get tripPickup => 'الانطلاق';

  @override
  String tripPlate(String plate) {
    return 'اللوحة: $plate';
  }

  @override
  String get tripRateYourDriver => 'قيّم سائقك';

  @override
  String tripCancelReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get tripSharePin => 'شارك هذا الرمز مع سائقك';

  @override
  String get tripSubmitRating => 'إرسال التقييم';

  @override
  String get tripThanksFeedback => 'شكرًا على ملاحظاتك!';

  @override
  String get tripCancelled => 'أُلغيت الرحلة';

  @override
  String get tripCompleted => 'اكتملت الرحلة';

  @override
  String get tripYesCancel => 'نعم، ألغِ';

  @override
  String get profileTitle => 'ملف الراكب';

  @override
  String get profileFallbackTitle => 'راكب Za2zo2a';

  @override
  String get profileSectionPersonal => 'المعلومات الشخصية';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profilePhone => 'رقم الهاتف';

  @override
  String get profileRating => 'التقييم';

  @override
  String get profileTotalTrips => 'إجمالي الرحلات';

  @override
  String profilePhotoUploadError(String error) {
    return 'تعذّر رفع الصورة: $error';
  }

  @override
  String get historyTitle => 'سجل الرحلات';

  @override
  String get historyRecentTrips => 'الرحلات الأخيرة';

  @override
  String get historyEmptyTitle => 'لا رحلات بعد';

  @override
  String get historyEmptyMessage =>
      'رحلاتك المكتملة هتظهر هنا. احجز أول رحلة عشان تبدأ!';

  @override
  String get savedEmptyTitle => 'لا أماكن محفوظة بعد';

  @override
  String get savedEmptyMessage =>
      'أضف المنزل أو العمل أو أي مكان بتزوره كتير لحجز أسرع.';

  @override
  String get savedChangeLocation => 'تغيير الموقع';

  @override
  String get savedRename => 'إعادة تسمية';

  @override
  String get savedDelete => 'حذف';

  @override
  String get savedDeleteTitle => 'حذف المكان؟';

  @override
  String savedDeleteBody(String label) {
    return 'إزالة \"$label\" من أماكنك المحفوظة؟';
  }

  @override
  String get savedRenameTitle => 'إعادة تسمية المكان';

  @override
  String get savedLabel => 'التسمية';

  @override
  String get savedAdd => 'إضافة';

  @override
  String get saveLocationTitle => 'حفظ هذا المكان؟';

  @override
  String get saveLocationOther => 'أخرى';

  @override
  String get saveLocationLabelHint => 'التسمية (مثل: الجيم، بيت ماما)';

  @override
  String get saveLocationSkip => 'تخطّي';

  @override
  String get pickDestinationTitle => 'اختر الوجهة';

  @override
  String get pickConfirmLocation => 'تأكيد الموقع';

  @override
  String get pickTapToPick => 'اضغط على الخريطة للاختيار';

  @override
  String get editProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get editChangePhoto => 'تغيير الصورة';

  @override
  String get editPhotoError => 'تعذّر رفع الصورة. حاول مرة أخرى.';

  @override
  String get editAllRequired => 'كل الحقول مطلوبة.';

  @override
  String get editSaveChanges => 'حفظ التغييرات';

  @override
  String get editGenericError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get walletTitle => 'المحفظة';

  @override
  String get walletBalanceLabel => 'الرصيد';

  @override
  String get walletRechargeBalance => 'شحن الرصيد';

  @override
  String get walletRecharge => 'شحن';

  @override
  String get walletMobileWallet => 'محفظة موبايل';

  @override
  String walletCustomAmount(String currency) {
    return 'مبلغ مخصص ($currency)';
  }

  @override
  String get walletInvalidAmount => 'أدخل مبلغًا صحيحًا';

  @override
  String get walletRecentTransactions => 'أحدث المعاملات';

  @override
  String get walletNoTransactions => 'لا معاملات بعد';

  @override
  String get walletPaymentFailed => 'تعذّر بدء الدفع. حاول مرة أخرى.';

  @override
  String get walletPaymentNotCompleted => 'لم يكتمل الدفع.';

  @override
  String walletRechargedMsg(String currency, String amount) {
    return 'تم شحن $currency $amount — الرصيد الجديد ';
  }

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

  @override
  String get safetyTitle => 'الأمان والطوارئ';

  @override
  String get safetyQuickActions => 'إجراءات سريعة';

  @override
  String get safetyCenterTitle => 'مركز الأمان';

  @override
  String get safetyCenterSub => 'اقرأ دليل الأمان';

  @override
  String get safetyAudioRecord => 'تسجيل صوتي';

  @override
  String get safetyAudioRecordSub => 'سجّل صوت الرحلة بأمان';

  @override
  String get safetySosTitle => 'استغاثة طوارئ';

  @override
  String get safetySosIntro =>
      'اضغط مطولًا على الزر بالأسفل لإرسال موقعك المباشر فورًا\nإلى كل جهة اتصال موثوقة على واتساب.';

  @override
  String get safetySosHold => 'اضغط مطولًا لتفعيل الاستغاثة';

  @override
  String get safetyCall122 => 'اتصل بـ 122 الآن';

  @override
  String get safetySosStep1 => 'اضغط زر الاستغاثة لثانية';

  @override
  String get safetySosStep2 => 'نلتقط موقعك الدقيق عبر GPS';

  @override
  String get safetySosStep3 => 'يفتح واتساب لكل جهة موثوقة، جاهزًا للإرسال';

  @override
  String get safetyHowSosWorks => 'كيف تعمل الاستغاثة';

  @override
  String get safetyLiveSharingActive => 'المشاركة المباشرة مُفعّلة';

  @override
  String get safetyShareTripStatus => 'مشاركة حالة الرحلة';

  @override
  String get safetyLiveSharingActiveSub =>
      'يتحدّث موقعك المباشر تلقائيًا. أي شخص لديه الرابط يقدر يتابعك لحد ما توقف المشاركة.';

  @override
  String get safetyShareTripStatusSub =>
      'خلّي أحباءك على اطلاع برابط بيتحدّث لحظيًا — اختار مين تبعتهوله.';

  @override
  String get safetyStopSharing => 'إيقاف المشاركة';

  @override
  String get safetyShareWithFamily => 'مشاركة مع العائلة';

  @override
  String get safetyEmergencyContacts => 'جهات اتصال الطوارئ';

  @override
  String get safetyAddNew => 'إضافة جديد';

  @override
  String get safetyNoContacts =>
      'لا توجد جهات موثوقة بعد. أضف واحدة على الأقل حتى يكون للاستغاثة\nمن تُبلغه.';

  @override
  String get safetyRemoveContactTitle => 'إزالة جهة الاتصال؟';

  @override
  String get safetyRemove => 'إزالة';

  @override
  String get safetySendWhatsapp => 'إرسال الموقع على واتساب';

  @override
  String get safetyCall => 'اتصال';

  @override
  String get safetyCouldNotOpenLink => 'تعذّر فتح هذا الرابط';

  @override
  String get safetyResources => 'موارد الأمان';

  @override
  String get safetyReportComplaint => 'الإبلاغ عن شكوى';

  @override
  String get safetyHotline => 'الخط الساخن: 19970';

  @override
  String get safetyPolicy => 'سياسة الأمان';

  @override
  String get safetyInsurance => 'معلومات التأمين';

  @override
  String safetyRemoveContactMsg(String name) {
    return 'لن يتلقى $name تنبيهات الاستغاثة بعد الآن.';
  }

  @override
  String get actionContinue => 'متابعة';

  @override
  String get cpAddTrusted => 'إضافة جهة موثوقة';

  @override
  String get cpChooseFromContacts => 'اختيار من جهات الاتصال';

  @override
  String get cpEnterManually => 'إدخال يدوي';

  @override
  String get cpEnterManuallySub => 'اكتب الاسم ورقم الهاتف';

  @override
  String get cpNoPhone => 'جهة الاتصال دي ملهاش رقم هاتف.';

  @override
  String get cpUnnamed => 'جهة اتصال بدون اسم';

  @override
  String get cpPermDisabled =>
      'إذن الوصول لجهات الاتصال معطّل. فعّله من إعدادات التطبيق لاختيار جهة اتصال.';

  @override
  String get cpPermNeeded => 'محتاج إذن الوصول لجهات الاتصال عشان تختار منها.';

  @override
  String get cpOpenSettings => 'فتح الإعدادات';

  @override
  String get vrRecordFailed => 'فشل التسجيل — لم يُلتقط أي صوت.';

  @override
  String get vrShareSubject => 'تسجيل الرحلة — Za2zo2a';

  @override
  String get vrRecording => 'جارٍ التسجيل…';

  @override
  String get vrStopSend => 'إيقاف وإرسال';

  @override
  String get vrUploading => 'جارٍ رفع التسجيل…';

  @override
  String get vrUploaded => 'تم رفع التسجيل';

  @override
  String get vrAddContactHint =>
      'أضف جهة موثوقة لإرساله إليها، أو شاركه مع أي شخص.';

  @override
  String get vrWhoReceive => 'مين يستلم التسجيل ده؟';

  @override
  String get vrShareElse => 'مشاركة مع شخص آخر';

  @override
  String get ecTrustedContact => 'جهة موثوقة';

  @override
  String get ecEditTitle => 'تعديل جهة موثوقة';

  @override
  String get ecName => 'الاسم';

  @override
  String get ecPhone => 'رقم الهاتف';

  @override
  String get ecRelation => 'صلة القرابة (اختياري)';

  @override
  String get ecRelationHint => 'زوجة، أخ، صديق…';

  @override
  String get ecAddContact => 'إضافة جهة';

  @override
  String get daTitle => 'حذف الحساب؟';

  @override
  String get daBody =>
      'هذا الإجراء نهائي. سيتم حذف حسابك ورحلاتك وبياناتك ولا يمكن استرجاعها.';

  @override
  String get daConfirmPassword => 'أكّد كلمة المرور';

  @override
  String get daPasswordRequired => 'كلمة المرور مطلوبة';

  @override
  String get daDeletePermanently => 'حذف نهائي';

  @override
  String get roleDriver => 'سائق';

  @override
  String get roleDriverSub => 'قُد واكسب المال';

  @override
  String get roleActivePartner => 'شريك نشط';

  @override
  String get roleRider => 'راكب';

  @override
  String get roleRiderSub => 'احجز رحلاتك بسهولة';

  @override
  String get roleTerms => 'بالمتابعة أنت توافق على شروط الخدمة';

  @override
  String get roleChooseTitle => 'اختر دورك';

  @override
  String get roleChooseSub => 'كيف تحب تستخدم Za2zo2a اليوم؟';

  @override
  String get tdTitle => 'تفاصيل الرحلة';

  @override
  String get tdNotFound => 'الرحلة غير موجودة';

  @override
  String get tdCancelled => 'ملغاة';

  @override
  String get tdCompleted => 'مكتملة';

  @override
  String get tdDate => 'التاريخ';

  @override
  String get tdDistance => 'المسافة';

  @override
  String get tdRoute => 'المسار';

  @override
  String get tdDropoff => 'الوجهة';

  @override
  String get tdPeople => 'الأشخاص';

  @override
  String vrUploadFailed(String error) {
    return 'فشل الرفع: $error';
  }

  @override
  String get cpPickFromList => 'اختر من قائمة جهات الاتصال في هاتفك';

  @override
  String get cpCouldNotOpen => 'تعذّر فتح جهات الاتصال. حاول مرة أخرى.';

  @override
  String get walletStillConfirming =>
      'لسه بنأكد الدفع — رصيدك هيتحدّث تلقائيًا بمجرد ما يتم.';

  @override
  String get walletNegativeBalance =>
      'رصيدك بالسالب — اشحن عشان تكمّل طلب الرحلات.';

  @override
  String get walletCardMethod => 'بطاقة';

  @override
  String get vrMicRequired =>
      'لازم تسمح بالوصول للميكروفون عشان تسجّل الصوت. راجع إذن الميكروفون في الإعدادات.';

  @override
  String vrStartFailed(String error) {
    return 'تعذّر بدء التسجيل: $error';
  }

  @override
  String get dsuTitle => 'تسجيل سائق';

  @override
  String get dsuYourDetails => 'بياناتك';

  @override
  String get dsuPhoneHint => 'رقم الهاتف (01XXXXXXXXX)';

  @override
  String get dsuEmailHint => 'البريد الإلكتروني';

  @override
  String get dsuLicenseVehicle => 'الرخصة والمركبة';

  @override
  String get dsuLicenseNumber => 'رقم الرخصة';

  @override
  String get dsuMake => 'الماركة';

  @override
  String get dsuModel => 'الموديل';

  @override
  String get dsuColor => 'اللون';

  @override
  String get dsuYear => 'السنة';

  @override
  String get dsuPlate => 'رقم اللوحة';

  @override
  String get dsuCreateAccount => 'إنشاء حساب سائق';
}
