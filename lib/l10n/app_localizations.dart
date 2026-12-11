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

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'محاسبة النفس'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get navToday;

  /// No description provided for @navChallenges.
  ///
  /// In ar, this message translates to:
  /// **'التحديات'**
  String get navChallenges;

  /// No description provided for @navAnalytics.
  ///
  /// In ar, this message translates to:
  /// **'التحليل'**
  String get navAnalytics;

  /// No description provided for @navMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get navMore;

  /// No description provided for @languageShortAr.
  ///
  /// In ar, this message translates to:
  /// **'AR'**
  String get languageShortAr;

  /// No description provided for @languageShortEn.
  ///
  /// In ar, this message translates to:
  /// **'EN'**
  String get languageShortEn;

  /// No description provided for @languageToggleTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تبديل اللغة (عربي / إنجليزي)'**
  String get languageToggleTooltip;

  /// No description provided for @themeModeToggleTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الوضع الفاتح / الداكن'**
  String get themeModeToggleTooltip;

  /// No description provided for @designLabBannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'مختبر التصميم (Design Lab)'**
  String get designLabBannerTitle;

  /// No description provided for @designLabBannerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر من 8 اتجاهات بصرية على شاشة اليوم باللغتين والوضعين الفاتح والداكن'**
  String get designLabBannerSubtitle;

  /// No description provided for @designLabSelectDirection.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاه التصميمي'**
  String get designLabSelectDirection;

  /// No description provided for @designLabLightMode.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get designLabLightMode;

  /// No description provided for @designLabDarkMode.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get designLabDarkMode;

  /// No description provided for @designLabFontLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخط'**
  String get designLabFontLabel;

  /// No description provided for @designLabDensityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكثافة'**
  String get designLabDensityLabel;

  /// No description provided for @designLabRadiusLabel.
  ///
  /// In ar, this message translates to:
  /// **'الزوايا'**
  String get designLabRadiusLabel;

  /// No description provided for @designLabStyleLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطابع'**
  String get designLabStyleLabel;

  /// No description provided for @designLabPreviewOnlyNotice.
  ///
  /// In ar, this message translates to:
  /// **'معاينة المرحلة 1 — بيانات تجريبية لاختيار التصميم'**
  String get designLabPreviewOnlyNotice;

  /// No description provided for @designLabOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات والأساس'**
  String get designLabOpenSettings;

  /// No description provided for @designLabHidePanel.
  ///
  /// In ar, this message translates to:
  /// **'طي شريط المختبر'**
  String get designLabHidePanel;

  /// No description provided for @designLabShowPanel.
  ///
  /// In ar, this message translates to:
  /// **'عرض شريط المختبر'**
  String get designLabShowPanel;

  /// No description provided for @dir1Name.
  ///
  /// In ar, this message translates to:
  /// **'١. السكينة الورقية'**
  String get dir1Name;

  /// No description provided for @dir1Tagline.
  ///
  /// In ar, this message translates to:
  /// **'دافئ · هادئ · ورق ومِداد'**
  String get dir1Tagline;

  /// No description provided for @dir2Name.
  ///
  /// In ar, this message translates to:
  /// **'٢. واحة التركيز'**
  String get dir2Name;

  /// No description provided for @dir2Tagline.
  ///
  /// In ar, this message translates to:
  /// **'أخضر زمردي · متزن · مريح للعين'**
  String get dir2Tagline;

  /// No description provided for @dir3Name.
  ///
  /// In ar, this message translates to:
  /// **'٣. الأفق الحاد'**
  String get dir3Name;

  /// No description provided for @dir3Tagline.
  ///
  /// In ar, this message translates to:
  /// **'هندسي · أزرق صافي · عالي الوضوح'**
  String get dir3Tagline;

  /// No description provided for @dir4Name.
  ///
  /// In ar, this message translates to:
  /// **'٤. الليل الحِبري'**
  String get dir4Name;

  /// No description provided for @dir4Tagline.
  ///
  /// In ar, this message translates to:
  /// **'تباين عميق · لمسات كهرمانية · مركّز'**
  String get dir4Tagline;

  /// No description provided for @dir5Name.
  ///
  /// In ar, this message translates to:
  /// **'٥. النبض الرياضي'**
  String get dir5Name;

  /// No description provided for @dir5Tagline.
  ///
  /// In ar, this message translates to:
  /// **'حيوي · مؤشرات جريئة · طاقة إنجاز'**
  String get dir5Tagline;

  /// No description provided for @dir6Name.
  ///
  /// In ar, this message translates to:
  /// **'٦. الطين والحجر'**
  String get dir6Name;

  /// No description provided for @dir6Tagline.
  ///
  /// In ar, this message translates to:
  /// **'ترابي ناعم · بطاقات مستديرة · عضوي'**
  String get dir6Tagline;

  /// No description provided for @dir7Name.
  ///
  /// In ar, this message translates to:
  /// **'٧. الدفتر المدمج'**
  String get dir7Name;

  /// No description provided for @dir7Tagline.
  ///
  /// In ar, this message translates to:
  /// **'كثافة عالية · سطور واضحة · عملي للديسكتوب'**
  String get dir7Tagline;

  /// No description provided for @dir8Name.
  ///
  /// In ar, this message translates to:
  /// **'٨. الزمرد والذهب'**
  String get dir8Name;

  /// No description provided for @dir8Tagline.
  ///
  /// In ar, this message translates to:
  /// **'كلاسيكي حديث · تدرج هادئ · وقور'**
  String get dir8Tagline;

  /// No description provided for @todayHeaderDateSample.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة، ١١ ديسمبر ٢٠٢٦'**
  String get todayHeaderDateSample;

  /// No description provided for @todayHeaderHijriSample.
  ///
  /// In ar, this message translates to:
  /// **'١ رجب ١٤٤٨ هـ'**
  String get todayHeaderHijriSample;

  /// No description provided for @todayStreakLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} يوم متواصل'**
  String todayStreakLabel(int count);

  /// No description provided for @todayProgressRingLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الإنجاز'**
  String get todayProgressRingLabel;

  /// No description provided for @todayTasksSummary.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} مهام ورقية'**
  String todayTasksSummary(int done, int total);

  /// No description provided for @todayQuickScoresTitle.
  ///
  /// In ar, this message translates to:
  /// **'مؤشرات اليوم'**
  String get todayQuickScoresTitle;

  /// No description provided for @todayProductivityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإنتاجية'**
  String get todayProductivityLabel;

  /// No description provided for @todayAntiWasteLabel.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الوقت'**
  String get todayAntiWasteLabel;

  /// No description provided for @todayHighlightLabel.
  ///
  /// In ar, this message translates to:
  /// **'أحسن حاجة النهارده'**
  String get todayHighlightLabel;

  /// No description provided for @todayHighlightSample.
  ///
  /// In ar, this message translates to:
  /// **'أنهيت تلخيص فصل الخوارزميات دون فتح تليجرام أثناء الجلسة.'**
  String get todayHighlightSample;

  /// No description provided for @todayTasksSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهام اليوم'**
  String get todayTasksSectionTitle;

  /// No description provided for @todayAddTaskButton.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جديدة'**
  String get todayAddTaskButton;

  /// No description provided for @todayWastedTimeButton.
  ///
  /// In ar, this message translates to:
  /// **'ضيّعت وقت'**
  String get todayWastedTimeButton;

  /// No description provided for @todayCloseDayButton.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق اليوم'**
  String get todayCloseDayButton;

  /// No description provided for @todayStartPomodoro.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بومودورو'**
  String get todayStartPomodoro;

  /// No description provided for @todayRecurringBadge.
  ///
  /// In ar, this message translates to:
  /// **'متكررة'**
  String get todayRecurringBadge;

  /// No description provided for @todayCarriedOverBadge.
  ///
  /// In ar, this message translates to:
  /// **'مرحّلة من أمس'**
  String get todayCarriedOverBadge;

  /// No description provided for @todaySubtasksProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done}/{total} فرعية'**
  String todaySubtasksProgress(int done, int total);

  /// No description provided for @sampleTask1Title.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح وورد القرآن'**
  String get sampleTask1Title;

  /// No description provided for @sampleTask2Title.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة مادة الشبكات — الفصل الرابع'**
  String get sampleTask2Title;

  /// No description provided for @sampleTask2Sub1.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الملخص وحل أسئلة الفهم'**
  String get sampleTask2Sub1;

  /// No description provided for @sampleTask2Sub2.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق عملي على بروتوكول TCP'**
  String get sampleTask2Sub2;

  /// No description provided for @sampleTask2Sub3.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة البطاقات السريعة'**
  String get sampleTask2Sub3;

  /// No description provided for @sampleTask3Title.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة مسألة برمجية من أمس'**
  String get sampleTask3Title;

  /// No description provided for @sampleTask4Title.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب خطة الغد قبل النوم'**
  String get sampleTask4Title;

  /// No description provided for @todayNotesTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات اليوم المرقّمة'**
  String get todayNotesTitle;

  /// No description provided for @todayInsertTimeButton.
  ///
  /// In ar, this message translates to:
  /// **'إدراج الوقت'**
  String get todayInsertTimeButton;

  /// No description provided for @todayAutoSavedLabel.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ تلقائياً'**
  String get todayAutoSavedLabel;

  /// No description provided for @todayNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ملاحظاتك هنا... يتم الترقيم تلقائياً مع كل سطر جديد (مثال: 1. ...)'**
  String get todayNotesHint;

  /// No description provided for @sampleNotesContent.
  ///
  /// In ar, this message translates to:
  /// **'1. [09:10 AM] بدأت جلسة المذاكرة الأولى بصفاء ذهن.\n2. [11:25 AM] لاحظت تشتتاً سريعاً نحو #تليجرام وتم تداركه بعد 10 دقائق.\n3. [04:15 PM] إغلاق إشعارات الهاتف ضاعف التركيز.'**
  String get sampleNotesContent;

  /// No description provided for @todayTimeWasteSummary.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المهدر اليوم: {minutes} دقيقة'**
  String todayTimeWasteSummary(int minutes);

  /// No description provided for @todayTimeWasteSampleReason.
  ///
  /// In ar, this message translates to:
  /// **'تليجرام · 15 د'**
  String get todayTimeWasteSampleReason;

  /// No description provided for @todayOffDayBadge.
  ///
  /// In ar, this message translates to:
  /// **'يوم إجازة'**
  String get todayOffDayBadge;

  /// No description provided for @todayMarkOffDay.
  ///
  /// In ar, this message translates to:
  /// **'تحويل ليوم إجازة'**
  String get todayMarkOffDay;

  /// No description provided for @todayResumeNormalDay.
  ///
  /// In ar, this message translates to:
  /// **'العودة ليوم عادي'**
  String get todayResumeNormalDay;

  /// No description provided for @todayOffDayBanner.
  ///
  /// In ar, this message translates to:
  /// **'اليوم مسجّل كإجازة — لا يكسر الـ Streak ويُستثنى من النسب.'**
  String get todayOffDayBanner;

  /// No description provided for @todayEmptyTasksTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما عندك مهام اليوم بعد'**
  String get todayEmptyTasksTitle;

  /// No description provided for @todayEmptyTasksSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول مهمة ليومك أو أنشئ مهام متكررة تظهر تلقائياً.'**
  String get todayEmptyTasksSubtitle;

  /// No description provided for @todayCarryoverBannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'لديك {count} مهام غير منجزة من يوم {date}'**
  String todayCarryoverBannerTitle(int count, String date);

  /// No description provided for @todayCarryoverButton.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل لليوم'**
  String get todayCarryoverButton;

  /// No description provided for @todayCarryoverDone.
  ///
  /// In ar, this message translates to:
  /// **'تم ترحيل {count} مهام إلى {date}'**
  String todayCarryoverDone(int count, String date);

  /// No description provided for @todayCarryoverSingleAction.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل للغد'**
  String get todayCarryoverSingleAction;

  /// No description provided for @todayCarryoverSingleDone.
  ///
  /// In ar, this message translates to:
  /// **'تم ترحيل المهمة إلى الغد'**
  String get todayCarryoverSingleDone;

  /// No description provided for @todayCarryoverAlreadyExists.
  ///
  /// In ar, this message translates to:
  /// **'المهمة مرحّلة بالفعل لهذا اليوم'**
  String get todayCarryoverAlreadyExists;

  /// No description provided for @todayDeleteTaskTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حذف المهمة'**
  String get todayDeleteTaskTooltip;

  /// No description provided for @todayAddSubtaskTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مهمة فرعية'**
  String get todayAddSubtaskTooltip;

  /// No description provided for @todayTaskDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المهمة'**
  String get todayTaskDeleted;

  /// No description provided for @todayAddTaskDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جديدة لليوم'**
  String get todayAddTaskDialogTitle;

  /// No description provided for @todayAddSubtaskDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهمة فرعية جديدة'**
  String get todayAddSubtaskDialogTitle;

  /// No description provided for @todayTaskTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: مراجعة الفصل الخامس...'**
  String get todayTaskTitleHint;

  /// No description provided for @saveAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get saveAction;

  /// No description provided for @cancelAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancelAction;

  /// No description provided for @addAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get addAction;

  /// No description provided for @todayQuickCaptureButton.
  ///
  /// In ar, this message translates to:
  /// **'كتابة سريعة'**
  String get todayQuickCaptureButton;

  /// No description provided for @todayQuickCaptureTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقاط ملاحظة سريعة'**
  String get todayQuickCaptureTitle;

  /// No description provided for @todayQuickCaptureHint.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف فوراً كسطر مرقّم في نهاية ملاحظات اليوم...'**
  String get todayQuickCaptureHint;

  /// No description provided for @todayQuickCaptureSaved.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة السطر إلى ملاحظات اليوم'**
  String get todayQuickCaptureSaved;

  /// No description provided for @todayNotesSavingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ...'**
  String get todayNotesSavingLabel;

  /// No description provided for @todayNotesTagsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم المستخرجة:'**
  String get todayNotesTagsTitle;

  /// No description provided for @todayNotRatedYet.
  ///
  /// In ar, this message translates to:
  /// **'غير مقيّم'**
  String get todayNotRatedYet;

  /// No description provided for @todayWastedTimeSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل تضييع وقت'**
  String get todayWastedTimeSheetTitle;

  /// No description provided for @todayWastedTimeReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get todayWastedTimeReasonLabel;

  /// No description provided for @todayWastedTimeMinutesLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدة (بالدقائق)'**
  String get todayWastedTimeMinutesLabel;

  /// No description provided for @todayWastedTimeNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة سريعة (اختياري)'**
  String get todayWastedTimeNoteHint;

  /// No description provided for @todayWastedTimeSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل {minutes} دقيقة — تدارك ما تبقى من يومك'**
  String todayWastedTimeSaved(int minutes);

  /// No description provided for @todayWastedTimeLogListTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل التشتت اليوم'**
  String get todayWastedTimeLogListTitle;

  /// No description provided for @todayWastedTimeDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف السجل'**
  String get todayWastedTimeDeleted;

  /// No description provided for @wasteReasonTelegram.
  ///
  /// In ar, this message translates to:
  /// **'تليجرام'**
  String get wasteReasonTelegram;

  /// No description provided for @wasteReasonWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get wasteReasonWhatsapp;

  /// No description provided for @wasteReasonYoutube.
  ///
  /// In ar, this message translates to:
  /// **'يوتيوب'**
  String get wasteReasonYoutube;

  /// No description provided for @wasteReasonSocial.
  ///
  /// In ar, this message translates to:
  /// **'تصفح عشوائي'**
  String get wasteReasonSocial;

  /// No description provided for @wasteReasonDaydreaming.
  ///
  /// In ar, this message translates to:
  /// **'سرحان'**
  String get wasteReasonDaydreaming;

  /// No description provided for @wasteReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get wasteReasonOther;

  /// No description provided for @closeDayTitle.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق اليوم والمحاسبة'**
  String get closeDayTitle;

  /// No description provided for @closeDayProductivityPrompt.
  ///
  /// In ar, this message translates to:
  /// **'درجة الإنتاجية (0 – 10)'**
  String get closeDayProductivityPrompt;

  /// No description provided for @closeDayAntiWastePrompt.
  ///
  /// In ar, this message translates to:
  /// **'عدم تضييع الوقت (0 – 10)'**
  String get closeDayAntiWastePrompt;

  /// No description provided for @closeDayHighlightHint.
  ///
  /// In ar, this message translates to:
  /// **'أحسن حاجة النهارده (اختياري)...'**
  String get closeDayHighlightHint;

  /// No description provided for @closeDayOffDaySwitch.
  ///
  /// In ar, this message translates to:
  /// **'احتساب اليوم كإجازة / مرض (Off Day)'**
  String get closeDayOffDaySwitch;

  /// No description provided for @closeDayCarryoverTomorrowSwitch.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل المهام غير المنجزة إلى الغد تلقائياً'**
  String get closeDayCarryoverTomorrowSwitch;

  /// No description provided for @closeDaySaveButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ وإغلاق اليوم'**
  String get closeDaySaveButton;

  /// No description provided for @closeDaySavedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ تقييم اليوم بنجاح'**
  String get closeDaySavedSnackbar;

  /// No description provided for @absenceDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بعودتك'**
  String get absenceDialogTitle;

  /// No description provided for @absenceDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'غبت {days} أيام. تحسبهم إجازة (Off Days) أم تقصير؟'**
  String absenceDialogBody(int days);

  /// No description provided for @absenceMarkOffButton.
  ///
  /// In ar, this message translates to:
  /// **'احتسابها إجازة (Off Days)'**
  String get absenceMarkOffButton;

  /// No description provided for @absenceMarkMissedButton.
  ///
  /// In ar, this message translates to:
  /// **'احتسابها تقصير'**
  String get absenceMarkMissedButton;

  /// No description provided for @absenceResolvedOff.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الأيام الفائتة كإجازة'**
  String get absenceResolvedOff;

  /// No description provided for @absenceResolvedMissed.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الأيام الفائتة وتوليد مهامها المتكررة'**
  String get absenceResolvedMissed;

  /// No description provided for @recurringTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهام المتكررة'**
  String get recurringTitle;

  /// No description provided for @recurringEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام متكررة بعد'**
  String get recurringEmptyTitle;

  /// No description provided for @recurringEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف مهامك اليومية الثابتة (ورد، أذكار، مراجعة) لتظهر تلقائياً في أيامها المحددة.'**
  String get recurringEmptySubtitle;

  /// No description provided for @recurringAddButton.
  ///
  /// In ar, this message translates to:
  /// **'مهمة متكررة جديدة'**
  String get recurringAddButton;

  /// No description provided for @recurringDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مهمة متكررة'**
  String get recurringDialogTitle;

  /// No description provided for @recurringTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المهمة المتكررة'**
  String get recurringTitleHint;

  /// No description provided for @recurringDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'أيام التكرار'**
  String get recurringDaysLabel;

  /// No description provided for @recurringSubtasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهام فرعية (مستوى واحد - اختياري)'**
  String get recurringSubtasksLabel;

  /// No description provided for @recurringAddSubtaskHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب خطوة فرعية...'**
  String get recurringAddSubtaskHint;

  /// No description provided for @recurringAddSubtaskButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خطوة'**
  String get recurringAddSubtaskButton;

  /// No description provided for @recurringDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المهمة المتكررة'**
  String get recurringDeleted;

  /// No description provided for @recurringEveryDayLabel.
  ///
  /// In ar, this message translates to:
  /// **'يومياً'**
  String get recurringEveryDayLabel;

  /// No description provided for @weekdayShortMon.
  ///
  /// In ar, this message translates to:
  /// **'إث'**
  String get weekdayShortMon;

  /// No description provided for @weekdayShortTue.
  ///
  /// In ar, this message translates to:
  /// **'ثل'**
  String get weekdayShortTue;

  /// No description provided for @weekdayShortWed.
  ///
  /// In ar, this message translates to:
  /// **'أر'**
  String get weekdayShortWed;

  /// No description provided for @weekdayShortThu.
  ///
  /// In ar, this message translates to:
  /// **'خم'**
  String get weekdayShortThu;

  /// No description provided for @weekdayShortFri.
  ///
  /// In ar, this message translates to:
  /// **'جم'**
  String get weekdayShortFri;

  /// No description provided for @weekdayShortSat.
  ///
  /// In ar, this message translates to:
  /// **'سب'**
  String get weekdayShortSat;

  /// No description provided for @weekdayShortSun.
  ///
  /// In ar, this message translates to:
  /// **'أح'**
  String get weekdayShortSun;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In ar, this message translates to:
  /// **'اللغة والاتجاه'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية (RTL)'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English (LTR)'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In ar, this message translates to:
  /// **'المظهر والثيم'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsDesignThemeSection.
  ///
  /// In ar, this message translates to:
  /// **'السمة البصرية (8 اتجاهات)'**
  String get settingsDesignThemeSection;

  /// No description provided for @settingsDayDefaultsSection.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات اليوم والمحاسبة'**
  String get settingsDayDefaultsSection;

  /// No description provided for @settingsDayCutoffLabel.
  ///
  /// In ar, this message translates to:
  /// **'ساعة بداية اليوم الجديد'**
  String get settingsDayCutoffLabel;

  /// No description provided for @settingsDayCutoffHelper.
  ///
  /// In ar, this message translates to:
  /// **'السجلات المنشأة قبل الساعة {hour}:00 تُحسب لليوم السابق (تطبّق على السجلات الجديدة فقط).'**
  String settingsDayCutoffHelper(int hour);

  /// No description provided for @settingsRecurringManageButton.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المهام المتكررة'**
  String get settingsRecurringManageButton;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الفاتح'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الداكن'**
  String get settingsThemeDark;

  /// No description provided for @settingsFoundationSection.
  ///
  /// In ar, this message translates to:
  /// **'حالة الأساس التقني'**
  String get settingsFoundationSection;

  /// No description provided for @settingsDriftStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة البيانات المحلية (Drift / SQLite)'**
  String get settingsDriftStatusTitle;

  /// No description provided for @settingsDriftStatusReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهزة ومتصلة محلياً — {count} جداول (التوقيتات UTC)'**
  String settingsDriftStatusReady(int count);

  /// No description provided for @settingsSupabaseStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة Supabase و RLS'**
  String get settingsSupabaseStatusTitle;

  /// No description provided for @settingsSupabaseStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'ملف الهجرة (SQL + RLS + Indexes) جاهز في المستودع بانتظار ربط المشروع'**
  String get settingsSupabaseStatusPending;

  /// No description provided for @settingsAuthTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب والمصادقة (Email + Password)'**
  String get settingsAuthTitle;

  /// No description provided for @settingsAuthSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تُفعّل في المرحلة 3 بعد ربط Supabase — القراءة والكتابة تعمل محلياً من Drift'**
  String get settingsAuthSubtitle;

  /// No description provided for @settingsBackToDesignLab.
  ///
  /// In ar, this message translates to:
  /// **'العودة لليوم'**
  String get settingsBackToDesignLab;

  /// No description provided for @placeholderSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيد البناء في المراحل القادمة'**
  String get placeholderSectionTitle;

  /// No description provided for @placeholderChallengesBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُبنى شاشة التحديات (Heatmap + Streak) في المرحلة 4.'**
  String get placeholderChallengesBody;

  /// No description provided for @placeholderAnalyticsBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُبنى شاشة التحليل التراكمي (يومي/أسبوعي/شهري) في المرحلة 4.'**
  String get placeholderAnalyticsBody;

  /// No description provided for @snackbarLanguageChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير اللغة فوراً'**
  String get snackbarLanguageChanged;

  /// No description provided for @snackbarTaskToggled.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة المهمة'**
  String get snackbarTaskToggled;

  /// No description provided for @snackbarDesignPreviewAction.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ محلياً'**
  String get snackbarDesignPreviewAction;

  /// No description provided for @undoAction.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undoAction;

  /// No description provided for @pomodoroPhase2Notice.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت Pomodoro يُفعّل في المرحلة القادمة (Phase 2 / الخطوة 5)'**
  String get pomodoroPhase2Notice;

  /// No description provided for @authSignInTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول للمزامنة'**
  String get authSignInTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب جديد'**
  String get authSignUpTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get authPasswordLabel;

  /// No description provided for @authSignInButton.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get authSignInButton;

  /// No description provided for @authSignUpButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get authSignUpButton;

  /// No description provided for @authSwitchToSignUp.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟ أنشئ حساباً'**
  String get authSwitchToSignUp;

  /// No description provided for @authSwitchToSignIn.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟ سجّل الدخول'**
  String get authSwitchToSignIn;

  /// No description provided for @authSignOutButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get authSignOutButton;

  /// No description provided for @authSignedInAs.
  ///
  /// In ar, this message translates to:
  /// **'متصل بالحساب: {email}'**
  String authSignedInAs(String email);

  /// No description provided for @authOfflineGuestMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع محلي بدون حساب — بياناتك محفوظة على جهازك'**
  String get authOfflineGuestMode;

  /// No description provided for @authSignInToSyncButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول / إنشاء حساب'**
  String get authSignInToSyncButton;

  /// No description provided for @authCheckEmailConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحساب — تأكد من بريدك الإلكتروني إذا كان التأكيد مفعلاً، أو سجّل الدخول.'**
  String get authCheckEmailConfirmation;

  /// No description provided for @syncSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة السحابية (Supabase)'**
  String get syncSectionTitle;

  /// No description provided for @syncNowButton.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get syncNowButton;

  /// No description provided for @syncingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المزامنة...'**
  String get syncingLabel;

  /// No description provided for @syncPendingCount.
  ///
  /// In ar, this message translates to:
  /// **'تعديلات بانتظار الرفع: {count}'**
  String syncPendingCount(int count);

  /// No description provided for @syncLastSyncedLabel.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة: {time}'**
  String syncLastSyncedLabel(String time);

  /// No description provided for @syncNeverSyncedLabel.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم المزامنة بعد'**
  String get syncNeverSyncedLabel;

  /// No description provided for @syncSuccessSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة بنجاح'**
  String get syncSuccessSnackbar;

  /// No description provided for @syncErrorPrefix.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت المزامنة: {error}'**
  String syncErrorPrefix(String error);

  /// No description provided for @settingsWeekStartLabel.
  ///
  /// In ar, this message translates to:
  /// **'بداية الأسبوع'**
  String get settingsWeekStartLabel;

  /// No description provided for @weekdayFullMon.
  ///
  /// In ar, this message translates to:
  /// **'الإثنين'**
  String get weekdayFullMon;

  /// No description provided for @weekdayFullTue.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get weekdayFullTue;

  /// No description provided for @weekdayFullWed.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get weekdayFullWed;

  /// No description provided for @weekdayFullThu.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get weekdayFullThu;

  /// No description provided for @weekdayFullFri.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get weekdayFullFri;

  /// No description provided for @weekdayFullSat.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get weekdayFullSat;

  /// No description provided for @weekdayFullSun.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get weekdayFullSun;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في محاسبة النفس'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'حاسبوا أنفسكم قبل أن تحاسبوا — أداة يومية هادئة للمهام والملاحظات والمحاسبة.'**
  String get onboardingStep1Subtitle;

  /// No description provided for @onboardingContinueOffline.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة محلياً بدون حساب حالياً'**
  String get onboardingContinueOffline;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In ar, this message translates to:
  /// **'ضبط إيقاع يومك وأسبوعك'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر بداية الأسبوع وساعة بداية اليوم الجديد (يمكنك تعديلها لاحقاً من الإعدادات).'**
  String get onboardingStep2Subtitle;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بأول عادة وتحدٍّ (اختياري)'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف مهمة متكررة يومية أو تحدياً لتظهر مباشرة في يومك.'**
  String get onboardingStep3Subtitle;

  /// No description provided for @onboardingFirstRecurringHint.
  ///
  /// In ar, this message translates to:
  /// **'مهمة متكررة يومية (اختياري، مثل: أذكار الصباح)'**
  String get onboardingFirstRecurringHint;

  /// No description provided for @onboardingFirstChallengeHint.
  ///
  /// In ar, this message translates to:
  /// **'أول تحدٍّ 30 يوماً (اختياري، مثل: بلا سوشيال أثناء المذاكرة)'**
  String get onboardingFirstChallengeHint;

  /// No description provided for @onboardingNextButton.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get onboardingNextButton;

  /// No description provided for @onboardingBackButton.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get onboardingBackButton;

  /// No description provided for @onboardingFinishButton.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get onboardingFinishButton;

  /// No description provided for @challengesEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحديات بعد'**
  String get challengesEmptyTitle;

  /// No description provided for @challengesEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ تحدياً بمدة محددة وتابع التزامك يومياً من 0 إلى 10 مع خريطة الألوان والـ Streak.'**
  String get challengesEmptySubtitle;

  /// No description provided for @challengesAddButton.
  ///
  /// In ar, this message translates to:
  /// **'تحدٍّ جديد'**
  String get challengesAddButton;

  /// No description provided for @challengesDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء تحدٍّ جديد'**
  String get challengesDialogTitle;

  /// No description provided for @challengesTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الالتزام بـ 4 ساعات تركيز يومياً'**
  String get challengesTitleHint;

  /// No description provided for @challengesDurationDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة التحدي (أيام)'**
  String get challengesDurationDaysLabel;

  /// No description provided for @challengesThresholdLabel.
  ///
  /// In ar, this message translates to:
  /// **'حد احتساب الـ Streak (0 – 10)'**
  String get challengesThresholdLabel;

  /// No description provided for @challengesAverageLabel.
  ///
  /// In ar, this message translates to:
  /// **'المتوسط: {avg}'**
  String challengesAverageLabel(String avg);

  /// No description provided for @challengesExtendButton.
  ///
  /// In ar, this message translates to:
  /// **'تمديد (+7 أيام)'**
  String get challengesExtendButton;

  /// No description provided for @challengesExtendedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم تمديد التحدي 7 أيام إضافية'**
  String get challengesExtendedSnackbar;

  /// No description provided for @challengesRateTodayTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييم اليوم ({date})'**
  String challengesRateTodayTitle(String date);

  /// No description provided for @challengesLowScoreReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'ما السبب وراء انخفاض التقييم اليوم؟ (اختياري)'**
  String get challengesLowScoreReasonHint;

  /// No description provided for @challengesSaveRatingButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التقييم'**
  String get challengesSaveRatingButton;

  /// No description provided for @challengesRatingSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ تقييم التحدي'**
  String get challengesRatingSaved;

  /// No description provided for @challengesHeatmapTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الالتزام اليومي'**
  String get challengesHeatmapTitle;

  /// No description provided for @challengesChartTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر الدرجة عبر الأيام'**
  String get challengesChartTitle;

  /// No description provided for @challengesDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف التحدي'**
  String get challengesDeleted;

  /// No description provided for @challengesActiveStatus.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get challengesActiveStatus;

  /// No description provided for @challengesPausedStatus.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get challengesPausedStatus;

  /// No description provided for @analyticsPeriodToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get analyticsPeriodToday;

  /// No description provided for @analyticsPeriodWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع'**
  String get analyticsPeriodWeek;

  /// No description provided for @analyticsPeriodMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get analyticsPeriodMonth;

  /// No description provided for @analyticsPeriodCustom.
  ///
  /// In ar, this message translates to:
  /// **'فترة مخصصة'**
  String get analyticsPeriodCustom;

  /// No description provided for @analyticsCumulativeCompletion.
  ///
  /// In ar, this message translates to:
  /// **'الإنجاز التراكمي'**
  String get analyticsCumulativeCompletion;

  /// No description provided for @analyticsAvgProductivity.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الإنتاجية'**
  String get analyticsAvgProductivity;

  /// No description provided for @analyticsAvgAntiWaste.
  ///
  /// In ar, this message translates to:
  /// **'متوسط حفظ الوقت'**
  String get analyticsAvgAntiWaste;

  /// No description provided for @analyticsOffDaysExcluded.
  ///
  /// In ar, this message translates to:
  /// **'أيام الإجازة المستثناة: {count}'**
  String analyticsOffDaysExcluded(int count);

  /// No description provided for @analyticsDailyChartTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدم الأيام في الفترة'**
  String get analyticsDailyChartTitle;

  /// No description provided for @analyticsWasteSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحليل لصوص الوقت'**
  String get analyticsWasteSectionTitle;

  /// No description provided for @analyticsPeakHourTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخطر ساعة في يومك'**
  String get analyticsPeakHourTitle;

  /// No description provided for @analyticsPeakHourValue.
  ///
  /// In ar, this message translates to:
  /// **'الساعة {hourLabel} ({minutes} د)'**
  String analyticsPeakHourValue(String hourLabel, int minutes);

  /// No description provided for @analyticsNoWasteData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دقائق مهدرة مسجلة في هذه الفترة — أحسنت!'**
  String get analyticsNoWasteData;

  /// No description provided for @analyticsYearlyHeatmapTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الإنتاجية (آخر 26 أسبوعاً)'**
  String get analyticsYearlyHeatmapTitle;

  /// No description provided for @analyticsSelectRangeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'اختيار نطاق تواريخ'**
  String get analyticsSelectRangeTooltip;

  /// No description provided for @navHub.
  ///
  /// In ar, this message translates to:
  /// **'البوابة'**
  String get navHub;

  /// No description provided for @navSearchTooltip.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get navSearchTooltip;

  /// No description provided for @navSettingsTooltip.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get navSettingsTooltip;

  /// No description provided for @todayStatRemaining.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ'**
  String get todayStatRemaining;

  /// No description provided for @todayStatCompleted.
  ///
  /// In ar, this message translates to:
  /// **'منجز'**
  String get todayStatCompleted;

  /// No description provided for @todayStatFocusTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت التركيز'**
  String get todayStatFocusTime;

  /// No description provided for @todayStatWasteTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت التضييع'**
  String get todayStatWasteTime;

  /// No description provided for @todayNetFocusLabel.
  ///
  /// In ar, this message translates to:
  /// **'صافي التركيز: {percent}%'**
  String todayNetFocusLabel(int percent);

  /// No description provided for @todayQuickAddHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف مهمة لليوم...'**
  String get todayQuickAddHint;

  /// No description provided for @todayTasksCountAndEstimate.
  ///
  /// In ar, this message translates to:
  /// **'المهام ({count}) · {minutes} د مقدّرة'**
  String todayTasksCountAndEstimate(int count, int minutes);

  /// No description provided for @todayOverdueSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهام متأخرة ({count})'**
  String todayOverdueSectionTitle(int count);

  /// No description provided for @todayHideCompleted.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المنجزة ({count})'**
  String todayHideCompleted(int count);

  /// No description provided for @todayShowCompleted.
  ///
  /// In ar, this message translates to:
  /// **'عرض المنجزة ({count})'**
  String todayShowCompleted(int count);

  /// No description provided for @todayFrozenBanner.
  ///
  /// In ar, this message translates to:
  /// **'هذا اليوم مجمّد — لا يمكن تعديل مهامه أو تواريخها.'**
  String get todayFrozenBanner;

  /// No description provided for @todayReopenDayButton.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح اليوم'**
  String get todayReopenDayButton;

  /// No description provided for @todayReopenWarningTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح يوم مجمّد'**
  String get todayReopenWarningTitle;

  /// No description provided for @todayReopenWarningBody.
  ///
  /// In ar, this message translates to:
  /// **'تم إغلاق هذا اليوم سابقاً. إعادة فتحه خلال 48 ساعة ستسمح بتعديل المهام وإعادة حساب إحصائياته فوراً.'**
  String get todayReopenWarningBody;

  /// No description provided for @todayReopenSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة فتح اليوم وتحديث الإحصائيات'**
  String get todayReopenSuccess;

  /// No description provided for @todayFrozenErrorSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'اليوم مجمّد — استخدم الترحيل لليوم لإنجاز المهام المتأخرة'**
  String get todayFrozenErrorSnackbar;

  /// No description provided for @todayEditTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المهمة'**
  String get todayEditTaskTitle;

  /// No description provided for @todayEstimatedMinutesLabel.
  ///
  /// In ar, this message translates to:
  /// **'التقدير (د)'**
  String get todayEstimatedMinutesLabel;

  /// No description provided for @todayCustomPomodoroLabel.
  ///
  /// In ar, this message translates to:
  /// **'بومودورو (د)'**
  String get todayCustomPomodoroLabel;

  /// No description provided for @todayPriorityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية (للترتيب البصري فقط)'**
  String get todayPriorityLabel;

  /// No description provided for @todayPriorityNone.
  ///
  /// In ar, this message translates to:
  /// **'عادية'**
  String get todayPriorityNone;

  /// No description provided for @todayPriorityLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفضة'**
  String get todayPriorityLow;

  /// No description provided for @todayPriorityMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get todayPriorityMedium;

  /// No description provided for @todayPriorityHigh.
  ///
  /// In ar, this message translates to:
  /// **'عالية'**
  String get todayPriorityHigh;

  /// No description provided for @todayTaskNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة على المهمة (حتى 2000 حرف)...'**
  String get todayTaskNoteHint;

  /// No description provided for @todayProjectLabel.
  ///
  /// In ar, this message translates to:
  /// **'المشروع / المادة'**
  String get todayProjectLabel;

  /// No description provided for @todayNoProject.
  ///
  /// In ar, this message translates to:
  /// **'بدون مشروع'**
  String get todayNoProject;

  /// No description provided for @todayCarrySingleToToday.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل لليوم'**
  String get todayCarrySingleToToday;

  /// No description provided for @hubTitle.
  ///
  /// In ar, this message translates to:
  /// **'البوابة'**
  String get hubTitle;

  /// No description provided for @hubSmartListsTitle.
  ///
  /// In ar, this message translates to:
  /// **'القوائم الذكية'**
  String get hubSmartListsTitle;

  /// No description provided for @hubSmartToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get hubSmartToday;

  /// No description provided for @hubSmartUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get hubSmartUpcoming;

  /// No description provided for @hubSmartInbox.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوارد'**
  String get hubSmartInbox;

  /// No description provided for @hubSmartCompleted.
  ///
  /// In ar, this message translates to:
  /// **'المكتملة'**
  String get hubSmartCompleted;

  /// No description provided for @hubRecurringTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهام المتكررة'**
  String get hubRecurringTitle;

  /// No description provided for @hubProjectsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع ومواد المذاكرة'**
  String get hubProjectsTitle;

  /// No description provided for @hubAddProjectButton.
  ///
  /// In ar, this message translates to:
  /// **'مشروع جديد'**
  String get hubAddProjectButton;

  /// No description provided for @hubShowArchivedProjects.
  ///
  /// In ar, this message translates to:
  /// **'عرض المؤرشفة'**
  String get hubShowArchivedProjects;

  /// No description provided for @hubProjectsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مشاريع بعد — أضف مواد المذاكرة لتتبع ساعاتها.'**
  String get hubProjectsEmpty;

  /// No description provided for @hubProjectArchiveAction.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get hubProjectArchiveAction;

  /// No description provided for @hubProjectUnarchiveAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الأرشفة'**
  String get hubProjectUnarchiveAction;

  /// No description provided for @hubProjectArchivedBadge.
  ///
  /// In ar, this message translates to:
  /// **'مؤرشف'**
  String get hubProjectArchivedBadge;

  /// No description provided for @hubProjectStats.
  ///
  /// In ar, this message translates to:
  /// **'{incomplete} متبقية · {estMin} د مقدّرة · {focusMin} د تركيز'**
  String hubProjectStats(int incomplete, int estMin, int focusMin);

  /// No description provided for @hubProjectNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم المشروع أو المادة (مثل: الفارماكولوجي)'**
  String get hubProjectNameHint;

  /// No description provided for @hubProjectColorLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get hubProjectColorLabel;

  /// No description provided for @hubProjectIconLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأيقونة'**
  String get hubProjectIconLabel;

  /// No description provided for @inboxTitle.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوارد (Inbox)'**
  String get inboxTitle;

  /// No description provided for @inboxAddHint.
  ///
  /// In ar, this message translates to:
  /// **'+ أضف فكرة أو مهمة غير مؤرخة...'**
  String get inboxAddHint;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوارد فارغ'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف المهام غير المؤرخة هنا ثم جدولها إلى أي يوم عندما يحين وقتها.'**
  String get inboxEmptySubtitle;

  /// No description provided for @inboxScheduleToDayAction.
  ///
  /// In ar, this message translates to:
  /// **'جدولة إلى يوم'**
  String get inboxScheduleToDayAction;

  /// No description provided for @inboxScheduleTodayAction.
  ///
  /// In ar, this message translates to:
  /// **'جدولة لليوم'**
  String get inboxScheduleTodayAction;

  /// No description provided for @inboxScheduledSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تمت جدولة المهمة إلى {date} وأرشفتها من الـ Inbox'**
  String inboxScheduledSnackbar(String date);

  /// No description provided for @upcomingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام قادمة مجدولة.'**
  String get upcomingEmpty;

  /// No description provided for @completedEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام مكتملة بعد.'**
  String get completedEmpty;

  /// No description provided for @timerScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت التركيز'**
  String get timerScreenTitle;

  /// No description provided for @timerSelectTaskPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختر مهمة...'**
  String get timerSelectTaskPrompt;

  /// No description provided for @timerStartFocus.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التركيز'**
  String get timerStartFocus;

  /// No description provided for @timerPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In ar, this message translates to:
  /// **'استئناف'**
  String get timerResume;

  /// No description provided for @timerFinishSave.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء وحفظ'**
  String get timerFinishSave;

  /// No description provided for @timerDiscard.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الجلسة'**
  String get timerDiscard;

  /// No description provided for @timerModeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوضع'**
  String get timerModeLabel;

  /// No description provided for @timerModeCountdown.
  ///
  /// In ar, this message translates to:
  /// **'عدّ تنازلي'**
  String get timerModeCountdown;

  /// No description provided for @timerModeStopwatch.
  ///
  /// In ar, this message translates to:
  /// **'ساعة إيقاف'**
  String get timerModeStopwatch;

  /// No description provided for @timerPresetsLabel.
  ///
  /// In ar, this message translates to:
  /// **'القوالب الجاهزة'**
  String get timerPresetsLabel;

  /// No description provided for @timerCustomDurationLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة مخصصة ({minutes} دقيقة)'**
  String timerCustomDurationLabel(int minutes);

  /// No description provided for @timerManualSessionButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة جلسة يدوية'**
  String get timerManualSessionButton;

  /// No description provided for @timerManualSessionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة جلسة تركيز يدوياً'**
  String get timerManualSessionTitle;

  /// No description provided for @timerManualDurationMinutes.
  ///
  /// In ar, this message translates to:
  /// **'المدة (بالدقائق)'**
  String get timerManualDurationMinutes;

  /// No description provided for @timerManualDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get timerManualDateLabel;

  /// No description provided for @timerManualSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الجلسة اليدوية ({minutes} دقيقة)'**
  String timerManualSaved(int minutes);

  /// No description provided for @timerSwitchTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختيار / تبديل المهمة'**
  String get timerSwitchTaskTitle;

  /// No description provided for @timerSwitchTaskNotice.
  ///
  /// In ar, this message translates to:
  /// **'تبديل المهمة الآن سيحفظ الجزء المنقضي ويبدأ جلسة متتالية للمهمة الجديدة.'**
  String get timerSwitchTaskNotice;

  /// No description provided for @timerFinishedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت! اكتملت جلسة التركيز'**
  String get timerFinishedTitle;

  /// No description provided for @timerStartAnother.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ جلسة جديدة'**
  String get timerStartAnother;

  /// No description provided for @timerCloseButton.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get timerCloseButton;

  /// No description provided for @timerMinimizeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تصغير المؤقت'**
  String get timerMinimizeTooltip;

  /// No description provided for @timerPartialSaveTitle.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الجلسة الجزئية'**
  String get timerPartialSaveTitle;

  /// No description provided for @timerPartialSaveBody.
  ///
  /// In ar, this message translates to:
  /// **'تم احتساب {minutes} دقيقة تركيز (لا تُحسب كبومودورو مكتمل). هل توقفك كان بسبب مقاطعة؟'**
  String timerPartialSaveBody(int minutes);

  /// No description provided for @timerInterruptionReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'سبب المقاطعة (اختياري — يسجل في لصوص الوقت)'**
  String get timerInterruptionReasonLabel;

  /// No description provided for @timerInterruptionSkip.
  ///
  /// In ar, this message translates to:
  /// **'حفظ بدون تسجيل تضييع'**
  String get timerInterruptionSkip;

  /// No description provided for @timerInterruptionSaveWithWaste.
  ///
  /// In ar, this message translates to:
  /// **'حفظ + تسجيل التضييع'**
  String get timerInterruptionSaveWithWaste;

  /// No description provided for @timerRecoveryBanner.
  ///
  /// In ar, this message translates to:
  /// **'جلسة لم تكتمل ({minutes} دقيقة) — ماذا تريد أن تفعل؟'**
  String timerRecoveryBanner(int minutes);

  /// No description provided for @timerRecoverySave.
  ///
  /// In ar, this message translates to:
  /// **'احفظها بـ {minutes} د'**
  String timerRecoverySave(int minutes);

  /// No description provided for @timerRecoveryDiscard.
  ///
  /// In ar, this message translates to:
  /// **'ألغِها'**
  String get timerRecoveryDiscard;

  /// No description provided for @analyticsFocusSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص التركيز والمشاريع'**
  String get analyticsFocusSummaryTitle;

  /// No description provided for @analyticsTotalFocusHours.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي التركيز'**
  String get analyticsTotalFocusHours;

  /// No description provided for @analyticsCompletedPomodoros.
  ///
  /// In ar, this message translates to:
  /// **'{count} بومودورو مكتمل'**
  String analyticsCompletedPomodoros(int count);

  /// No description provided for @analyticsNetFocusRatio.
  ///
  /// In ar, this message translates to:
  /// **'صافي التركيز'**
  String get analyticsNetFocusRatio;

  /// No description provided for @analyticsProjectDonutTitle.
  ///
  /// In ar, this message translates to:
  /// **'توزيع وقت المشاريع'**
  String get analyticsProjectDonutTitle;

  /// No description provided for @analyticsNoFocusData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد جلسات تركيز مسجلة في هذه الفترة.'**
  String get analyticsNoFocusData;

  /// No description provided for @analyticsUnassignedProject.
  ///
  /// In ar, this message translates to:
  /// **'عام / بدون مشروع'**
  String get analyticsUnassignedProject;

  /// No description provided for @analyticsMinutesUnit.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} د'**
  String analyticsMinutesUnit(int minutes);

  /// No description provided for @syncSchemaOutdatedError.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديث التطبيق — إصدار المخطط على الخادم أحدث من هذا التطبيق.'**
  String get syncSchemaOutdatedError;

  /// No description provided for @settingsBackupSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي والتشخيص'**
  String get settingsBackupSectionTitle;

  /// No description provided for @settingsCreateBackupButton.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية محلية (JSON + SQLite)'**
  String get settingsCreateBackupButton;

  /// No description provided for @settingsBackupCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ النسخة الاحتياطية في: {path}'**
  String settingsBackupCreated(String path);

  /// No description provided for @settingsDiagnosticsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تشخيص المزامنة والقاعدة (Diagnostics)'**
  String get settingsDiagnosticsTitle;

  /// No description provided for @settingsDiagnosticsDbSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم قاعدة Drift: {size}'**
  String settingsDiagnosticsDbSize(String size);

  /// No description provided for @settingsDiagnosticsStaleWarning.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: مرّت 5 أيام أو أكثر بدون مزامنة!'**
  String get settingsDiagnosticsStaleWarning;

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'بحث في المهام والملاحظات'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في العناوين، الملاحظات، أو #الوسوم...'**
  String get searchHint;

  /// No description provided for @searchEmptyPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة للبحث في مهامك وملاحظاتك وصندوق الوارد.'**
  String get searchEmptyPrompt;

  /// No description provided for @searchNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة.'**
  String get searchNoResults;

  /// No description provided for @compactModeTimerTab.
  ///
  /// In ar, this message translates to:
  /// **'المؤقت'**
  String get compactModeTimerTab;

  /// No description provided for @compactModeTasksTab.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get compactModeTasksTab;

  /// No description provided for @timerSessionSavedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ جلسة التركيز'**
  String get timerSessionSavedSnackbar;

  /// No description provided for @timerDiscardConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء جلسة التركيز؟'**
  String get timerDiscardConfirmTitle;

  /// No description provided for @timerDiscardConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف الوقت المنقضي لهذه الجلسة دون حفظه.'**
  String get timerDiscardConfirmBody;

  /// No description provided for @timerManualPickTimeButton.
  ///
  /// In ar, this message translates to:
  /// **'تغيير وقت البداية'**
  String get timerManualPickTimeButton;

  /// No description provided for @timerMinutesInputLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدقائق'**
  String get timerMinutesInputLabel;

  /// No description provided for @todayRescheduleLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة جدولة'**
  String get todayRescheduleLabel;

  /// No description provided for @todayRescheduleToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get todayRescheduleToday;

  /// No description provided for @todayRescheduleTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غداً'**
  String get todayRescheduleTomorrow;

  /// No description provided for @todayRescheduleNextWeek.
  ///
  /// In ar, this message translates to:
  /// **'بعد 7 أيام'**
  String get todayRescheduleNextWeek;

  /// No description provided for @todayReschedulePickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختيار تاريخ'**
  String get todayReschedulePickDate;

  /// No description provided for @analyticsPeriodWasteSummary.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المهدر في الفترة: {minutes} دقيقة'**
  String analyticsPeriodWasteSummary(int minutes);

  /// No description provided for @analyticsHoursMinutesUnit.
  ///
  /// In ar, this message translates to:
  /// **'{hours} س {minutes} د'**
  String analyticsHoursMinutesUnit(int hours, int minutes);

  /// No description provided for @analyticsLegendCompleted.
  ///
  /// In ar, this message translates to:
  /// **'الإنجاز'**
  String get analyticsLegendCompleted;

  /// No description provided for @analyticsLegendOffDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم إجازة'**
  String get analyticsLegendOffDay;

  /// No description provided for @analyticsHeatmapLegendLow.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get analyticsHeatmapLegendLow;

  /// No description provided for @analyticsHeatmapLegendHigh.
  ///
  /// In ar, this message translates to:
  /// **'أكثر'**
  String get analyticsHeatmapLegendHigh;

  /// No description provided for @settingsPomodoroSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المؤقت (Pomodoro)'**
  String get settingsPomodoroSectionTitle;

  /// No description provided for @settingsPomodoroFocusMin.
  ///
  /// In ar, this message translates to:
  /// **'مدة التركيز الافتراضية (دقائق)'**
  String get settingsPomodoroFocusMin;

  /// No description provided for @settingsShortBreakMin.
  ///
  /// In ar, this message translates to:
  /// **'الاستراحة القصيرة (دقائق)'**
  String get settingsShortBreakMin;

  /// No description provided for @settingsLongBreakMin.
  ///
  /// In ar, this message translates to:
  /// **'الاستراحة الطويلة (دقائق)'**
  String get settingsLongBreakMin;

  /// No description provided for @settingsAutoStartBreak.
  ///
  /// In ar, this message translates to:
  /// **'بدء الاستراحة تلقائياً'**
  String get settingsAutoStartBreak;

  /// No description provided for @settingsAutoStartPomodoro.
  ///
  /// In ar, this message translates to:
  /// **'بدء جلسة التركيز تلقائياً'**
  String get settingsAutoStartPomodoro;

  /// No description provided for @settingsDisableBreaks.
  ///
  /// In ar, this message translates to:
  /// **'تعطيل الاستراحات'**
  String get settingsDisableBreaks;

  /// No description provided for @todayMoveOldOverdueButton.
  ///
  /// In ar, this message translates to:
  /// **'نقل الأقدم من 7 أيام للوارد'**
  String get todayMoveOldOverdueButton;

  /// No description provided for @todayMoveOldOverdueDone.
  ///
  /// In ar, this message translates to:
  /// **'تم نقل {count} مهام متأخرة قديمة إلى صندوق الوارد'**
  String todayMoveOldOverdueDone(int count);

  /// No description provided for @syncBannerSyncNow.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get syncBannerSyncNow;

  /// No description provided for @syncTooltipSynced.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة السحابية'**
  String get syncTooltipSynced;

  /// No description provided for @syncTooltipPending.
  ///
  /// In ar, this message translates to:
  /// **'{count} تغييرات بانتظار المزامنة'**
  String syncTooltipPending(int count);

  /// No description provided for @syncTooltipSyncing.
  ///
  /// In ar, this message translates to:
  /// **'جاري المزامنة...'**
  String get syncTooltipSyncing;

  /// No description provided for @syncTooltipError.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت المزامنة — اضغط للمحاولة'**
  String get syncTooltipError;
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
