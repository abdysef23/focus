// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Muhasabat Al-Nafs';

  @override
  String get navToday => 'Today';

  @override
  String get navChallenges => 'Challenges';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navMore => 'More';

  @override
  String get languageShortAr => 'AR';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageToggleTooltip => 'Switch language (Arabic / English)';

  @override
  String get themeModeToggleTooltip => 'Toggle Light / Dark mode';

  @override
  String get designLabBannerTitle => 'Design Lab';

  @override
  String get designLabBannerSubtitle =>
      'Compare 8 visual directions on the Today screen in both languages and light/dark modes';

  @override
  String get designLabSelectDirection => 'Design Direction';

  @override
  String get designLabLightMode => 'Light';

  @override
  String get designLabDarkMode => 'Dark';

  @override
  String get designLabFontLabel => 'Font';

  @override
  String get designLabDensityLabel => 'Density';

  @override
  String get designLabRadiusLabel => 'Radius';

  @override
  String get designLabStyleLabel => 'Character';

  @override
  String get designLabPreviewOnlyNotice =>
      'Phase 1 Preview — sample data for choosing your design direction';

  @override
  String get designLabOpenSettings => 'Settings & Foundation';

  @override
  String get designLabHidePanel => 'Collapse Lab Bar';

  @override
  String get designLabShowPanel => 'Show Lab Bar';

  @override
  String get dir1Name => '1. Paper Serenity';

  @override
  String get dir1Tagline => 'Warm · Calm · Ink & Parchment';

  @override
  String get dir2Name => '2. Focus Oasis';

  @override
  String get dir2Tagline => 'Emerald Teal · Balanced · Easy on eyes';

  @override
  String get dir3Name => '3. Crisp Horizon';

  @override
  String get dir3Tagline => 'Geometric · Clean Cobalt · High clarity';

  @override
  String get dir4Name => '4. Inked Midnight';

  @override
  String get dir4Tagline => 'Deep contrast · Amber accents · Focused';

  @override
  String get dir5Name => '5. Athletic Pulse';

  @override
  String get dir5Tagline => 'Energetic · Bold metrics · Momentum';

  @override
  String get dir6Name => '6. Clay & Stone';

  @override
  String get dir6Tagline => 'Soft earth · Rounded cards · Organic';

  @override
  String get dir7Name => '7. Compact Ledger';

  @override
  String get dir7Tagline => 'High density · Clean rules · Desktop-first';

  @override
  String get dir8Name => '8. Emerald & Gold';

  @override
  String get dir8Tagline => 'Modern classic · Refined calm · Grounded';

  @override
  String get todayHeaderDateSample => 'Friday, Dec 11, 2026';

  @override
  String get todayHeaderHijriSample => '1 Rajab 1448 AH';

  @override
  String todayStreakLabel(int count) {
    return '$count day streak';
  }

  @override
  String get todayProgressRingLabel => 'Completion';

  @override
  String todayTasksSummary(int done, int total) {
    return '$done of $total tasks';
  }

  @override
  String get todayQuickScoresTitle => 'Daily Check-in';

  @override
  String get todayProductivityLabel => 'Productivity';

  @override
  String get todayAntiWasteLabel => 'Time Guard';

  @override
  String get todayHighlightLabel => 'Best thing today';

  @override
  String get todayHighlightSample =>
      'Finished the algorithms summary without opening Telegram during the session.';

  @override
  String get todayTasksSectionTitle => 'Today\'s Tasks';

  @override
  String get todayAddTaskButton => 'New Task';

  @override
  String get todayWastedTimeButton => 'Wasted Time';

  @override
  String get todayCloseDayButton => 'Close Day';

  @override
  String get todayStartPomodoro => 'Start Pomodoro';

  @override
  String get todayRecurringBadge => 'Recurring';

  @override
  String get todayCarriedOverBadge => 'Carried over';

  @override
  String todaySubtasksProgress(int done, int total) {
    return '$done/$total subtasks';
  }

  @override
  String get sampleTask1Title => 'Morning Adhkar & Quran Wird';

  @override
  String get sampleTask2Title => 'Study Computer Networks — Chapter 4';

  @override
  String get sampleTask2Sub1 => 'Read summary and solve review questions';

  @override
  String get sampleTask2Sub2 => 'Hands-on TCP flow exercise';

  @override
  String get sampleTask2Sub3 => 'Review flash cards';

  @override
  String get sampleTask3Title => 'Review yesterday\'s coding problem';

  @override
  String get sampleTask4Title => 'Plan tomorrow before sleep';

  @override
  String get todayNotesTitle => 'Today\'s Numbered Notes';

  @override
  String get todayInsertTimeButton => 'Insert Time';

  @override
  String get todayAutoSavedLabel => 'Auto-saved';

  @override
  String get todayNotesHint =>
      'Write your notes here... auto-numbered on every new line (e.g. 1. ...)';

  @override
  String get sampleNotesContent =>
      '1. [09:10 AM] Started the first study block with a clear mind.\n2. [11:25 AM] Noticed a quick drift toward #telegram and recovered after 10 minutes.\n3. [04:15 PM] Muting phone notifications doubled my focus.';

  @override
  String todayTimeWasteSummary(int minutes) {
    return 'Time lost today: $minutes min';
  }

  @override
  String get todayTimeWasteSampleReason => 'Telegram · 15m';

  @override
  String get todayOffDayBadge => 'Off Day';

  @override
  String get todayMarkOffDay => 'Mark as Off Day';

  @override
  String get todayResumeNormalDay => 'Switch to Normal Day';

  @override
  String get todayOffDayBanner =>
      'Today is marked as an Off Day — streak is preserved and excluded from stats.';

  @override
  String get todayEmptyTasksTitle => 'No tasks for today yet';

  @override
  String get todayEmptyTasksSubtitle =>
      'Add your first task or set up recurring tasks that appear automatically.';

  @override
  String todayCarryoverBannerTitle(int count, String date) {
    return 'You have $count unfinished tasks from $date';
  }

  @override
  String get todayCarryoverButton => 'Carry over';

  @override
  String todayCarryoverDone(int count, String date) {
    return 'Carried over $count tasks to $date';
  }

  @override
  String get todayCarryoverSingleAction => 'Carry to tomorrow';

  @override
  String get todayCarryoverSingleDone => 'Task carried over to tomorrow';

  @override
  String get todayCarryoverAlreadyExists =>
      'Task is already carried over to that day';

  @override
  String get todayDeleteTaskTooltip => 'Delete task';

  @override
  String get todayAddSubtaskTooltip => 'Add subtask';

  @override
  String get todayTaskDeleted => 'Task deleted';

  @override
  String get todayAddTaskDialogTitle => 'New Task for Today';

  @override
  String get todayAddSubtaskDialogTitle => 'New Subtask';

  @override
  String get todayTaskTitleHint => 'e.g. Review Chapter 5...';

  @override
  String get saveAction => 'Save';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get addAction => 'Add';

  @override
  String get todayQuickCaptureButton => 'Quick Capture';

  @override
  String get todayQuickCaptureTitle => 'Quick Note Capture';

  @override
  String get todayQuickCaptureHint =>
      'Appended immediately as a numbered line to today\'s notes...';

  @override
  String get todayQuickCaptureSaved => 'Note line added to today\'s log';

  @override
  String get todayNotesSavingLabel => 'Saving...';

  @override
  String get todayNotesTagsTitle => 'Extracted tags:';

  @override
  String get todayNotRatedYet => 'Not rated';

  @override
  String get todayWastedTimeSheetTitle => 'Log Time Waste';

  @override
  String get todayWastedTimeReasonLabel => 'Reason';

  @override
  String get todayWastedTimeMinutesLabel => 'Duration (minutes)';

  @override
  String get todayWastedTimeNoteHint => 'Quick note (optional)';

  @override
  String todayWastedTimeSaved(int minutes) {
    return 'Logged $minutes min — reclaim the rest of your day';
  }

  @override
  String get todayWastedTimeLogListTitle => 'Today\'s distractions';

  @override
  String get todayWastedTimeDeleted => 'Entry deleted';

  @override
  String get wasteReasonTelegram => 'Telegram';

  @override
  String get wasteReasonWhatsapp => 'WhatsApp';

  @override
  String get wasteReasonYoutube => 'YouTube';

  @override
  String get wasteReasonSocial => 'Random browsing';

  @override
  String get wasteReasonDaydreaming => 'Daydreaming';

  @override
  String get wasteReasonOther => 'Other';

  @override
  String get closeDayTitle => 'Close Day Check-in';

  @override
  String get closeDayProductivityPrompt => 'Productivity Score (0 – 10)';

  @override
  String get closeDayAntiWastePrompt => 'Anti-Waste Score (0 – 10)';

  @override
  String get closeDayHighlightHint => 'Best thing today (optional)...';

  @override
  String get closeDayOffDaySwitch => 'Mark today as Off Day / Sick day';

  @override
  String get closeDayCarryoverTomorrowSwitch =>
      'Carry unfinished tasks to tomorrow automatically';

  @override
  String get closeDaySaveButton => 'Save & Close Day';

  @override
  String get closeDaySavedSnackbar => 'Daily check-in saved';

  @override
  String get absenceDialogTitle => 'Welcome Back';

  @override
  String absenceDialogBody(int days) {
    return 'You were away for $days days. Count them as Off Days or missed days?';
  }

  @override
  String get absenceMarkOffButton => 'Count as Off Days';

  @override
  String get absenceMarkMissedButton => 'Count as Missed';

  @override
  String get absenceResolvedOff => 'Past days marked as Off Days';

  @override
  String get absenceResolvedMissed =>
      'Past days marked as normal and recurring tasks generated';

  @override
  String get recurringTitle => 'Recurring Tasks';

  @override
  String get recurringEmptyTitle => 'No recurring templates yet';

  @override
  String get recurringEmptySubtitle =>
      'Add daily habits (Adhkar, Quran, review) to appear automatically on chosen weekdays.';

  @override
  String get recurringAddButton => 'New Recurring Task';

  @override
  String get recurringDialogTitle => 'Create Recurring Task';

  @override
  String get recurringTitleHint => 'Recurring task title';

  @override
  String get recurringDaysLabel => 'Repeat on days';

  @override
  String get recurringSubtasksLabel => 'Subtasks (1 level - optional)';

  @override
  String get recurringAddSubtaskHint => 'Add a subtask step...';

  @override
  String get recurringAddSubtaskButton => 'Add Step';

  @override
  String get recurringDeleted => 'Recurring template deleted';

  @override
  String get recurringEveryDayLabel => 'Every day';

  @override
  String get weekdayShortMon => 'Mon';

  @override
  String get weekdayShortTue => 'Tue';

  @override
  String get weekdayShortWed => 'Wed';

  @override
  String get weekdayShortThu => 'Thu';

  @override
  String get weekdayShortFri => 'Fri';

  @override
  String get weekdayShortSat => 'Sat';

  @override
  String get weekdayShortSun => 'Sun';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageSection => 'Language & Direction';

  @override
  String get settingsLanguageArabic => 'العربية (RTL)';

  @override
  String get settingsLanguageEnglish => 'English (LTR)';

  @override
  String get settingsAppearanceSection => 'Appearance & Theme';

  @override
  String get settingsDesignThemeSection => 'Visual Theme (8 Directions)';

  @override
  String get settingsDayDefaultsSection => 'Day & Accountability Defaults';

  @override
  String get settingsDayCutoffLabel => 'Logical day cutoff hour';

  @override
  String settingsDayCutoffHelper(int hour) {
    return 'Records created before $hour:00 count toward the previous day (applies to new records only).';
  }

  @override
  String get settingsRecurringManageButton => 'Manage Recurring Tasks';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light mode';

  @override
  String get settingsThemeDark => 'Dark mode';

  @override
  String get settingsFoundationSection => 'Technical Foundation Status';

  @override
  String get settingsDriftStatusTitle => 'Local Database (Drift / SQLite)';

  @override
  String settingsDriftStatusReady(int count) {
    return 'Ready locally — $count tables (UTC timestamps)';
  }

  @override
  String get settingsSupabaseStatusTitle => 'Supabase Sync & RLS';

  @override
  String get settingsSupabaseStatusPending =>
      'Migration SQL (RLS + Indexes) prepared in repo, awaiting project connection';

  @override
  String get settingsAuthTitle => 'Account & Auth (Email + Password)';

  @override
  String get settingsAuthSubtitle =>
      'Enabled in Stage 3 once Supabase is connected — reads/writes work locally via Drift';

  @override
  String get placeholderSectionTitle => 'Coming in Upcoming Phases';

  @override
  String get placeholderChallengesBody =>
      'Challenges (Heatmap + Streak) will be built in Stage 4.';

  @override
  String get placeholderAnalyticsBody =>
      'Cumulative Analytics (Daily/Weekly/Monthly) will be built in Stage 4.';

  @override
  String get snackbarLanguageChanged => 'Language updated immediately';

  @override
  String get snackbarTaskToggled => 'Task status updated';

  @override
  String get snackbarDesignPreviewAction => 'Saved locally';

  @override
  String get undoAction => 'Undo';

  @override
  String get pomodoroPhase2Notice =>
      'Pomodoro timer activates in the next focus stage';

  @override
  String get authSignInTitle => 'Sign In to Sync';

  @override
  String get authSignUpTitle => 'Create Account';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authSignInButton => 'Sign In';

  @override
  String get authSignUpButton => 'Sign Up';

  @override
  String get authSwitchToSignUp => 'No account yet? Create one';

  @override
  String get authSwitchToSignIn => 'Already have an account? Sign in';

  @override
  String get authSignOutButton => 'Sign Out';

  @override
  String authSignedInAs(String email) {
    return 'Signed in as: $email';
  }

  @override
  String get authOfflineGuestMode =>
      'Local offline mode — your data is saved on this device';

  @override
  String get authSignInToSyncButton => 'Sign In / Create Account';

  @override
  String get authCheckEmailConfirmation =>
      'Account created — check your email if confirmation is required, or sign in.';

  @override
  String get syncSectionTitle => 'Cloud Sync (Supabase)';

  @override
  String get syncNowButton => 'Sync Now';

  @override
  String get syncingLabel => 'Syncing...';

  @override
  String syncPendingCount(int count) {
    return 'Pending local changes: $count';
  }

  @override
  String syncLastSyncedLabel(String time) {
    return 'Last synced: $time';
  }

  @override
  String get syncNeverSyncedLabel => 'Not synced yet';

  @override
  String get syncSuccessSnackbar => 'Sync completed';

  @override
  String syncErrorPrefix(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get settingsWeekStartLabel => 'Week starts on';

  @override
  String get weekdayFullMon => 'Monday';

  @override
  String get weekdayFullTue => 'Tuesday';

  @override
  String get weekdayFullWed => 'Wednesday';

  @override
  String get weekdayFullThu => 'Thursday';

  @override
  String get weekdayFullFri => 'Friday';

  @override
  String get weekdayFullSat => 'Saturday';

  @override
  String get weekdayFullSun => 'Sunday';

  @override
  String get onboardingStep1Title => 'Welcome to Muhasabat Al-Nafs';

  @override
  String get onboardingStep1Subtitle =>
      'Hold yourself gently accountable — a calm daily companion for tasks, notes, and reflection.';

  @override
  String get onboardingContinueOffline => 'Continue offline for now';

  @override
  String get onboardingStep2Title => 'Set Your Day & Week Rhythm';

  @override
  String get onboardingStep2Subtitle =>
      'Choose your week start day and logical day cutoff hour (changeable anytime in Settings).';

  @override
  String get onboardingStep3Title =>
      'Start With a Habit & Challenge (Optional)';

  @override
  String get onboardingStep3Subtitle =>
      'Add a recurring daily task or challenge to kick off your Today view.';

  @override
  String get onboardingFirstRecurringHint =>
      'Daily recurring task (optional, e.g. Morning Adhkar)';

  @override
  String get onboardingFirstChallengeHint =>
      'First 30-day challenge (optional, e.g. No social media while studying)';

  @override
  String get onboardingNextButton => 'Next';

  @override
  String get onboardingBackButton => 'Back';

  @override
  String get onboardingFinishButton => 'Get Started';

  @override
  String get challengesEmptyTitle => 'No challenges yet';

  @override
  String get challengesEmptySubtitle =>
      'Create a time-bound challenge, rate daily commitment 0–10, and track your heatmap & streak.';

  @override
  String get challengesAddButton => 'New Challenge';

  @override
  String get challengesDialogTitle => 'Create Challenge';

  @override
  String get challengesTitleHint => 'e.g. 4 hours of focused study daily';

  @override
  String get challengesDurationDaysLabel => 'Duration (days)';

  @override
  String get challengesThresholdLabel => 'Streak threshold (0 – 10)';

  @override
  String challengesAverageLabel(String avg) {
    return 'Average: $avg';
  }

  @override
  String get challengesExtendButton => 'Extend (+7 days)';

  @override
  String get challengesExtendedSnackbar => 'Challenge extended by 7 days';

  @override
  String challengesRateTodayTitle(String date) {
    return 'Rate Today ($date)';
  }

  @override
  String get challengesLowScoreReasonHint =>
      'What caused a lower score today? (optional)';

  @override
  String get challengesSaveRatingButton => 'Save Rating';

  @override
  String get challengesRatingSaved => 'Challenge rating saved';

  @override
  String get challengesHeatmapTitle => 'Daily Commitment Heatmap';

  @override
  String get challengesChartTitle => 'Score Trend';

  @override
  String get challengesDeleted => 'Challenge deleted';

  @override
  String get challengesActiveStatus => 'Active';

  @override
  String get challengesPausedStatus => 'Paused';

  @override
  String get analyticsPeriodToday => 'Today';

  @override
  String get analyticsPeriodWeek => 'Week';

  @override
  String get analyticsPeriodMonth => 'Month';

  @override
  String get analyticsPeriodCustom => 'Custom';

  @override
  String get analyticsCumulativeCompletion => 'Cumulative Completion';

  @override
  String get analyticsAvgProductivity => 'Avg Productivity';

  @override
  String get analyticsAvgAntiWaste => 'Avg Time Guard';

  @override
  String analyticsOffDaysExcluded(int count) {
    return 'Excluded Off Days: $count';
  }

  @override
  String get analyticsDailyChartTitle => 'Daily Completion in Period';

  @override
  String get analyticsWasteSectionTitle => 'Time Thieves Analysis';

  @override
  String get analyticsPeakHourTitle => 'Peak Distraction Hour';

  @override
  String analyticsPeakHourValue(String hourLabel, int minutes) {
    return '$hourLabel (${minutes}m)';
  }

  @override
  String get analyticsNoWasteData =>
      'No wasted time logged in this period — great focus!';

  @override
  String get analyticsYearlyHeatmapTitle =>
      'Productivity Heatmap (Last 26 Weeks)';

  @override
  String get analyticsSelectRangeTooltip => 'Pick date range';

  @override
  String get navHub => 'Hub';

  @override
  String get navSearchTooltip => 'Search';

  @override
  String get navSettingsTooltip => 'Settings';

  @override
  String get todayStatRemaining => 'Remaining';

  @override
  String get todayStatCompleted => 'Completed';

  @override
  String get todayStatFocusTime => 'Focus Time';

  @override
  String get todayStatWasteTime => 'Wasted';

  @override
  String todayNetFocusLabel(int percent) {
    return 'Net Focus: $percent%';
  }

  @override
  String get todayQuickAddHint => 'Add a task...';

  @override
  String todayTasksCountAndEstimate(int count, int minutes) {
    return 'Tasks ($count) · ${minutes}m est';
  }

  @override
  String todayOverdueSectionTitle(int count) {
    return 'Overdue ($count)';
  }

  @override
  String todayHideCompleted(int count) {
    return 'Hide Completed ($count)';
  }

  @override
  String todayShowCompleted(int count) {
    return 'Show Completed ($count)';
  }

  @override
  String get todayFrozenBanner =>
      'This day is frozen — its tasks and dates cannot be edited.';

  @override
  String get todayReopenDayButton => 'Reopen Day';

  @override
  String get todayReopenWarningTitle => 'Reopen Frozen Day';

  @override
  String get todayReopenWarningBody =>
      'This day was closed earlier. Reopening within 48 hours lets you edit tasks and immediately recalculates daily stats.';

  @override
  String get todayReopenSuccess => 'Day reopened and stats recalculated';

  @override
  String get todayFrozenErrorSnackbar =>
      'Day is frozen — use Carry Over to Today to finish overdue tasks';

  @override
  String get todayEditTaskTitle => 'Edit Task';

  @override
  String get todayEstimatedMinutesLabel => 'Est. (min)';

  @override
  String get todayCustomPomodoroLabel => 'Pomodoro (min)';

  @override
  String get todayPriorityLabel => 'Priority (visual ordering only)';

  @override
  String get todayPriorityNone => 'None';

  @override
  String get todayPriorityLow => 'Low';

  @override
  String get todayPriorityMedium => 'Medium';

  @override
  String get todayPriorityHigh => 'High';

  @override
  String get todayTaskNoteHint => 'Task note (up to 2000 chars)...';

  @override
  String get todayProjectLabel => 'Project / Subject';

  @override
  String get todayNoProject => 'No project';

  @override
  String get todayCarrySingleToToday => 'Carry to Today';

  @override
  String get hubTitle => 'Tasks Hub';

  @override
  String get hubSmartListsTitle => 'Smart Lists';

  @override
  String get hubSmartToday => 'Today';

  @override
  String get hubSmartUpcoming => 'Upcoming';

  @override
  String get hubSmartInbox => 'Inbox';

  @override
  String get hubSmartCompleted => 'Completed';

  @override
  String get hubRecurringTitle => 'Recurring Tasks';

  @override
  String get hubProjectsTitle => 'Projects & Study Subjects';

  @override
  String get hubAddProjectButton => 'New Project';

  @override
  String get hubShowArchivedProjects => 'Show Archived';

  @override
  String get hubProjectsEmpty =>
      'No projects yet — add study subjects to track focus time.';

  @override
  String get hubProjectArchiveAction => 'Archive';

  @override
  String get hubProjectUnarchiveAction => 'Unarchive';

  @override
  String get hubProjectArchivedBadge => 'Archived';

  @override
  String hubProjectStats(int incomplete, int estMin, int focusMin) {
    return '$incomplete left · ${estMin}m est · ${focusMin}m focus';
  }

  @override
  String get hubProjectNameHint =>
      'Project or subject name (e.g. Pharmacology)';

  @override
  String get hubProjectColorLabel => 'Color';

  @override
  String get hubProjectIconLabel => 'Icon';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get inboxAddHint => '+ Add an undated task or idea...';

  @override
  String get inboxEmptyTitle => 'Inbox is empty';

  @override
  String get inboxEmptySubtitle =>
      'Capture undated tasks here and schedule them to a day when ready.';

  @override
  String get inboxScheduleToDayAction => 'Schedule to Day';

  @override
  String get inboxScheduleTodayAction => 'Schedule Today';

  @override
  String inboxScheduledSnackbar(String date) {
    return 'Scheduled to $date and archived from Inbox';
  }

  @override
  String get upcomingEmpty => 'No upcoming scheduled tasks.';

  @override
  String get completedEmpty => 'No completed tasks yet.';

  @override
  String get timerScreenTitle => 'Focus Timer';

  @override
  String get timerSelectTaskPrompt => 'Select a task...';

  @override
  String get timerStartFocus => 'Start Focus';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerFinishSave => 'Finish & Save';

  @override
  String get timerDiscard => 'Discard';

  @override
  String get timerModeLabel => 'Mode';

  @override
  String get timerModeCountdown => 'Countdown';

  @override
  String get timerModeStopwatch => 'Stopwatch';

  @override
  String get timerPresetsLabel => 'Presets';

  @override
  String timerCustomDurationLabel(int minutes) {
    return 'Custom duration ($minutes min)';
  }

  @override
  String get timerManualSessionButton => 'Add Manual Session';

  @override
  String get timerManualSessionTitle => 'Log Manual Focus Session';

  @override
  String get timerManualDurationMinutes => 'Duration (minutes)';

  @override
  String get timerManualDateLabel => 'Date';

  @override
  String timerManualSaved(int minutes) {
    return 'Manual session logged ($minutes min)';
  }

  @override
  String get timerSwitchTaskTitle => 'Select / Switch Task';

  @override
  String get timerSwitchTaskNotice =>
      'Switching task mid-session saves elapsed time and starts a consecutive session on the new task.';

  @override
  String get timerFinishedTitle => 'Great focus! Session completed';

  @override
  String get timerStartAnother => 'Start Another';

  @override
  String get timerCloseButton => 'Close';

  @override
  String get timerMinimizeTooltip => 'Minimize timer';

  @override
  String get timerPartialSaveTitle => 'Save Partial Session';

  @override
  String timerPartialSaveBody(int minutes) {
    return '$minutes focus min will be logged (not counted as a completed Pomodoro). Was this an interruption?';
  }

  @override
  String get timerInterruptionReasonLabel =>
      'Interruption reason (optional — logs to Time Waste)';

  @override
  String get timerInterruptionSkip => 'Save Focus Only';

  @override
  String get timerInterruptionSaveWithWaste => 'Save + Log Waste';

  @override
  String timerRecoveryBanner(int minutes) {
    return 'Unfinished session ($minutes min) — save or discard?';
  }

  @override
  String timerRecoverySave(int minutes) {
    return 'Save ${minutes}m';
  }

  @override
  String get timerRecoveryDiscard => 'Discard';

  @override
  String get analyticsFocusSummaryTitle => 'Focus & Projects Summary';

  @override
  String get analyticsTotalFocusHours => 'Total Focus';

  @override
  String analyticsCompletedPomodoros(int count) {
    return '$count completed pomodoros';
  }

  @override
  String get analyticsNetFocusRatio => 'Net Focus';

  @override
  String get analyticsProjectDonutTitle => 'Project Time Distribution';

  @override
  String get analyticsNoFocusData =>
      'No focus sessions recorded in this period.';

  @override
  String get analyticsUnassignedProject => 'General / Unassigned';

  @override
  String analyticsMinutesUnit(int minutes) {
    return '${minutes}m';
  }

  @override
  String get syncSchemaOutdatedError =>
      'Please update the app — server schema version is newer than this client.';

  @override
  String get settingsBackupSectionTitle => 'Backup & Diagnostics';

  @override
  String get settingsCreateBackupButton => 'Local Backup (JSON + SQLite)';

  @override
  String settingsBackupCreated(String path) {
    return 'Backup saved to: $path';
  }

  @override
  String get settingsDiagnosticsTitle => 'Sync & DB Diagnostics';

  @override
  String settingsDiagnosticsDbSize(String size) {
    return 'Drift DB size: $size';
  }

  @override
  String get settingsDiagnosticsStaleWarning =>
      'Warning: 5+ days since last sync!';

  @override
  String get searchTitle => 'Search Tasks & Notes';

  @override
  String get searchHint => 'Search titles, notes, or #tags...';

  @override
  String get searchEmptyPrompt =>
      'Type to search across tasks, notes, and inbox.';

  @override
  String get searchNoResults => 'No matching results found.';

  @override
  String get compactModeTimerTab => 'Timer';

  @override
  String get compactModeTasksTab => 'Tasks';

  @override
  String get timerSessionSavedSnackbar => 'Focus session saved';

  @override
  String get timerDiscardConfirmTitle => 'Discard focus session?';

  @override
  String get timerDiscardConfirmBody =>
      'Elapsed time for this session will be discarded without saving.';

  @override
  String get timerManualPickTimeButton => 'Change start time';

  @override
  String get timerMinutesInputLabel => 'Minutes';

  @override
  String get todayRescheduleLabel => 'Reschedule';

  @override
  String get todayRescheduleToday => 'Today';

  @override
  String get todayRescheduleTomorrow => 'Tomorrow';

  @override
  String get todayRescheduleNextWeek => 'In 7 days';

  @override
  String get todayReschedulePickDate => 'Pick date';

  @override
  String analyticsPeriodWasteSummary(int minutes) {
    return 'Time lost in period: $minutes min';
  }

  @override
  String analyticsHoursMinutesUnit(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get analyticsLegendCompleted => 'Completion';

  @override
  String get analyticsLegendOffDay => 'Off Day';

  @override
  String get analyticsHeatmapLegendLow => 'Less';

  @override
  String get analyticsHeatmapLegendHigh => 'More';

  @override
  String get settingsPomodoroSectionTitle => 'Pomodoro Timer Defaults';

  @override
  String get settingsPomodoroFocusMin => 'Default focus duration (min)';

  @override
  String get settingsShortBreakMin => 'Short break (min)';

  @override
  String get settingsLongBreakMin => 'Long break (min)';

  @override
  String get settingsAutoStartBreak => 'Auto-start break';

  @override
  String get settingsAutoStartPomodoro => 'Auto-start focus';

  @override
  String get settingsDisableBreaks => 'Disable breaks';

  @override
  String get todayMoveOldOverdueButton => 'Move >7d to Inbox';

  @override
  String todayMoveOldOverdueDone(int count) {
    return 'Moved $count old overdue tasks to Inbox';
  }

  @override
  String get syncBannerSyncNow => 'Sync now';

  @override
  String get syncTooltipSynced => 'Cloud synced';

  @override
  String syncTooltipPending(int count) {
    return '$count changes waiting to sync';
  }

  @override
  String get syncTooltipSyncing => 'Syncing...';

  @override
  String get syncTooltipError => 'Sync error — tap to retry';

  @override
  String get hubEventsTitle => 'Events & Schedule';

  @override
  String get hubEventsSubtitle =>
      'Lectures, exams & fixed times (excluded from task stats)';

  @override
  String get eventsScreenTitle => 'Events & Schedule';

  @override
  String get eventsAddButton => 'New Event';

  @override
  String get eventsEditTitle => 'Edit Event';

  @override
  String get eventsTitleHint => 'Title (e.g., Anatomy Lecture)';

  @override
  String get eventsStartDateLabel => 'Start date';

  @override
  String get eventsEndDateLabel => 'End date (optional)';

  @override
  String get eventsNoEndDate => 'Single day / Open';

  @override
  String get eventsStartTimeLabel => 'Start';

  @override
  String get eventsEndTimeLabel => 'End';

  @override
  String get eventsRepeatDaysLabel => 'Repeat weekly on (optional)';

  @override
  String get eventsNoteHint => 'Location or notes (optional)';

  @override
  String get eventsEmptyTitle => 'No scheduled events yet';

  @override
  String get eventsEmptySubtitle =>
      'Fixed appointments appear on your Today bar without lowering task percentages.';

  @override
  String get eventsDeleteConfirm => 'Delete this event?';

  @override
  String todayEventsBarTitle(int count) {
    return 'Today\'s Schedule ($count)';
  }

  @override
  String get settingsLongBreakInterval => 'Sessions before long break';

  @override
  String get settingsEndingSoonAlert => 'Ending-soon alert (min before end)';

  @override
  String get timerPhaseShortBreak => 'Short Break';

  @override
  String get timerPhaseLongBreak => 'Long Break';

  @override
  String timerStartBreakButton(int minutes) {
    return 'Start Break (${minutes}m)';
  }

  @override
  String get timerSkipBreakButton => 'Skip Break';

  @override
  String get timerExtendFiveMinButton => '+5 min';

  @override
  String get timerEndingSoonSnackbar => 'Session ending soon';

  @override
  String get timerBackgroundTitle => 'Timer Background';

  @override
  String get timerBgNone => 'Theme Default';

  @override
  String get timerBgSereneDawn => 'Dawn Horizon';

  @override
  String get timerBgEmeraldMist => 'Emerald Forest';

  @override
  String get timerBgNightSky => 'Starry Night';

  @override
  String get timerBgWarmSand => 'Calm Sand';

  @override
  String get timerBgInkMinimal => 'Minimal Ink';

  @override
  String get timerBgPickPhoto => 'Choose from device';

  @override
  String get timerBgLocalOnlyHint => 'Stored locally on this device only';

  @override
  String get timerWhiteNoiseTitle => 'Ambient Sound';

  @override
  String get timerNoiseOff => 'Off';

  @override
  String get timerNoiseRain => 'Gentle Rain';

  @override
  String get timerNoiseWind => 'Forest Wind';

  @override
  String get timerNoiseBrown => 'Deep Focus Hum';

  @override
  String get timerNoiseCafe => 'Warm Ambience';

  @override
  String get timerNoiseVolumeLabel => 'Volume';

  @override
  String get analyticsGanttTitle => 'Daily Focus & Waste Timeline';

  @override
  String get analyticsGanttEmpty =>
      'Log focus or waste sessions in this period to view timeline.';

  @override
  String get analyticsGanttFocusLegend => 'Focus (merged)';

  @override
  String get analyticsGanttWasteLegend => 'Time lost';

  @override
  String get analyticsEstimationTitle => 'Estimation Accuracy by Project';

  @override
  String get analyticsEstimationEmpty =>
      'Add estimated minutes to project tasks and focus to measure accuracy.';

  @override
  String analyticsEstimationDetail(int est, int actual) {
    return 'Est ${est}m · Actual ${actual}m';
  }

  @override
  String challengesSuggestedScoreLabel(int score) {
    return 'Suggested from today\'s discipline: $score/10';
  }

  @override
  String get challengesApplySuggestion => 'Apply';

  @override
  String get settingsExportCsvButton => 'Export Weekly CSV Backup';

  @override
  String settingsCsvExported(String path) {
    return 'CSV & backup saved to: $path';
  }

  @override
  String get settingsAutoWeeklyBackupNote =>
      'Automatic weekly local backup active (JSON + CSV, keeps latest 5)';

  @override
  String get migrationBackupFailedTitle => 'Backup Required Before Upgrade';

  @override
  String migrationBackupFailedBody(String error) {
    return 'Could not create a safety backup before upgrading your local database. Opening has been paused to protect your data.\n\nDetails: $error';
  }

  @override
  String get retryAction => 'Retry';

  @override
  String get navPlanning => 'Planning';

  @override
  String get navFocus => 'Focus';

  @override
  String get navGoals => 'Goals';

  @override
  String get todayTopPrioritiesTitle => 'Top 1–3 Priorities';

  @override
  String get todayTopPriorityPinTooltip => 'Pin to Top Priorities';

  @override
  String get todayTopPriorityUnpinTooltip => 'Remove from Top Priorities';

  @override
  String get todayTopPriorityMaxSnackbar =>
      'You can pin at most 3 top priorities per day';

  @override
  String get planningScheduleTab => 'Week & Unplanned';

  @override
  String get planningSomedayTab => 'Someday';

  @override
  String get planningRoutinesTab => 'Routines & Events';

  @override
  String get planningUnplannedSection => 'Unplanned';

  @override
  String get planningThisWeekHeader => 'This Week';

  @override
  String get planningThisWeekEmptyCompact =>
      'No tasks planned for this week yet';

  @override
  String get planningInboxEmptyCompact => 'Inbox is clear';

  @override
  String get planningSomedayEmpty =>
      'Someday list is empty — add future ideas via Quick-Add';

  @override
  String get goalsProjectsTab => 'Projects';

  @override
  String get goalsChallengesTab => 'Challenges';

  @override
  String get quickAddTypeTask => 'Task';

  @override
  String get quickAddTypeEvent => 'Event';

  @override
  String get quickAddTitleHint => 'What needs to be done?';

  @override
  String get quickAddDestToday => 'Today';

  @override
  String get quickAddDestTomorrow => 'Tomorrow';

  @override
  String get quickAddDestThisWeek => 'This Week';

  @override
  String get quickAddDestInbox => 'Inbox';

  @override
  String get quickAddDestSomeday => 'Someday';

  @override
  String get quickAddDestPickDate => 'Pick Date';

  @override
  String get quickAddSavedSnackbar => 'Saved cleanly';

  @override
  String get quickMoveTooltip => 'Quick Move';

  @override
  String quickMovedSnackbar(String dest) {
    return 'Moved to $dest';
  }

  @override
  String get analyticsFocusSummaryGroup => 'Focus & Performance Summary';

  @override
  String get analyticsEmptyOverview =>
      'Complete a focus session or close your day to see period insights';

  @override
  String get bucketThisWeekLabel => 'This Week';

  @override
  String get bucketSomedayLabel => 'Someday';

  @override
  String get bucketInboxLabel => 'Inbox';

  @override
  String get projectAddSubtaskHint => 'Add subtask';

  @override
  String closureStepLabel(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get closureStep1Title => 'Review Remaining';

  @override
  String get closureStep2Title => 'Scores & Challenges';

  @override
  String get closureStep3Title => 'Prepare Tomorrow';

  @override
  String get closureStep4Title => 'Close & Freeze Day';

  @override
  String closureProcrastinationBadge(int count) {
    return 'Deferred ${count}x';
  }

  @override
  String get closureActionSplit => 'Split';

  @override
  String get closureActionSomeday => 'Someday';

  @override
  String get closureActionDelete => 'Delete';

  @override
  String get closureSplitTitle => 'Break into smaller subtasks';

  @override
  String get closureSplitHint => 'One subtask per line...';

  @override
  String get closurePrepareTomorrowEmpty =>
      'No tasks scheduled for tomorrow yet — add one cleanly.';

  @override
  String get closureChallengesEmpty => 'No active challenges to rate today.';

  @override
  String closureFreezeSummary(int done, int total) {
    return 'Today\'s record: $done/$total completed. Freezing locks historical stats.';
  }

  @override
  String get closureBackButton => 'Back';

  @override
  String get closureNextButton => 'Next';

  @override
  String get weeklyReviewBannerTitle => 'Weekly Review';

  @override
  String get weeklyReviewBannerSubtitle =>
      'Reflect on your week & clear previous leftovers';

  @override
  String get weeklyReviewAdjustmentLabel => 'What will you adjust next week?';

  @override
  String weeklyReviewLeftoversTitle(int count) {
    return 'Left over from last week ($count)';
  }

  @override
  String get weeklyReviewSavedSnackbar => 'Weekly review saved';

  @override
  String capacityBarLabel(int scheduledMin, int availableMin) {
    return '${scheduledMin}m scheduled / ${availableMin}m available';
  }

  @override
  String get capacityOverbookedBadge => 'Overbooked';

  @override
  String get capacityOffDayLabel => 'Off day — capacity paused';

  @override
  String capacityUnestimatedBadge(int count) {
    return '(+$count without estimate)';
  }

  @override
  String get settingsCapacitySectionTitle => 'Daily Focus Capacity';

  @override
  String get settingsDailyFocusBudgetLabel => 'Daily focus budget (min)';

  @override
  String get settingsEffectiveHoursLabel => 'Effective available hours/day';

  @override
  String get settingsDefaultTaskEstimateLabel => 'Default task estimate (min)';

  @override
  String get planningViewLists => 'Lists';

  @override
  String get planningViewGrid => 'Grid';

  @override
  String planningDayTasksHeader(int count) {
    return 'Tasks ($count)';
  }

  @override
  String get planningGridTapHint => 'Tap any hour slot to add an event';

  @override
  String get timerStopFirstToSwitchTask =>
      'Stop the current timer first to switch tasks';

  @override
  String get settingsClearLocalDataButton => 'Clear Local Data (Reset)';

  @override
  String get settingsClearLocalDataTitle => 'Clear all local data?';

  @override
  String get settingsClearLocalDataBody =>
      'All locally stored tasks, sessions, and notes on this device will be wiped and sync cursors reset. Cloud data in your account will not be deleted.';

  @override
  String get settingsClearLocalDataDone => 'Local data cleared and reset';
}
