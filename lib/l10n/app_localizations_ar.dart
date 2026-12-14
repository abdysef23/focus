// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'محاسبة النفس';

  @override
  String get navToday => 'اليوم';

  @override
  String get navChallenges => 'التحديات';

  @override
  String get navAnalytics => 'التحليل';

  @override
  String get navMore => 'المزيد';

  @override
  String get languageShortAr => 'AR';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageToggleTooltip => 'تبديل اللغة (عربي / إنجليزي)';

  @override
  String get themeModeToggleTooltip => 'تبديل الوضع الفاتح / الداكن';

  @override
  String get designLabBannerTitle => 'مختبر التصميم (Design Lab)';

  @override
  String get designLabBannerSubtitle =>
      'اختر من 8 اتجاهات بصرية على شاشة اليوم باللغتين والوضعين الفاتح والداكن';

  @override
  String get designLabSelectDirection => 'الاتجاه التصميمي';

  @override
  String get designLabLightMode => 'فاتح';

  @override
  String get designLabDarkMode => 'داكن';

  @override
  String get designLabFontLabel => 'الخط';

  @override
  String get designLabDensityLabel => 'الكثافة';

  @override
  String get designLabRadiusLabel => 'الزوايا';

  @override
  String get designLabStyleLabel => 'الطابع';

  @override
  String get designLabPreviewOnlyNotice =>
      'معاينة المرحلة 1 — بيانات تجريبية لاختيار التصميم';

  @override
  String get designLabOpenSettings => 'الإعدادات والأساس';

  @override
  String get designLabHidePanel => 'طي شريط المختبر';

  @override
  String get designLabShowPanel => 'عرض شريط المختبر';

  @override
  String get dir1Name => '١. السكينة الورقية';

  @override
  String get dir1Tagline => 'دافئ · هادئ · ورق ومِداد';

  @override
  String get dir2Name => '٢. واحة التركيز';

  @override
  String get dir2Tagline => 'أخضر زمردي · متزن · مريح للعين';

  @override
  String get dir3Name => '٣. الأفق الحاد';

  @override
  String get dir3Tagline => 'هندسي · أزرق صافي · عالي الوضوح';

  @override
  String get dir4Name => '٤. الليل الحِبري';

  @override
  String get dir4Tagline => 'تباين عميق · لمسات كهرمانية · مركّز';

  @override
  String get dir5Name => '٥. النبض الرياضي';

  @override
  String get dir5Tagline => 'حيوي · مؤشرات جريئة · طاقة إنجاز';

  @override
  String get dir6Name => '٦. الطين والحجر';

  @override
  String get dir6Tagline => 'ترابي ناعم · بطاقات مستديرة · عضوي';

  @override
  String get dir7Name => '٧. الدفتر المدمج';

  @override
  String get dir7Tagline => 'كثافة عالية · سطور واضحة · عملي للديسكتوب';

  @override
  String get dir8Name => '٨. الزمرد والذهب';

  @override
  String get dir8Tagline => 'كلاسيكي حديث · تدرج هادئ · وقور';

  @override
  String get todayHeaderDateSample => 'الجمعة، ١١ ديسمبر ٢٠٢٦';

  @override
  String get todayHeaderHijriSample => '١ رجب ١٤٤٨ هـ';

  @override
  String todayStreakLabel(int count) {
    return '$count يوم متواصل';
  }

  @override
  String get todayProgressRingLabel => 'نسبة الإنجاز';

  @override
  String todayTasksSummary(int done, int total) {
    return '$done من $total مهام';
  }

  @override
  String get todayQuickScoresTitle => 'مؤشرات اليوم';

  @override
  String get todayProductivityLabel => 'الإنتاجية';

  @override
  String get todayAntiWasteLabel => 'حفظ الوقت';

  @override
  String get todayHighlightLabel => 'أحسن حاجة النهارده';

  @override
  String get todayHighlightSample =>
      'أنهيت تلخيص فصل الخوارزميات دون فتح تليجرام أثناء الجلسة.';

  @override
  String get todayTasksSectionTitle => 'مهام اليوم';

  @override
  String get todayAddTaskButton => 'مهمة جديدة';

  @override
  String get todayWastedTimeButton => 'ضيّعت وقت';

  @override
  String get todayCloseDayButton => 'إغلاق اليوم';

  @override
  String get todayStartPomodoro => 'ابدأ بومودورو';

  @override
  String get todayRecurringBadge => 'متكررة';

  @override
  String get todayCarriedOverBadge => 'مرحّلة من أمس';

  @override
  String todaySubtasksProgress(int done, int total) {
    return '$done/$total فرعية';
  }

  @override
  String get sampleTask1Title => 'أذكار الصباح وورد القرآن';

  @override
  String get sampleTask2Title => 'مذاكرة مادة الشبكات — الفصل الرابع';

  @override
  String get sampleTask2Sub1 => 'قراءة الملخص وحل أسئلة الفهم';

  @override
  String get sampleTask2Sub2 => 'تطبيق عملي على بروتوكول TCP';

  @override
  String get sampleTask2Sub3 => 'مراجعة البطاقات السريعة';

  @override
  String get sampleTask3Title => 'مراجعة مسألة برمجية من أمس';

  @override
  String get sampleTask4Title => 'ترتيب خطة الغد قبل النوم';

  @override
  String get todayNotesTitle => 'ملاحظات اليوم المرقّمة';

  @override
  String get todayInsertTimeButton => 'إدراج الوقت';

  @override
  String get todayAutoSavedLabel => 'محفوظ تلقائياً';

  @override
  String get todayNotesHint =>
      'اكتب ملاحظاتك هنا... يتم الترقيم تلقائياً مع كل سطر جديد (مثال: 1. ...)';

  @override
  String get sampleNotesContent =>
      '1. [09:10 AM] بدأت جلسة المذاكرة الأولى بصفاء ذهن.\n2. [11:25 AM] لاحظت تشتتاً سريعاً نحو #تليجرام وتم تداركه بعد 10 دقائق.\n3. [04:15 PM] إغلاق إشعارات الهاتف ضاعف التركيز.';

  @override
  String todayTimeWasteSummary(int minutes) {
    return 'الوقت المهدر اليوم: $minutes دقيقة';
  }

  @override
  String get todayTimeWasteSampleReason => 'تليجرام · 15 د';

  @override
  String get todayOffDayBadge => 'يوم إجازة';

  @override
  String get todayMarkOffDay => 'تحويل ليوم إجازة';

  @override
  String get todayResumeNormalDay => 'العودة ليوم عادي';

  @override
  String get todayOffDayBanner =>
      'اليوم مسجّل كإجازة — لا يكسر الأيام المتواصلة ويُستثنى من النسب.';

  @override
  String get todayEmptyTasksTitle => 'ما عندك مهام اليوم بعد';

  @override
  String get todayEmptyTasksSubtitle =>
      'أضف أول مهمة ليومك أو أنشئ مهام متكررة تظهر تلقائياً.';

  @override
  String todayCarryoverBannerTitle(int count, String date) {
    return 'لديك $count مهام غير منجزة من يوم $date';
  }

  @override
  String get todayCarryoverButton => 'ترحيل لليوم';

  @override
  String todayCarryoverDone(int count, String date) {
    return 'تم ترحيل $count مهام إلى $date';
  }

  @override
  String get todayCarryoverSingleAction => 'ترحيل للغد';

  @override
  String get todayCarryoverSingleDone => 'تم ترحيل المهمة إلى الغد';

  @override
  String get todayCarryoverAlreadyExists => 'المهمة مرحّلة بالفعل لهذا اليوم';

  @override
  String get todayDeleteTaskTooltip => 'حذف المهمة';

  @override
  String get todayAddSubtaskTooltip => 'إضافة مهمة فرعية';

  @override
  String get todayTaskDeleted => 'تم حذف المهمة';

  @override
  String get todayAddTaskDialogTitle => 'مهمة جديدة لليوم';

  @override
  String get todayAddSubtaskDialogTitle => 'مهمة فرعية جديدة';

  @override
  String get todayTaskTitleHint => 'مثال: مراجعة الفصل الخامس...';

  @override
  String get saveAction => 'حفظ';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get addAction => 'إضافة';

  @override
  String get todayQuickCaptureButton => 'كتابة سريعة';

  @override
  String get todayQuickCaptureTitle => 'التقاط ملاحظة سريعة';

  @override
  String get todayQuickCaptureHint =>
      'تُضاف فوراً كسطر مرقّم في نهاية ملاحظات اليوم...';

  @override
  String get todayQuickCaptureSaved => 'تمت إضافة السطر إلى ملاحظات اليوم';

  @override
  String get todayNotesSavingLabel => 'جارٍ الحفظ...';

  @override
  String get todayNotesTagsTitle => 'الوسوم المستخرجة:';

  @override
  String get todayNotRatedYet => 'غير مقيّم';

  @override
  String get todayWastedTimeSheetTitle => 'تسجيل تضييع وقت';

  @override
  String get todayWastedTimeReasonLabel => 'السبب';

  @override
  String get todayWastedTimeMinutesLabel => 'المدة (بالدقائق)';

  @override
  String get todayWastedTimeNoteHint => 'ملاحظة سريعة (اختياري)';

  @override
  String todayWastedTimeSaved(int minutes) {
    return 'تم تسجيل $minutes دقيقة — تدارك ما تبقى من يومك';
  }

  @override
  String get todayWastedTimeLogListTitle => 'سجل التشتت اليوم';

  @override
  String get todayWastedTimeDeleted => 'تم حذف السجل';

  @override
  String get wasteReasonTelegram => 'تليجرام';

  @override
  String get wasteReasonWhatsapp => 'واتساب';

  @override
  String get wasteReasonYoutube => 'يوتيوب';

  @override
  String get wasteReasonSocial => 'تصفح عشوائي';

  @override
  String get wasteReasonDaydreaming => 'سرحان';

  @override
  String get wasteReasonOther => 'أخرى';

  @override
  String get closeDayTitle => 'إغلاق اليوم والمحاسبة';

  @override
  String get closeDayProductivityPrompt => 'درجة الإنتاجية (0 – 10)';

  @override
  String get closeDayAntiWastePrompt => 'عدم تضييع الوقت (0 – 10)';

  @override
  String get closeDayHighlightHint => 'أحسن حاجة النهارده (اختياري)...';

  @override
  String get closeDayOffDaySwitch => 'احتساب اليوم كإجازة / مرض (Off Day)';

  @override
  String get closeDayCarryoverTomorrowSwitch =>
      'ترحيل المهام غير المنجزة إلى الغد تلقائياً';

  @override
  String get closeDaySaveButton => 'حفظ وإغلاق اليوم';

  @override
  String get closeDaySavedSnackbar => 'تم حفظ تقييم اليوم بنجاح';

  @override
  String get absenceDialogTitle => 'أهلاً بعودتك';

  @override
  String absenceDialogBody(int days) {
    return 'غبت $days أيام. تحسبهم إجازة (Off Days) أم تقصير؟';
  }

  @override
  String get absenceMarkOffButton => 'احتسابها إجازة (Off Days)';

  @override
  String get absenceMarkMissedButton => 'احتسابها تقصير';

  @override
  String get absenceResolvedOff => 'تم تسجيل الأيام الفائتة كإجازة';

  @override
  String get absenceResolvedMissed =>
      'تم تسجيل الأيام الفائتة وتوليد مهامها المتكررة';

  @override
  String get recurringTitle => 'المهام المتكررة';

  @override
  String get recurringEmptyTitle => 'لا توجد مهام متكررة بعد';

  @override
  String get recurringEmptySubtitle =>
      'أضف مهامك اليومية الثابتة (ورد، أذكار، مراجعة) لتظهر تلقائياً في أيامها المحددة.';

  @override
  String get recurringAddButton => 'مهمة متكررة جديدة';

  @override
  String get recurringDialogTitle => 'إنشاء مهمة متكررة';

  @override
  String get recurringTitleHint => 'عنوان المهمة المتكررة';

  @override
  String get recurringDaysLabel => 'أيام التكرار';

  @override
  String get recurringSubtasksLabel => 'مهام فرعية (مستوى واحد - اختياري)';

  @override
  String get recurringAddSubtaskHint => 'اكتب خطوة فرعية...';

  @override
  String get recurringAddSubtaskButton => 'إضافة خطوة';

  @override
  String get recurringDeleted => 'تم حذف المهمة المتكررة';

  @override
  String get recurringEveryDayLabel => 'يومياً';

  @override
  String get weekdayShortMon => 'إث';

  @override
  String get weekdayShortTue => 'ثل';

  @override
  String get weekdayShortWed => 'أر';

  @override
  String get weekdayShortThu => 'خم';

  @override
  String get weekdayShortFri => 'جم';

  @override
  String get weekdayShortSat => 'سب';

  @override
  String get weekdayShortSun => 'أح';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguageSection => 'اللغة والاتجاه';

  @override
  String get settingsLanguageArabic => 'العربية (RTL)';

  @override
  String get settingsLanguageEnglish => 'English (LTR)';

  @override
  String get settingsAppearanceSection => 'المظهر والثيم';

  @override
  String get settingsDesignThemeSection => 'السمة البصرية (8 اتجاهات)';

  @override
  String get settingsDayDefaultsSection => 'إعدادات اليوم والمحاسبة';

  @override
  String get settingsDayCutoffLabel => 'ساعة بداية اليوم الجديد';

  @override
  String settingsDayCutoffHelper(int hour) {
    return 'السجلات المنشأة قبل الساعة $hour:00 تُحسب لليوم السابق (تطبّق على السجلات الجديدة فقط).';
  }

  @override
  String get settingsRecurringManageButton => 'إدارة المهام المتكررة';

  @override
  String get settingsThemeSystem => 'حسب النظام';

  @override
  String get settingsThemeLight => 'الوضع الفاتح';

  @override
  String get settingsThemeDark => 'الوضع الداكن';

  @override
  String get settingsFoundationSection => 'حالة الأساس التقني';

  @override
  String get settingsDriftStatusTitle =>
      'قاعدة البيانات المحلية (Drift / SQLite)';

  @override
  String settingsDriftStatusReady(int count) {
    return 'جاهزة ومتصلة محلياً — $count جداول (التوقيتات UTC)';
  }

  @override
  String get settingsSupabaseStatusTitle => 'مزامنة Supabase و RLS';

  @override
  String get settingsSupabaseStatusPending =>
      'ملف الهجرة (SQL + RLS + Indexes) جاهز في المستودع بانتظار ربط المشروع';

  @override
  String get settingsAuthTitle => 'الحساب والمصادقة (Email + Password)';

  @override
  String get settingsAuthSubtitle =>
      'تُفعّل في المرحلة 3 بعد ربط Supabase — القراءة والكتابة تعمل محلياً من Drift';

  @override
  String get placeholderSectionTitle => 'قيد البناء في المراحل القادمة';

  @override
  String get placeholderChallengesBody =>
      'ستُبنى شاشة التحديات (Heatmap + Streak) في المرحلة 4.';

  @override
  String get placeholderAnalyticsBody =>
      'ستُبنى شاشة التحليل التراكمي (يومي/أسبوعي/شهري) في المرحلة 4.';

  @override
  String get snackbarLanguageChanged => 'تم تغيير اللغة فوراً';

  @override
  String get snackbarTaskToggled => 'تم تحديث حالة المهمة';

  @override
  String get snackbarDesignPreviewAction => 'تم الحفظ محلياً';

  @override
  String get undoAction => 'تراجع';

  @override
  String get pomodoroPhase2Notice =>
      'مؤقت Pomodoro يُفعّل في المرحلة القادمة (Phase 2 / الخطوة 5)';

  @override
  String get authSignInTitle => 'تسجيل الدخول للمزامنة';

  @override
  String get authSignUpTitle => 'إنشاء حساب جديد';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authSignInButton => 'دخول';

  @override
  String get authSignUpButton => 'إنشاء حساب';

  @override
  String get authSwitchToSignUp => 'ليس لديك حساب؟ أنشئ حساباً';

  @override
  String get authSwitchToSignIn => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get authSignOutButton => 'تسجيل الخروج';

  @override
  String authSignedInAs(String email) {
    return 'متصل بالحساب: $email';
  }

  @override
  String get authOfflineGuestMode =>
      'وضع محلي بدون حساب — بياناتك محفوظة على جهازك';

  @override
  String get authSignInToSyncButton => 'تسجيل الدخول / إنشاء حساب';

  @override
  String get authCheckEmailConfirmation =>
      'تم إنشاء الحساب — تأكد من بريدك الإلكتروني إذا كان التأكيد مفعلاً، أو سجّل الدخول.';

  @override
  String get syncSectionTitle => 'المزامنة السحابية (Supabase)';

  @override
  String get syncNowButton => 'مزامنة الآن';

  @override
  String get syncingLabel => 'جارٍ المزامنة...';

  @override
  String syncPendingCount(int count) {
    return 'تعديلات بانتظار الرفع: $count';
  }

  @override
  String syncLastSyncedLabel(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get syncNeverSyncedLabel => 'لم تتم المزامنة بعد';

  @override
  String get syncSuccessSnackbar => 'تمت المزامنة بنجاح';

  @override
  String syncErrorPrefix(String error) {
    return 'تعذرت المزامنة: $error';
  }

  @override
  String get settingsWeekStartLabel => 'بداية الأسبوع';

  @override
  String get weekdayFullMon => 'الإثنين';

  @override
  String get weekdayFullTue => 'الثلاثاء';

  @override
  String get weekdayFullWed => 'الأربعاء';

  @override
  String get weekdayFullThu => 'الخميس';

  @override
  String get weekdayFullFri => 'الجمعة';

  @override
  String get weekdayFullSat => 'السبت';

  @override
  String get weekdayFullSun => 'الأحد';

  @override
  String get onboardingStep1Title => 'أهلاً بك في محاسبة النفس';

  @override
  String get onboardingStep1Subtitle =>
      'حاسبوا أنفسكم قبل أن تحاسبوا — أداة يومية هادئة للمهام والملاحظات والمحاسبة.';

  @override
  String get onboardingContinueOffline => 'المتابعة محلياً بدون حساب حالياً';

  @override
  String get onboardingStep2Title => 'ضبط إيقاع يومك وأسبوعك';

  @override
  String get onboardingStep2Subtitle =>
      'اختر بداية الأسبوع وساعة بداية اليوم الجديد (يمكنك تعديلها لاحقاً من الإعدادات).';

  @override
  String get onboardingStep3Title => 'ابدأ بأول عادة وتحدٍّ (اختياري)';

  @override
  String get onboardingStep3Subtitle =>
      'أضف مهمة متكررة يومية أو تحدياً لتظهر مباشرة في يومك.';

  @override
  String get onboardingFirstRecurringHint =>
      'مهمة متكررة يومية (اختياري، مثل: أذكار الصباح)';

  @override
  String get onboardingFirstChallengeHint =>
      'أول تحدٍّ 30 يوماً (اختياري، مثل: بلا سوشيال أثناء المذاكرة)';

  @override
  String get onboardingNextButton => 'التالي';

  @override
  String get onboardingBackButton => 'السابق';

  @override
  String get onboardingFinishButton => 'ابدأ الآن';

  @override
  String get challengesEmptyTitle => 'لا توجد تحديات بعد';

  @override
  String get challengesEmptySubtitle =>
      'أنشئ تحدياً بمدة محددة وتابع التزامك يومياً من 0 إلى 10 مع خريطة الألوان والأيام المتواصلة.';

  @override
  String get challengesAddButton => 'تحدٍّ جديد';

  @override
  String get challengesDialogTitle => 'إنشاء تحدٍّ جديد';

  @override
  String get challengesTitleHint => 'مثال: الالتزام بـ 4 ساعات تركيز يومياً';

  @override
  String get challengesDurationDaysLabel => 'مدة التحدي (أيام)';

  @override
  String get challengesThresholdLabel => 'حد احتساب الأيام المتواصلة (0 – 10)';

  @override
  String challengesAverageLabel(String avg) {
    return 'المتوسط: $avg';
  }

  @override
  String get challengesExtendButton => 'تمديد (+7 أيام)';

  @override
  String get challengesExtendedSnackbar => 'تم تمديد التحدي 7 أيام إضافية';

  @override
  String challengesRateTodayTitle(String date) {
    return 'تقييم اليوم ($date)';
  }

  @override
  String get challengesLowScoreReasonHint =>
      'ما السبب وراء انخفاض التقييم اليوم؟ (اختياري)';

  @override
  String get challengesSaveRatingButton => 'حفظ التقييم';

  @override
  String get challengesRatingSaved => 'تم حفظ تقييم التحدي';

  @override
  String get challengesHeatmapTitle => 'خريطة الالتزام اليومي';

  @override
  String get challengesChartTitle => 'تغيّر الدرجة عبر الأيام';

  @override
  String get challengesDeleted => 'تم حذف التحدي';

  @override
  String get challengesActiveStatus => 'نشط';

  @override
  String get challengesPausedStatus => 'متوقف';

  @override
  String get analyticsPeriodToday => 'اليوم';

  @override
  String get analyticsPeriodWeek => 'الأسبوع';

  @override
  String get analyticsPeriodMonth => 'الشهر';

  @override
  String get analyticsPeriodCustom => 'فترة مخصصة';

  @override
  String get analyticsCumulativeCompletion => 'الإنجاز التراكمي';

  @override
  String get analyticsAvgProductivity => 'متوسط الإنتاجية';

  @override
  String get analyticsAvgAntiWaste => 'متوسط حفظ الوقت';

  @override
  String analyticsOffDaysExcluded(int count) {
    return 'أيام الإجازة المستثناة: $count';
  }

  @override
  String get analyticsDailyChartTitle => 'تقدم الأيام في الفترة';

  @override
  String get analyticsWasteSectionTitle => 'تحليل لصوص الوقت';

  @override
  String get analyticsPeakHourTitle => 'أخطر ساعة في يومك';

  @override
  String analyticsPeakHourValue(String hourLabel, int minutes) {
    return 'الساعة $hourLabel ($minutes د)';
  }

  @override
  String get analyticsNoWasteData =>
      'لا توجد دقائق مهدرة مسجلة في هذه الفترة — أحسنت!';

  @override
  String get analyticsYearlyHeatmapTitle => 'خريطة الإنتاجية (آخر 26 أسبوعاً)';

  @override
  String get analyticsSelectRangeTooltip => 'اختيار نطاق تواريخ';

  @override
  String get navHub => 'البوابة';

  @override
  String get navSearchTooltip => 'بحث';

  @override
  String get navSettingsTooltip => 'الإعدادات';

  @override
  String get todayStatRemaining => 'متبقٍ';

  @override
  String get todayStatCompleted => 'منجز';

  @override
  String get todayStatFocusTime => 'وقت التركيز';

  @override
  String get todayStatWasteTime => 'وقت التضييع';

  @override
  String todayNetFocusLabel(int percent) {
    return 'صافي التركيز: $percent%';
  }

  @override
  String get todayQuickAddHint => 'أضف مهمة لليوم...';

  @override
  String todayTasksCountAndEstimate(int count, int minutes) {
    return 'المهام ($count) · $minutes د مقدّرة';
  }

  @override
  String todayOverdueSectionTitle(int count) {
    return 'مهام متأخرة ($count)';
  }

  @override
  String todayHideCompleted(int count) {
    return 'إخفاء المنجزة ($count)';
  }

  @override
  String todayShowCompleted(int count) {
    return 'عرض المنجزة ($count)';
  }

  @override
  String get todayFrozenBanner =>
      'هذا اليوم مجمّد — لا يمكن تعديل مهامه أو تواريخها.';

  @override
  String get todayReopenDayButton => 'إعادة فتح اليوم';

  @override
  String get todayReopenWarningTitle => 'إعادة فتح يوم مجمّد';

  @override
  String get todayReopenWarningBody =>
      'تم إغلاق هذا اليوم سابقاً. إعادة فتحه خلال 48 ساعة ستسمح بتعديل المهام وإعادة حساب إحصائياته فوراً.';

  @override
  String get todayReopenSuccess => 'تمت إعادة فتح اليوم وتحديث الإحصائيات';

  @override
  String get todayFrozenErrorSnackbar =>
      'اليوم مجمّد — استخدم الترحيل لليوم لإنجاز المهام المتأخرة';

  @override
  String get todayEditTaskTitle => 'تعديل المهمة';

  @override
  String get todayEstimatedMinutesLabel => 'التقدير (د)';

  @override
  String get todayCustomPomodoroLabel => 'بومودورو (د)';

  @override
  String get todayPriorityLabel => 'الأولوية (للترتيب البصري فقط)';

  @override
  String get todayPriorityNone => 'عادية';

  @override
  String get todayPriorityLow => 'منخفضة';

  @override
  String get todayPriorityMedium => 'متوسطة';

  @override
  String get todayPriorityHigh => 'عالية';

  @override
  String get todayTaskNoteHint => 'ملاحظة على المهمة (حتى 2000 حرف)...';

  @override
  String get todayProjectLabel => 'المشروع / المادة';

  @override
  String get todayNoProject => 'بدون مشروع';

  @override
  String get todayCarrySingleToToday => 'ترحيل لليوم';

  @override
  String get hubTitle => 'البوابة';

  @override
  String get hubSmartListsTitle => 'القوائم الذكية';

  @override
  String get hubSmartToday => 'اليوم';

  @override
  String get hubSmartUpcoming => 'القادمة';

  @override
  String get hubSmartInbox => 'صندوق الوارد';

  @override
  String get hubSmartCompleted => 'المكتملة';

  @override
  String get hubRecurringTitle => 'المهام المتكررة';

  @override
  String get hubProjectsTitle => 'المشاريع ومواد المذاكرة';

  @override
  String get hubAddProjectButton => 'مشروع جديد';

  @override
  String get hubShowArchivedProjects => 'عرض المؤرشفة';

  @override
  String get hubProjectsEmpty =>
      'لا توجد مشاريع بعد — أضف مواد المذاكرة لتتبع ساعاتها.';

  @override
  String get hubProjectArchiveAction => 'أرشفة';

  @override
  String get hubProjectUnarchiveAction => 'إلغاء الأرشفة';

  @override
  String get hubProjectArchivedBadge => 'مؤرشف';

  @override
  String hubProjectStats(int incomplete, int estMin, int focusMin) {
    return '$incomplete متبقية · $estMin د مقدّرة · $focusMin د تركيز';
  }

  @override
  String get hubProjectNameHint => 'اسم المشروع أو المادة (مثل: الفارماكولوجي)';

  @override
  String get hubProjectColorLabel => 'اللون';

  @override
  String get hubProjectIconLabel => 'الأيقونة';

  @override
  String get inboxTitle => 'صندوق الوارد (Inbox)';

  @override
  String get inboxAddHint => '+ أضف فكرة أو مهمة غير مؤرخة...';

  @override
  String get inboxEmptyTitle => 'صندوق الوارد فارغ';

  @override
  String get inboxEmptySubtitle =>
      'أضف المهام غير المؤرخة هنا ثم جدولها إلى أي يوم عندما يحين وقتها.';

  @override
  String get inboxScheduleToDayAction => 'جدولة إلى يوم';

  @override
  String get inboxScheduleTodayAction => 'جدولة لليوم';

  @override
  String inboxScheduledSnackbar(String date) {
    return 'تمت جدولة المهمة إلى $date وأرشفتها من الـ Inbox';
  }

  @override
  String get upcomingEmpty => 'لا توجد مهام قادمة مجدولة.';

  @override
  String get completedEmpty => 'لا توجد مهام مكتملة بعد.';

  @override
  String get timerScreenTitle => 'مؤقت التركيز';

  @override
  String get timerSelectTaskPrompt => 'اختر مهمة...';

  @override
  String get timerStartFocus => 'ابدأ التركيز';

  @override
  String get timerPause => 'إيقاف مؤقت';

  @override
  String get timerResume => 'استئناف';

  @override
  String get timerFinishSave => 'إنهاء وحفظ';

  @override
  String get timerDiscard => 'إلغاء الجلسة';

  @override
  String get timerModeLabel => 'الوضع';

  @override
  String get timerModeCountdown => 'عدّ تنازلي';

  @override
  String get timerModeStopwatch => 'ساعة إيقاف';

  @override
  String get timerPresetsLabel => 'القوالب الجاهزة';

  @override
  String timerCustomDurationLabel(int minutes) {
    return 'مدة مخصصة ($minutes دقيقة)';
  }

  @override
  String get timerManualSessionButton => 'إضافة جلسة يدوية';

  @override
  String get timerManualSessionTitle => 'إضافة جلسة تركيز يدوياً';

  @override
  String get timerManualDurationMinutes => 'المدة (بالدقائق)';

  @override
  String get timerManualDateLabel => 'التاريخ';

  @override
  String timerManualSaved(int minutes) {
    return 'تم حفظ الجلسة اليدوية ($minutes دقيقة)';
  }

  @override
  String get timerSwitchTaskTitle => 'اختيار / تبديل المهمة';

  @override
  String get timerSwitchTaskNotice =>
      'تبديل المهمة الآن سيحفظ الجزء المنقضي ويبدأ جلسة متتالية للمهمة الجديدة.';

  @override
  String get timerFinishedTitle => 'أحسنت! اكتملت جلسة التركيز';

  @override
  String get timerStartAnother => 'ابدأ جلسة جديدة';

  @override
  String get timerCloseButton => 'إغلاق';

  @override
  String get timerMinimizeTooltip => 'تصغير المؤقت';

  @override
  String get timerPartialSaveTitle => 'حفظ الجلسة الجزئية';

  @override
  String timerPartialSaveBody(int minutes) {
    return 'تم احتساب $minutes دقيقة تركيز (لا تُحسب كبومودورو مكتمل). هل توقفك كان بسبب مقاطعة؟';
  }

  @override
  String get timerInterruptionReasonLabel =>
      'سبب المقاطعة (اختياري — يسجل في لصوص الوقت)';

  @override
  String get timerInterruptionSkip => 'حفظ بدون تسجيل تضييع';

  @override
  String get timerInterruptionSaveWithWaste => 'حفظ + تسجيل التضييع';

  @override
  String timerRecoveryBanner(int minutes) {
    return 'جلسة لم تكتمل ($minutes دقيقة) — ماذا تريد أن تفعل؟';
  }

  @override
  String timerRecoverySave(int minutes) {
    return 'احفظها بـ $minutes د';
  }

  @override
  String get timerRecoveryDiscard => 'ألغِها';

  @override
  String get analyticsFocusSummaryTitle => 'ملخص التركيز والمشاريع';

  @override
  String get analyticsTotalFocusHours => 'إجمالي التركيز';

  @override
  String analyticsCompletedPomodoros(int count) {
    return '$count بومودورو مكتمل';
  }

  @override
  String get analyticsNetFocusRatio => 'صافي التركيز';

  @override
  String get analyticsProjectDonutTitle => 'توزيع وقت المشاريع';

  @override
  String get analyticsNoFocusData => 'لا توجد جلسات تركيز مسجلة في هذه الفترة.';

  @override
  String get analyticsUnassignedProject => 'عام / بدون مشروع';

  @override
  String analyticsMinutesUnit(int minutes) {
    return '$minutes د';
  }

  @override
  String get syncSchemaOutdatedError =>
      'يرجى تحديث التطبيق — إصدار المخطط على الخادم أحدث من هذا التطبيق.';

  @override
  String get settingsBackupSectionTitle => 'النسخ الاحتياطي والتشخيص';

  @override
  String get settingsCreateBackupButton =>
      'نسخة احتياطية محلية (JSON + SQLite)';

  @override
  String settingsBackupCreated(String path) {
    return 'تم حفظ النسخة الاحتياطية في: $path';
  }

  @override
  String get settingsDiagnosticsTitle =>
      'تشخيص المزامنة والقاعدة (Diagnostics)';

  @override
  String settingsDiagnosticsDbSize(String size) {
    return 'حجم قاعدة Drift: $size';
  }

  @override
  String get settingsDiagnosticsStaleWarning =>
      'تنبيه: مرّت 5 أيام أو أكثر بدون مزامنة!';

  @override
  String get searchTitle => 'بحث في المهام والملاحظات';

  @override
  String get searchHint => 'ابحث في العناوين، الملاحظات، أو #الوسوم...';

  @override
  String get searchEmptyPrompt =>
      'اكتب كلمة للبحث في مهامك وملاحظاتك وصندوق الوارد.';

  @override
  String get searchNoResults => 'لا توجد نتائج مطابقة.';

  @override
  String get compactModeTimerTab => 'المؤقت';

  @override
  String get compactModeTasksTab => 'المهام';

  @override
  String get timerSessionSavedSnackbar => 'تم حفظ جلسة التركيز';

  @override
  String get timerDiscardConfirmTitle => 'إلغاء جلسة التركيز؟';

  @override
  String get timerDiscardConfirmBody =>
      'سيتم حذف الوقت المنقضي لهذه الجلسة دون حفظه.';

  @override
  String get timerManualPickTimeButton => 'تغيير وقت البداية';

  @override
  String get timerMinutesInputLabel => 'الدقائق';

  @override
  String get todayRescheduleLabel => 'إعادة جدولة';

  @override
  String get todayRescheduleToday => 'اليوم';

  @override
  String get todayRescheduleTomorrow => 'غداً';

  @override
  String get todayRescheduleNextWeek => 'بعد 7 أيام';

  @override
  String get todayReschedulePickDate => 'اختيار تاريخ';

  @override
  String analyticsPeriodWasteSummary(int minutes) {
    return 'الوقت المهدر في الفترة: $minutes دقيقة';
  }

  @override
  String analyticsHoursMinutesUnit(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get analyticsLegendCompleted => 'الإنجاز';

  @override
  String get analyticsLegendOffDay => 'يوم إجازة';

  @override
  String get analyticsHeatmapLegendLow => 'أقل';

  @override
  String get analyticsHeatmapLegendHigh => 'أكثر';

  @override
  String get settingsPomodoroSectionTitle => 'إعدادات المؤقت (Pomodoro)';

  @override
  String get settingsPomodoroFocusMin => 'مدة التركيز الافتراضية (دقائق)';

  @override
  String get settingsShortBreakMin => 'الاستراحة القصيرة (دقائق)';

  @override
  String get settingsLongBreakMin => 'الاستراحة الطويلة (دقائق)';

  @override
  String get settingsAutoStartBreak => 'بدء الاستراحة تلقائياً';

  @override
  String get settingsAutoStartPomodoro => 'بدء جلسة التركيز تلقائياً';

  @override
  String get settingsDisableBreaks => 'تعطيل الاستراحات';

  @override
  String get todayMoveOldOverdueButton => 'نقل الأقدم من 7 أيام للوارد';

  @override
  String todayMoveOldOverdueDone(int count) {
    return 'تم نقل $count مهام متأخرة قديمة إلى صندوق الوارد';
  }

  @override
  String get syncBannerSyncNow => 'مزامنة الآن';

  @override
  String get syncTooltipSynced => 'تمت المزامنة السحابية';

  @override
  String syncTooltipPending(int count) {
    return '$count تغييرات بانتظار المزامنة';
  }

  @override
  String get syncTooltipSyncing => 'جاري المزامنة...';

  @override
  String get syncTooltipError => 'تعذرت المزامنة — اضغط للمحاولة';

  @override
  String get hubEventsTitle => 'الأحداث والمواعيد';

  @override
  String get hubEventsSubtitle =>
      'المحاضرات والاختبارات والمواعيد الثابتة (لا تدخل في نسبة المهام)';

  @override
  String get eventsScreenTitle => 'الأحداث والمواعيد';

  @override
  String get eventsAddButton => 'حدث جديد';

  @override
  String get eventsEditTitle => 'تعديل الحدث';

  @override
  String get eventsTitleHint => 'العنوان (مثل: محاضرة تشريح)';

  @override
  String get eventsStartDateLabel => 'تاريخ البداية';

  @override
  String get eventsEndDateLabel => 'تاريخ النهاية (اختياري)';

  @override
  String get eventsNoEndDate => 'يوم واحد / مفتوح';

  @override
  String get eventsStartTimeLabel => 'من';

  @override
  String get eventsEndTimeLabel => 'إلى';

  @override
  String get eventsRepeatDaysLabel => 'تكرار أسبوعياً في (اختياري)';

  @override
  String get eventsNoteHint => 'المكان أو ملاحظات (اختياري)';

  @override
  String get eventsEmptyTitle => 'لا توجد أحداث أو مواعيد مجدولة بعد';

  @override
  String get eventsEmptySubtitle =>
      'تظهر المواعيد الثابتة هنا وفي شريط اليوم دون التأثير على نسبة إنجاز مهامك.';

  @override
  String get eventsDeleteConfirm => 'حذف هذا الحدث؟';

  @override
  String todayEventsBarTitle(int count) {
    return 'مواعيد اليوم ($count)';
  }

  @override
  String get settingsLongBreakInterval => 'عدد الجلسات قبل الاستراحة الطويلة';

  @override
  String get settingsEndingSoonAlert =>
      'تنبيه قرب الانتهاء (دقائق قبل النهاية)';

  @override
  String get timerPhaseShortBreak => 'استراحة قصيرة';

  @override
  String get timerPhaseLongBreak => 'استراحة طويلة';

  @override
  String timerStartBreakButton(int minutes) {
    return 'ابدأ الاستراحة ($minutes د)';
  }

  @override
  String get timerSkipBreakButton => 'تخطي الاستراحة';

  @override
  String get timerExtendFiveMinButton => '+5 دقائق';

  @override
  String get timerEndingSoonSnackbar => 'أوشكت الجلسة على الانتهاء';

  @override
  String get timerBackgroundTitle => 'خلفية المؤقت';

  @override
  String get timerBgNone => 'افتراضي الثيم';

  @override
  String get timerBgSereneDawn => 'أفق الفجر';

  @override
  String get timerBgEmeraldMist => 'ضباب الغابة';

  @override
  String get timerBgNightSky => 'سماء الليل';

  @override
  String get timerBgWarmSand => 'رمال هادئة';

  @override
  String get timerBgInkMinimal => 'حِبر هادئ';

  @override
  String get timerBgPickPhoto => 'اختيار صورة من الجهاز';

  @override
  String get timerBgLocalOnlyHint => 'تُحفظ محلياً على هذا الجهاز فقط';

  @override
  String get timerWhiteNoiseTitle => 'الضوضاء البيضاء';

  @override
  String get timerNoiseOff => 'إيقاف';

  @override
  String get timerNoiseRain => 'مطر هادئ';

  @override
  String get timerNoiseWind => 'نسيم الغابة';

  @override
  String get timerNoiseBrown => 'طنين التركيز العميق';

  @override
  String get timerNoiseCafe => 'أجواء هادئة';

  @override
  String get timerNoiseVolumeLabel => 'مستوى الصوت';

  @override
  String get analyticsGanttTitle => 'المخطط الزمني الموحد (التركيز والتضييع)';

  @override
  String get analyticsGanttEmpty =>
      'سجّل جلسات تركيز أو تضييع وقت في هذه الفترة لعرض المخطط الزمني.';

  @override
  String get analyticsGanttFocusLegend => 'تركيز (مُجمّع)';

  @override
  String get analyticsGanttWasteLegend => 'وقت مهدر';

  @override
  String get analyticsEstimationTitle => 'دقة التقدير لكل مشروع';

  @override
  String get analyticsEstimationEmpty =>
      'أضف تقديراً زمنياً لمهام المشاريع ثم ركّز لقياس دقة التقدير.';

  @override
  String analyticsEstimationDetail(int est, int actual) {
    return 'المقدر $est د · الفعلي $actual د';
  }

  @override
  String challengesSuggestedScoreLabel(int score) {
    return 'اقتراح مبدئي حسب التزام اليوم: $score/10';
  }

  @override
  String get challengesApplySuggestion => 'اعتماد';

  @override
  String get settingsExportCsvButton => 'تصدير نسخة CSV أسبوعية';

  @override
  String settingsCsvExported(String path) {
    return 'تم حفظ ملف CSV والنسخة الاحتياطية في: $path';
  }

  @override
  String get settingsAutoWeeklyBackupNote =>
      'النسخ الاحتياطي الأسبوعي التلقائي مفعّل (JSON + CSV، يحتفظ بآخر 5 نسخ)';

  @override
  String get migrationBackupFailedTitle => 'يلزم نسخ احتياطي قبل التحديث';

  @override
  String migrationBackupFailedBody(String error) {
    return 'تعذّر حفظ نسخة احتياطية محلية قبل ترقية قاعدة البيانات. تم إيقاف فتح القاعدة مؤقتاً لحماية بياناتك.\n\nالتفاصيل: $error';
  }

  @override
  String get retryAction => 'إعادة المحاولة';

  @override
  String get navPlanning => 'التخطيط';

  @override
  String get navFocus => 'التركيز';

  @override
  String get navGoals => 'الأهداف';

  @override
  String get todayTopPrioritiesTitle => 'أهم ١–٣ مهام';

  @override
  String get todayTopPriorityPinTooltip => 'تثبيت ضمن أهم ٣ مهام';

  @override
  String get todayTopPriorityUnpinTooltip => 'إزالة من أهم ٣ مهام';

  @override
  String get todayTopPriorityMaxSnackbar =>
      'يمكن تثبيت ٣ مهام كحد أقصى في الأهم اليوم';

  @override
  String get planningScheduleTab => 'الأسبوع والوارد';

  @override
  String get planningSomedayTab => 'لاحقاً';

  @override
  String get planningRoutinesTab => 'المتكررة والمواعيد';

  @override
  String get planningUnplannedSection => 'غير مخطط';

  @override
  String get planningThisWeekHeader => 'هذا الأسبوع';

  @override
  String get planningThisWeekEmptyCompact =>
      'لا توجد مهام مجدولة لهذا الأسبوع بعد';

  @override
  String get planningInboxEmptyCompact => 'صندوق الوارد فارغ';

  @override
  String get planningSomedayEmpty =>
      'قائمة لاحقاً فارغة — أضف أفكاراً مؤجلة من الإضافة السريعة';

  @override
  String get goalsProjectsTab => 'المشاريع';

  @override
  String get goalsChallengesTab => 'التحديات';

  @override
  String get quickAddTypeTask => 'مهمة';

  @override
  String get quickAddTypeEvent => 'موعد';

  @override
  String get quickAddTitleHint => 'ما الذي تريد إنجازه؟';

  @override
  String get quickAddDestToday => 'اليوم';

  @override
  String get quickAddDestTomorrow => 'غداً';

  @override
  String get quickAddDestThisWeek => 'هذا الأسبوع';

  @override
  String get quickAddDestInbox => 'الوارد';

  @override
  String get quickAddDestSomeday => 'لاحقاً';

  @override
  String get quickAddDestPickDate => 'تاريخ محدد';

  @override
  String get quickAddSavedSnackbar => 'تم الحفظ بنجاح';

  @override
  String get quickMoveTooltip => 'نقل سريع';

  @override
  String quickMovedSnackbar(String dest) {
    return 'تم النقل إلى $dest';
  }

  @override
  String get analyticsFocusSummaryGroup => 'ملخص التركيز والأداء';

  @override
  String get analyticsEmptyOverview =>
      'ابدأ بإغلاق يومك أو تسجيل جلسة تركيز لتظهر إحصائيات الفترة';

  @override
  String get bucketThisWeekLabel => 'هذا الأسبوع';

  @override
  String get bucketSomedayLabel => 'لاحقاً';

  @override
  String get bucketInboxLabel => 'الوارد';

  @override
  String get projectAddSubtaskHint => 'إضافة مهمة فرعية';

  @override
  String closureStepLabel(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get closureStep1Title => 'مراجعة المتبقي';

  @override
  String get closureStep2Title => 'التقييم والتحديات';

  @override
  String get closureStep3Title => 'جهّز بكرة';

  @override
  String get closureStep4Title => 'تأكيد وتجميد اليوم';

  @override
  String closureProcrastinationBadge(int count) {
    return 'تأجلت $count مرات';
  }

  @override
  String get closureActionSplit => 'تقسيم';

  @override
  String get closureActionSomeday => 'لاحقاً';

  @override
  String get closureActionDelete => 'حذف';

  @override
  String get closureSplitTitle => 'قسّمها إلى مهام فرعية أصغر';

  @override
  String get closureSplitHint => 'اكتب مهمة فرعية في كل سطر...';

  @override
  String get closurePrepareTomorrowEmpty =>
      'لا توجد مهام مجدولة للغد بعد — أضف مهمة سريعة.';

  @override
  String get closureChallengesEmpty => 'لا توجد تحديات نشطة لتقييمها اليوم.';

  @override
  String closureFreezeSummary(int done, int total) {
    return 'حصيلة اليوم: $done/$total منجزة. الإغلاق يجمّد السجل التاريخي لليوم.';
  }

  @override
  String get closureBackButton => 'السابق';

  @override
  String get closureNextButton => 'التالي';

  @override
  String get weeklyReviewBannerTitle => 'مراجعة الأسبوع';

  @override
  String get weeklyReviewBannerSubtitle =>
      'راجع حصيلة أسبوعك وحدّد تعديل الأسبوع القادم';

  @override
  String get weeklyReviewAdjustmentLabel => 'ماذا ستغيّر الأسبوع القادم؟';

  @override
  String weeklyReviewLeftoversTitle(int count) {
    return 'متبقي من الأسبوع الماضي ($count)';
  }

  @override
  String get weeklyReviewSavedSnackbar => 'تم حفظ المراجعة الأسبوعية';

  @override
  String capacityBarLabel(int scheduledMin, int availableMin) {
    return 'المخطط $scheduledMinد / المتاح $availableMinد';
  }

  @override
  String get capacityOverbookedBadge => 'مكتظ — خفف المهام';

  @override
  String get capacityOffDayLabel => 'يوم راحة — لا يوجد ضغط';

  @override
  String capacityUnestimatedBadge(int count) {
    return '(+$count بدون تقدير)';
  }

  @override
  String get settingsCapacitySectionTitle => 'سعة التركيز اليومية';

  @override
  String get settingsDailyFocusBudgetLabel => 'سقف دقائق التركيز يومياً';

  @override
  String get settingsEffectiveHoursLabel => 'ساعات العمل الفعلية يومياً';

  @override
  String get settingsDefaultTaskEstimateLabel => 'التقدير الافتراضي للمهمة (د)';

  @override
  String get planningViewLists => 'قوائم';

  @override
  String get planningViewGrid => 'شبكة';

  @override
  String planningDayTasksHeader(int count) {
    return 'مهام اليوم ($count)';
  }

  @override
  String get planningGridTapHint => 'اضغط على أي ساعة لإضافة موعد';

  @override
  String get timerStopFirstToSwitchTask =>
      'أوقف المؤقت الحالي أولاً لتبديل المهمة';

  @override
  String get settingsClearLocalDataButton => 'مسح البيانات المحلية (إعادة ضبط)';

  @override
  String get settingsClearLocalDataTitle => 'مسح جميع البيانات المحلية؟';

  @override
  String get settingsClearLocalDataBody =>
      'سيتم حذف جميع المهام والجلسات والملاحظات المحفوظة محلياً وإعادة ضبط مؤشرات المزامنة على هذا الجهاز. لن يتم حذف بيانات حسابك على السحابة.';

  @override
  String get settingsClearLocalDataDone =>
      'تم مسح البيانات المحلية وإعادة الضبط بنجاح';
}
