// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartDayMeta = const VerificationMeta(
    'weekStartDay',
  );
  @override
  late final GeneratedColumn<int> weekStartDay = GeneratedColumn<int>(
    'week_start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6),
  );
  static const VerificationMeta _dayCutoffHourMeta = const VerificationMeta(
    'dayCutoffHour',
  );
  @override
  late final GeneratedColumn<int> dayCutoffHour = GeneratedColumn<int>(
    'day_cutoff_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
    'reminder_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('21:30'),
  );
  static const VerificationMeta _morningReminderTimeMeta =
      const VerificationMeta('morningReminderTime');
  @override
  late final GeneratedColumn<String> morningReminderTime =
      GeneratedColumn<String>(
        'morning_reminder_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _streakThresholdDefaultMeta =
      const VerificationMeta('streakThresholdDefault');
  @override
  late final GeneratedColumn<int> streakThresholdDefault = GeneratedColumn<int>(
    'streak_threshold_default',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _pomodoroFocusMinMeta = const VerificationMeta(
    'pomodoroFocusMin',
  );
  @override
  late final GeneratedColumn<int> pomodoroFocusMin = GeneratedColumn<int>(
    'pomodoro_focus_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(25),
  );
  static const VerificationMeta _pomodoroBreakMinMeta = const VerificationMeta(
    'pomodoroBreakMin',
  );
  @override
  late final GeneratedColumn<int> pomodoroBreakMin = GeneratedColumn<int>(
    'pomodoro_break_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _monthlyTargetPercentMeta =
      const VerificationMeta('monthlyTargetPercent');
  @override
  late final GeneratedColumn<int> monthlyTargetPercent = GeneratedColumn<int>(
    'monthly_target_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(80),
  );
  static const VerificationMeta _shortBreakMinMeta = const VerificationMeta(
    'shortBreakMin',
  );
  @override
  late final GeneratedColumn<int> shortBreakMin = GeneratedColumn<int>(
    'short_break_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _longBreakMinMeta = const VerificationMeta(
    'longBreakMin',
  );
  @override
  late final GeneratedColumn<int> longBreakMin = GeneratedColumn<int>(
    'long_break_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(15),
  );
  static const VerificationMeta _longBreakIntervalMeta = const VerificationMeta(
    'longBreakInterval',
  );
  @override
  late final GeneratedColumn<int> longBreakInterval = GeneratedColumn<int>(
    'long_break_interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _autoStartPomodoroMeta = const VerificationMeta(
    'autoStartPomodoro',
  );
  @override
  late final GeneratedColumn<bool> autoStartPomodoro = GeneratedColumn<bool>(
    'auto_start_pomodoro',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_start_pomodoro" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoStartBreakMeta = const VerificationMeta(
    'autoStartBreak',
  );
  @override
  late final GeneratedColumn<bool> autoStartBreak = GeneratedColumn<bool>(
    'auto_start_break',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_start_break" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _disableBreaksMeta = const VerificationMeta(
    'disableBreaks',
  );
  @override
  late final GeneratedColumn<bool> disableBreaks = GeneratedColumn<bool>(
    'disable_breaks',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("disable_breaks" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _endingSoonAlertMinMeta =
      const VerificationMeta('endingSoonAlertMin');
  @override
  late final GeneratedColumn<int> endingSoonAlertMin = GeneratedColumn<int>(
    'ending_soon_alert_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dailyFocusBudgetMinMeta =
      const VerificationMeta('dailyFocusBudgetMin');
  @override
  late final GeneratedColumn<int> dailyFocusBudgetMin = GeneratedColumn<int>(
    'daily_focus_budget_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  static const VerificationMeta _effectiveDayHoursMeta = const VerificationMeta(
    'effectiveDayHours',
  );
  @override
  late final GeneratedColumn<int> effectiveDayHours = GeneratedColumn<int>(
    'effective_day_hours',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _defaultTaskEstimateMinMeta =
      const VerificationMeta('defaultTaskEstimateMin');
  @override
  late final GeneratedColumn<int> defaultTaskEstimateMin = GeneratedColumn<int>(
    'default_task_estimate_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weeklyReviewDayMeta = const VerificationMeta(
    'weeklyReviewDay',
  );
  @override
  late final GeneratedColumn<int> weeklyReviewDay = GeneratedColumn<int>(
    'weekly_review_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SettingsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SettingsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($SettingsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SettingsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    weekStartDay,
    dayCutoffHour,
    reminderTime,
    morningReminderTime,
    streakThresholdDefault,
    pomodoroFocusMin,
    pomodoroBreakMin,
    monthlyTargetPercent,
    shortBreakMin,
    longBreakMin,
    longBreakInterval,
    autoStartPomodoro,
    autoStartBreak,
    disableBreaks,
    endingSoonAlertMin,
    dailyFocusBudgetMin,
    effectiveDayHours,
    defaultTaskEstimateMin,
    weeklyReviewDay,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('week_start_day')) {
      context.handle(
        _weekStartDayMeta,
        weekStartDay.isAcceptableOrUnknown(
          data['week_start_day']!,
          _weekStartDayMeta,
        ),
      );
    }
    if (data.containsKey('day_cutoff_hour')) {
      context.handle(
        _dayCutoffHourMeta,
        dayCutoffHour.isAcceptableOrUnknown(
          data['day_cutoff_hour']!,
          _dayCutoffHourMeta,
        ),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('morning_reminder_time')) {
      context.handle(
        _morningReminderTimeMeta,
        morningReminderTime.isAcceptableOrUnknown(
          data['morning_reminder_time']!,
          _morningReminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('streak_threshold_default')) {
      context.handle(
        _streakThresholdDefaultMeta,
        streakThresholdDefault.isAcceptableOrUnknown(
          data['streak_threshold_default']!,
          _streakThresholdDefaultMeta,
        ),
      );
    }
    if (data.containsKey('pomodoro_focus_min')) {
      context.handle(
        _pomodoroFocusMinMeta,
        pomodoroFocusMin.isAcceptableOrUnknown(
          data['pomodoro_focus_min']!,
          _pomodoroFocusMinMeta,
        ),
      );
    }
    if (data.containsKey('pomodoro_break_min')) {
      context.handle(
        _pomodoroBreakMinMeta,
        pomodoroBreakMin.isAcceptableOrUnknown(
          data['pomodoro_break_min']!,
          _pomodoroBreakMinMeta,
        ),
      );
    }
    if (data.containsKey('monthly_target_percent')) {
      context.handle(
        _monthlyTargetPercentMeta,
        monthlyTargetPercent.isAcceptableOrUnknown(
          data['monthly_target_percent']!,
          _monthlyTargetPercentMeta,
        ),
      );
    }
    if (data.containsKey('short_break_min')) {
      context.handle(
        _shortBreakMinMeta,
        shortBreakMin.isAcceptableOrUnknown(
          data['short_break_min']!,
          _shortBreakMinMeta,
        ),
      );
    }
    if (data.containsKey('long_break_min')) {
      context.handle(
        _longBreakMinMeta,
        longBreakMin.isAcceptableOrUnknown(
          data['long_break_min']!,
          _longBreakMinMeta,
        ),
      );
    }
    if (data.containsKey('long_break_interval')) {
      context.handle(
        _longBreakIntervalMeta,
        longBreakInterval.isAcceptableOrUnknown(
          data['long_break_interval']!,
          _longBreakIntervalMeta,
        ),
      );
    }
    if (data.containsKey('auto_start_pomodoro')) {
      context.handle(
        _autoStartPomodoroMeta,
        autoStartPomodoro.isAcceptableOrUnknown(
          data['auto_start_pomodoro']!,
          _autoStartPomodoroMeta,
        ),
      );
    }
    if (data.containsKey('auto_start_break')) {
      context.handle(
        _autoStartBreakMeta,
        autoStartBreak.isAcceptableOrUnknown(
          data['auto_start_break']!,
          _autoStartBreakMeta,
        ),
      );
    }
    if (data.containsKey('disable_breaks')) {
      context.handle(
        _disableBreaksMeta,
        disableBreaks.isAcceptableOrUnknown(
          data['disable_breaks']!,
          _disableBreaksMeta,
        ),
      );
    }
    if (data.containsKey('ending_soon_alert_min')) {
      context.handle(
        _endingSoonAlertMinMeta,
        endingSoonAlertMin.isAcceptableOrUnknown(
          data['ending_soon_alert_min']!,
          _endingSoonAlertMinMeta,
        ),
      );
    }
    if (data.containsKey('daily_focus_budget_min')) {
      context.handle(
        _dailyFocusBudgetMinMeta,
        dailyFocusBudgetMin.isAcceptableOrUnknown(
          data['daily_focus_budget_min']!,
          _dailyFocusBudgetMinMeta,
        ),
      );
    }
    if (data.containsKey('effective_day_hours')) {
      context.handle(
        _effectiveDayHoursMeta,
        effectiveDayHours.isAcceptableOrUnknown(
          data['effective_day_hours']!,
          _effectiveDayHoursMeta,
        ),
      );
    }
    if (data.containsKey('default_task_estimate_min')) {
      context.handle(
        _defaultTaskEstimateMinMeta,
        defaultTaskEstimateMin.isAcceptableOrUnknown(
          data['default_task_estimate_min']!,
          _defaultTaskEstimateMinMeta,
        ),
      );
    }
    if (data.containsKey('weekly_review_day')) {
      context.handle(
        _weeklyReviewDayMeta,
        weeklyReviewDay.isAcceptableOrUnknown(
          data['weekly_review_day']!,
          _weeklyReviewDayMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      weekStartDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_start_day'],
      )!,
      dayCutoffHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_cutoff_hour'],
      )!,
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_time'],
      )!,
      morningReminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}morning_reminder_time'],
      ),
      streakThresholdDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_threshold_default'],
      )!,
      pomodoroFocusMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pomodoro_focus_min'],
      )!,
      pomodoroBreakMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pomodoro_break_min'],
      )!,
      monthlyTargetPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_target_percent'],
      )!,
      shortBreakMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}short_break_min'],
      )!,
      longBreakMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}long_break_min'],
      )!,
      longBreakInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}long_break_interval'],
      )!,
      autoStartPomodoro: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_start_pomodoro'],
      )!,
      autoStartBreak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_start_break'],
      )!,
      disableBreaks: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}disable_breaks'],
      )!,
      endingSoonAlertMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ending_soon_alert_min'],
      )!,
      dailyFocusBudgetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_focus_budget_min'],
      )!,
      effectiveDayHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effective_day_hours'],
      )!,
      defaultTaskEstimateMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_task_estimate_min'],
      )!,
      weeklyReviewDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_review_day'],
      )!,
      createdAt: $SettingsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $SettingsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $SettingsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $SettingsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final String id;
  final String userId;
  final int weekStartDay;
  final int dayCutoffHour;
  final String reminderTime;
  final String? morningReminderTime;
  final int streakThresholdDefault;
  final int pomodoroFocusMin;
  final int pomodoroBreakMin;
  final int monthlyTargetPercent;
  final int shortBreakMin;
  final int longBreakMin;
  final int longBreakInterval;
  final bool autoStartPomodoro;
  final bool autoStartBreak;
  final bool disableBreaks;
  final int endingSoonAlertMin;
  final int dailyFocusBudgetMin;
  final int effectiveDayHours;
  final int defaultTaskEstimateMin;
  final int weeklyReviewDay;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const UserSetting({
    required this.id,
    required this.userId,
    required this.weekStartDay,
    required this.dayCutoffHour,
    required this.reminderTime,
    this.morningReminderTime,
    required this.streakThresholdDefault,
    required this.pomodoroFocusMin,
    required this.pomodoroBreakMin,
    required this.monthlyTargetPercent,
    required this.shortBreakMin,
    required this.longBreakMin,
    required this.longBreakInterval,
    required this.autoStartPomodoro,
    required this.autoStartBreak,
    required this.disableBreaks,
    required this.endingSoonAlertMin,
    required this.dailyFocusBudgetMin,
    required this.effectiveDayHours,
    required this.defaultTaskEstimateMin,
    required this.weeklyReviewDay,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['week_start_day'] = Variable<int>(weekStartDay);
    map['day_cutoff_hour'] = Variable<int>(dayCutoffHour);
    map['reminder_time'] = Variable<String>(reminderTime);
    if (!nullToAbsent || morningReminderTime != null) {
      map['morning_reminder_time'] = Variable<String>(morningReminderTime);
    }
    map['streak_threshold_default'] = Variable<int>(streakThresholdDefault);
    map['pomodoro_focus_min'] = Variable<int>(pomodoroFocusMin);
    map['pomodoro_break_min'] = Variable<int>(pomodoroBreakMin);
    map['monthly_target_percent'] = Variable<int>(monthlyTargetPercent);
    map['short_break_min'] = Variable<int>(shortBreakMin);
    map['long_break_min'] = Variable<int>(longBreakMin);
    map['long_break_interval'] = Variable<int>(longBreakInterval);
    map['auto_start_pomodoro'] = Variable<bool>(autoStartPomodoro);
    map['auto_start_break'] = Variable<bool>(autoStartBreak);
    map['disable_breaks'] = Variable<bool>(disableBreaks);
    map['ending_soon_alert_min'] = Variable<int>(endingSoonAlertMin);
    map['daily_focus_budget_min'] = Variable<int>(dailyFocusBudgetMin);
    map['effective_day_hours'] = Variable<int>(effectiveDayHours);
    map['default_task_estimate_min'] = Variable<int>(defaultTaskEstimateMin);
    map['weekly_review_day'] = Variable<int>(weeklyReviewDay);
    {
      map['created_at'] = Variable<String>(
        $SettingsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $SettingsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $SettingsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $SettingsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      userId: Value(userId),
      weekStartDay: Value(weekStartDay),
      dayCutoffHour: Value(dayCutoffHour),
      reminderTime: Value(reminderTime),
      morningReminderTime: morningReminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(morningReminderTime),
      streakThresholdDefault: Value(streakThresholdDefault),
      pomodoroFocusMin: Value(pomodoroFocusMin),
      pomodoroBreakMin: Value(pomodoroBreakMin),
      monthlyTargetPercent: Value(monthlyTargetPercent),
      shortBreakMin: Value(shortBreakMin),
      longBreakMin: Value(longBreakMin),
      longBreakInterval: Value(longBreakInterval),
      autoStartPomodoro: Value(autoStartPomodoro),
      autoStartBreak: Value(autoStartBreak),
      disableBreaks: Value(disableBreaks),
      endingSoonAlertMin: Value(endingSoonAlertMin),
      dailyFocusBudgetMin: Value(dailyFocusBudgetMin),
      effectiveDayHours: Value(effectiveDayHours),
      defaultTaskEstimateMin: Value(defaultTaskEstimateMin),
      weeklyReviewDay: Value(weeklyReviewDay),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory UserSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      weekStartDay: serializer.fromJson<int>(json['weekStartDay']),
      dayCutoffHour: serializer.fromJson<int>(json['dayCutoffHour']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      morningReminderTime: serializer.fromJson<String?>(
        json['morningReminderTime'],
      ),
      streakThresholdDefault: serializer.fromJson<int>(
        json['streakThresholdDefault'],
      ),
      pomodoroFocusMin: serializer.fromJson<int>(json['pomodoroFocusMin']),
      pomodoroBreakMin: serializer.fromJson<int>(json['pomodoroBreakMin']),
      monthlyTargetPercent: serializer.fromJson<int>(
        json['monthlyTargetPercent'],
      ),
      shortBreakMin: serializer.fromJson<int>(json['shortBreakMin']),
      longBreakMin: serializer.fromJson<int>(json['longBreakMin']),
      longBreakInterval: serializer.fromJson<int>(json['longBreakInterval']),
      autoStartPomodoro: serializer.fromJson<bool>(json['autoStartPomodoro']),
      autoStartBreak: serializer.fromJson<bool>(json['autoStartBreak']),
      disableBreaks: serializer.fromJson<bool>(json['disableBreaks']),
      endingSoonAlertMin: serializer.fromJson<int>(json['endingSoonAlertMin']),
      dailyFocusBudgetMin: serializer.fromJson<int>(
        json['dailyFocusBudgetMin'],
      ),
      effectiveDayHours: serializer.fromJson<int>(json['effectiveDayHours']),
      defaultTaskEstimateMin: serializer.fromJson<int>(
        json['defaultTaskEstimateMin'],
      ),
      weeklyReviewDay: serializer.fromJson<int>(json['weeklyReviewDay']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'weekStartDay': serializer.toJson<int>(weekStartDay),
      'dayCutoffHour': serializer.toJson<int>(dayCutoffHour),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'morningReminderTime': serializer.toJson<String?>(morningReminderTime),
      'streakThresholdDefault': serializer.toJson<int>(streakThresholdDefault),
      'pomodoroFocusMin': serializer.toJson<int>(pomodoroFocusMin),
      'pomodoroBreakMin': serializer.toJson<int>(pomodoroBreakMin),
      'monthlyTargetPercent': serializer.toJson<int>(monthlyTargetPercent),
      'shortBreakMin': serializer.toJson<int>(shortBreakMin),
      'longBreakMin': serializer.toJson<int>(longBreakMin),
      'longBreakInterval': serializer.toJson<int>(longBreakInterval),
      'autoStartPomodoro': serializer.toJson<bool>(autoStartPomodoro),
      'autoStartBreak': serializer.toJson<bool>(autoStartBreak),
      'disableBreaks': serializer.toJson<bool>(disableBreaks),
      'endingSoonAlertMin': serializer.toJson<int>(endingSoonAlertMin),
      'dailyFocusBudgetMin': serializer.toJson<int>(dailyFocusBudgetMin),
      'effectiveDayHours': serializer.toJson<int>(effectiveDayHours),
      'defaultTaskEstimateMin': serializer.toJson<int>(defaultTaskEstimateMin),
      'weeklyReviewDay': serializer.toJson<int>(weeklyReviewDay),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  UserSetting copyWith({
    String? id,
    String? userId,
    int? weekStartDay,
    int? dayCutoffHour,
    String? reminderTime,
    Value<String?> morningReminderTime = const Value.absent(),
    int? streakThresholdDefault,
    int? pomodoroFocusMin,
    int? pomodoroBreakMin,
    int? monthlyTargetPercent,
    int? shortBreakMin,
    int? longBreakMin,
    int? longBreakInterval,
    bool? autoStartPomodoro,
    bool? autoStartBreak,
    bool? disableBreaks,
    int? endingSoonAlertMin,
    int? dailyFocusBudgetMin,
    int? effectiveDayHours,
    int? defaultTaskEstimateMin,
    int? weeklyReviewDay,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => UserSetting(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    weekStartDay: weekStartDay ?? this.weekStartDay,
    dayCutoffHour: dayCutoffHour ?? this.dayCutoffHour,
    reminderTime: reminderTime ?? this.reminderTime,
    morningReminderTime: morningReminderTime.present
        ? morningReminderTime.value
        : this.morningReminderTime,
    streakThresholdDefault:
        streakThresholdDefault ?? this.streakThresholdDefault,
    pomodoroFocusMin: pomodoroFocusMin ?? this.pomodoroFocusMin,
    pomodoroBreakMin: pomodoroBreakMin ?? this.pomodoroBreakMin,
    monthlyTargetPercent: monthlyTargetPercent ?? this.monthlyTargetPercent,
    shortBreakMin: shortBreakMin ?? this.shortBreakMin,
    longBreakMin: longBreakMin ?? this.longBreakMin,
    longBreakInterval: longBreakInterval ?? this.longBreakInterval,
    autoStartPomodoro: autoStartPomodoro ?? this.autoStartPomodoro,
    autoStartBreak: autoStartBreak ?? this.autoStartBreak,
    disableBreaks: disableBreaks ?? this.disableBreaks,
    endingSoonAlertMin: endingSoonAlertMin ?? this.endingSoonAlertMin,
    dailyFocusBudgetMin: dailyFocusBudgetMin ?? this.dailyFocusBudgetMin,
    effectiveDayHours: effectiveDayHours ?? this.effectiveDayHours,
    defaultTaskEstimateMin:
        defaultTaskEstimateMin ?? this.defaultTaskEstimateMin,
    weeklyReviewDay: weeklyReviewDay ?? this.weeklyReviewDay,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  UserSetting copyWithCompanion(SettingsCompanion data) {
    return UserSetting(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      weekStartDay: data.weekStartDay.present
          ? data.weekStartDay.value
          : this.weekStartDay,
      dayCutoffHour: data.dayCutoffHour.present
          ? data.dayCutoffHour.value
          : this.dayCutoffHour,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      morningReminderTime: data.morningReminderTime.present
          ? data.morningReminderTime.value
          : this.morningReminderTime,
      streakThresholdDefault: data.streakThresholdDefault.present
          ? data.streakThresholdDefault.value
          : this.streakThresholdDefault,
      pomodoroFocusMin: data.pomodoroFocusMin.present
          ? data.pomodoroFocusMin.value
          : this.pomodoroFocusMin,
      pomodoroBreakMin: data.pomodoroBreakMin.present
          ? data.pomodoroBreakMin.value
          : this.pomodoroBreakMin,
      monthlyTargetPercent: data.monthlyTargetPercent.present
          ? data.monthlyTargetPercent.value
          : this.monthlyTargetPercent,
      shortBreakMin: data.shortBreakMin.present
          ? data.shortBreakMin.value
          : this.shortBreakMin,
      longBreakMin: data.longBreakMin.present
          ? data.longBreakMin.value
          : this.longBreakMin,
      longBreakInterval: data.longBreakInterval.present
          ? data.longBreakInterval.value
          : this.longBreakInterval,
      autoStartPomodoro: data.autoStartPomodoro.present
          ? data.autoStartPomodoro.value
          : this.autoStartPomodoro,
      autoStartBreak: data.autoStartBreak.present
          ? data.autoStartBreak.value
          : this.autoStartBreak,
      disableBreaks: data.disableBreaks.present
          ? data.disableBreaks.value
          : this.disableBreaks,
      endingSoonAlertMin: data.endingSoonAlertMin.present
          ? data.endingSoonAlertMin.value
          : this.endingSoonAlertMin,
      dailyFocusBudgetMin: data.dailyFocusBudgetMin.present
          ? data.dailyFocusBudgetMin.value
          : this.dailyFocusBudgetMin,
      effectiveDayHours: data.effectiveDayHours.present
          ? data.effectiveDayHours.value
          : this.effectiveDayHours,
      defaultTaskEstimateMin: data.defaultTaskEstimateMin.present
          ? data.defaultTaskEstimateMin.value
          : this.defaultTaskEstimateMin,
      weeklyReviewDay: data.weeklyReviewDay.present
          ? data.weeklyReviewDay.value
          : this.weeklyReviewDay,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('weekStartDay: $weekStartDay, ')
          ..write('dayCutoffHour: $dayCutoffHour, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('morningReminderTime: $morningReminderTime, ')
          ..write('streakThresholdDefault: $streakThresholdDefault, ')
          ..write('pomodoroFocusMin: $pomodoroFocusMin, ')
          ..write('pomodoroBreakMin: $pomodoroBreakMin, ')
          ..write('monthlyTargetPercent: $monthlyTargetPercent, ')
          ..write('shortBreakMin: $shortBreakMin, ')
          ..write('longBreakMin: $longBreakMin, ')
          ..write('longBreakInterval: $longBreakInterval, ')
          ..write('autoStartPomodoro: $autoStartPomodoro, ')
          ..write('autoStartBreak: $autoStartBreak, ')
          ..write('disableBreaks: $disableBreaks, ')
          ..write('endingSoonAlertMin: $endingSoonAlertMin, ')
          ..write('dailyFocusBudgetMin: $dailyFocusBudgetMin, ')
          ..write('effectiveDayHours: $effectiveDayHours, ')
          ..write('defaultTaskEstimateMin: $defaultTaskEstimateMin, ')
          ..write('weeklyReviewDay: $weeklyReviewDay, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    userId,
    weekStartDay,
    dayCutoffHour,
    reminderTime,
    morningReminderTime,
    streakThresholdDefault,
    pomodoroFocusMin,
    pomodoroBreakMin,
    monthlyTargetPercent,
    shortBreakMin,
    longBreakMin,
    longBreakInterval,
    autoStartPomodoro,
    autoStartBreak,
    disableBreaks,
    endingSoonAlertMin,
    dailyFocusBudgetMin,
    effectiveDayHours,
    defaultTaskEstimateMin,
    weeklyReviewDay,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.weekStartDay == this.weekStartDay &&
          other.dayCutoffHour == this.dayCutoffHour &&
          other.reminderTime == this.reminderTime &&
          other.morningReminderTime == this.morningReminderTime &&
          other.streakThresholdDefault == this.streakThresholdDefault &&
          other.pomodoroFocusMin == this.pomodoroFocusMin &&
          other.pomodoroBreakMin == this.pomodoroBreakMin &&
          other.monthlyTargetPercent == this.monthlyTargetPercent &&
          other.shortBreakMin == this.shortBreakMin &&
          other.longBreakMin == this.longBreakMin &&
          other.longBreakInterval == this.longBreakInterval &&
          other.autoStartPomodoro == this.autoStartPomodoro &&
          other.autoStartBreak == this.autoStartBreak &&
          other.disableBreaks == this.disableBreaks &&
          other.endingSoonAlertMin == this.endingSoonAlertMin &&
          other.dailyFocusBudgetMin == this.dailyFocusBudgetMin &&
          other.effectiveDayHours == this.effectiveDayHours &&
          other.defaultTaskEstimateMin == this.defaultTaskEstimateMin &&
          other.weeklyReviewDay == this.weeklyReviewDay &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class SettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<String> id;
  final Value<String> userId;
  final Value<int> weekStartDay;
  final Value<int> dayCutoffHour;
  final Value<String> reminderTime;
  final Value<String?> morningReminderTime;
  final Value<int> streakThresholdDefault;
  final Value<int> pomodoroFocusMin;
  final Value<int> pomodoroBreakMin;
  final Value<int> monthlyTargetPercent;
  final Value<int> shortBreakMin;
  final Value<int> longBreakMin;
  final Value<int> longBreakInterval;
  final Value<bool> autoStartPomodoro;
  final Value<bool> autoStartBreak;
  final Value<bool> disableBreaks;
  final Value<int> endingSoonAlertMin;
  final Value<int> dailyFocusBudgetMin;
  final Value<int> effectiveDayHours;
  final Value<int> defaultTaskEstimateMin;
  final Value<int> weeklyReviewDay;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.weekStartDay = const Value.absent(),
    this.dayCutoffHour = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.morningReminderTime = const Value.absent(),
    this.streakThresholdDefault = const Value.absent(),
    this.pomodoroFocusMin = const Value.absent(),
    this.pomodoroBreakMin = const Value.absent(),
    this.monthlyTargetPercent = const Value.absent(),
    this.shortBreakMin = const Value.absent(),
    this.longBreakMin = const Value.absent(),
    this.longBreakInterval = const Value.absent(),
    this.autoStartPomodoro = const Value.absent(),
    this.autoStartBreak = const Value.absent(),
    this.disableBreaks = const Value.absent(),
    this.endingSoonAlertMin = const Value.absent(),
    this.dailyFocusBudgetMin = const Value.absent(),
    this.effectiveDayHours = const Value.absent(),
    this.defaultTaskEstimateMin = const Value.absent(),
    this.weeklyReviewDay = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String id,
    required String userId,
    this.weekStartDay = const Value.absent(),
    this.dayCutoffHour = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.morningReminderTime = const Value.absent(),
    this.streakThresholdDefault = const Value.absent(),
    this.pomodoroFocusMin = const Value.absent(),
    this.pomodoroBreakMin = const Value.absent(),
    this.monthlyTargetPercent = const Value.absent(),
    this.shortBreakMin = const Value.absent(),
    this.longBreakMin = const Value.absent(),
    this.longBreakInterval = const Value.absent(),
    this.autoStartPomodoro = const Value.absent(),
    this.autoStartBreak = const Value.absent(),
    this.disableBreaks = const Value.absent(),
    this.endingSoonAlertMin = const Value.absent(),
    this.dailyFocusBudgetMin = const Value.absent(),
    this.effectiveDayHours = const Value.absent(),
    this.defaultTaskEstimateMin = const Value.absent(),
    this.weeklyReviewDay = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserSetting> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<int>? weekStartDay,
    Expression<int>? dayCutoffHour,
    Expression<String>? reminderTime,
    Expression<String>? morningReminderTime,
    Expression<int>? streakThresholdDefault,
    Expression<int>? pomodoroFocusMin,
    Expression<int>? pomodoroBreakMin,
    Expression<int>? monthlyTargetPercent,
    Expression<int>? shortBreakMin,
    Expression<int>? longBreakMin,
    Expression<int>? longBreakInterval,
    Expression<bool>? autoStartPomodoro,
    Expression<bool>? autoStartBreak,
    Expression<bool>? disableBreaks,
    Expression<int>? endingSoonAlertMin,
    Expression<int>? dailyFocusBudgetMin,
    Expression<int>? effectiveDayHours,
    Expression<int>? defaultTaskEstimateMin,
    Expression<int>? weeklyReviewDay,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (weekStartDay != null) 'week_start_day': weekStartDay,
      if (dayCutoffHour != null) 'day_cutoff_hour': dayCutoffHour,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (morningReminderTime != null)
        'morning_reminder_time': morningReminderTime,
      if (streakThresholdDefault != null)
        'streak_threshold_default': streakThresholdDefault,
      if (pomodoroFocusMin != null) 'pomodoro_focus_min': pomodoroFocusMin,
      if (pomodoroBreakMin != null) 'pomodoro_break_min': pomodoroBreakMin,
      if (monthlyTargetPercent != null)
        'monthly_target_percent': monthlyTargetPercent,
      if (shortBreakMin != null) 'short_break_min': shortBreakMin,
      if (longBreakMin != null) 'long_break_min': longBreakMin,
      if (longBreakInterval != null) 'long_break_interval': longBreakInterval,
      if (autoStartPomodoro != null) 'auto_start_pomodoro': autoStartPomodoro,
      if (autoStartBreak != null) 'auto_start_break': autoStartBreak,
      if (disableBreaks != null) 'disable_breaks': disableBreaks,
      if (endingSoonAlertMin != null)
        'ending_soon_alert_min': endingSoonAlertMin,
      if (dailyFocusBudgetMin != null)
        'daily_focus_budget_min': dailyFocusBudgetMin,
      if (effectiveDayHours != null) 'effective_day_hours': effectiveDayHours,
      if (defaultTaskEstimateMin != null)
        'default_task_estimate_min': defaultTaskEstimateMin,
      if (weeklyReviewDay != null) 'weekly_review_day': weeklyReviewDay,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<int>? weekStartDay,
    Value<int>? dayCutoffHour,
    Value<String>? reminderTime,
    Value<String?>? morningReminderTime,
    Value<int>? streakThresholdDefault,
    Value<int>? pomodoroFocusMin,
    Value<int>? pomodoroBreakMin,
    Value<int>? monthlyTargetPercent,
    Value<int>? shortBreakMin,
    Value<int>? longBreakMin,
    Value<int>? longBreakInterval,
    Value<bool>? autoStartPomodoro,
    Value<bool>? autoStartBreak,
    Value<bool>? disableBreaks,
    Value<int>? endingSoonAlertMin,
    Value<int>? dailyFocusBudgetMin,
    Value<int>? effectiveDayHours,
    Value<int>? defaultTaskEstimateMin,
    Value<int>? weeklyReviewDay,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      weekStartDay: weekStartDay ?? this.weekStartDay,
      dayCutoffHour: dayCutoffHour ?? this.dayCutoffHour,
      reminderTime: reminderTime ?? this.reminderTime,
      morningReminderTime: morningReminderTime ?? this.morningReminderTime,
      streakThresholdDefault:
          streakThresholdDefault ?? this.streakThresholdDefault,
      pomodoroFocusMin: pomodoroFocusMin ?? this.pomodoroFocusMin,
      pomodoroBreakMin: pomodoroBreakMin ?? this.pomodoroBreakMin,
      monthlyTargetPercent: monthlyTargetPercent ?? this.monthlyTargetPercent,
      shortBreakMin: shortBreakMin ?? this.shortBreakMin,
      longBreakMin: longBreakMin ?? this.longBreakMin,
      longBreakInterval: longBreakInterval ?? this.longBreakInterval,
      autoStartPomodoro: autoStartPomodoro ?? this.autoStartPomodoro,
      autoStartBreak: autoStartBreak ?? this.autoStartBreak,
      disableBreaks: disableBreaks ?? this.disableBreaks,
      endingSoonAlertMin: endingSoonAlertMin ?? this.endingSoonAlertMin,
      dailyFocusBudgetMin: dailyFocusBudgetMin ?? this.dailyFocusBudgetMin,
      effectiveDayHours: effectiveDayHours ?? this.effectiveDayHours,
      defaultTaskEstimateMin:
          defaultTaskEstimateMin ?? this.defaultTaskEstimateMin,
      weeklyReviewDay: weeklyReviewDay ?? this.weeklyReviewDay,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (weekStartDay.present) {
      map['week_start_day'] = Variable<int>(weekStartDay.value);
    }
    if (dayCutoffHour.present) {
      map['day_cutoff_hour'] = Variable<int>(dayCutoffHour.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (morningReminderTime.present) {
      map['morning_reminder_time'] = Variable<String>(
        morningReminderTime.value,
      );
    }
    if (streakThresholdDefault.present) {
      map['streak_threshold_default'] = Variable<int>(
        streakThresholdDefault.value,
      );
    }
    if (pomodoroFocusMin.present) {
      map['pomodoro_focus_min'] = Variable<int>(pomodoroFocusMin.value);
    }
    if (pomodoroBreakMin.present) {
      map['pomodoro_break_min'] = Variable<int>(pomodoroBreakMin.value);
    }
    if (monthlyTargetPercent.present) {
      map['monthly_target_percent'] = Variable<int>(monthlyTargetPercent.value);
    }
    if (shortBreakMin.present) {
      map['short_break_min'] = Variable<int>(shortBreakMin.value);
    }
    if (longBreakMin.present) {
      map['long_break_min'] = Variable<int>(longBreakMin.value);
    }
    if (longBreakInterval.present) {
      map['long_break_interval'] = Variable<int>(longBreakInterval.value);
    }
    if (autoStartPomodoro.present) {
      map['auto_start_pomodoro'] = Variable<bool>(autoStartPomodoro.value);
    }
    if (autoStartBreak.present) {
      map['auto_start_break'] = Variable<bool>(autoStartBreak.value);
    }
    if (disableBreaks.present) {
      map['disable_breaks'] = Variable<bool>(disableBreaks.value);
    }
    if (endingSoonAlertMin.present) {
      map['ending_soon_alert_min'] = Variable<int>(endingSoonAlertMin.value);
    }
    if (dailyFocusBudgetMin.present) {
      map['daily_focus_budget_min'] = Variable<int>(dailyFocusBudgetMin.value);
    }
    if (effectiveDayHours.present) {
      map['effective_day_hours'] = Variable<int>(effectiveDayHours.value);
    }
    if (defaultTaskEstimateMin.present) {
      map['default_task_estimate_min'] = Variable<int>(
        defaultTaskEstimateMin.value,
      );
    }
    if (weeklyReviewDay.present) {
      map['weekly_review_day'] = Variable<int>(weeklyReviewDay.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $SettingsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $SettingsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $SettingsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt.value),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $SettingsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('weekStartDay: $weekStartDay, ')
          ..write('dayCutoffHour: $dayCutoffHour, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('morningReminderTime: $morningReminderTime, ')
          ..write('streakThresholdDefault: $streakThresholdDefault, ')
          ..write('pomodoroFocusMin: $pomodoroFocusMin, ')
          ..write('pomodoroBreakMin: $pomodoroBreakMin, ')
          ..write('monthlyTargetPercent: $monthlyTargetPercent, ')
          ..write('shortBreakMin: $shortBreakMin, ')
          ..write('longBreakMin: $longBreakMin, ')
          ..write('longBreakInterval: $longBreakInterval, ')
          ..write('autoStartPomodoro: $autoStartPomodoro, ')
          ..write('autoStartBreak: $autoStartBreak, ')
          ..write('disableBreaks: $disableBreaks, ')
          ..write('endingSoonAlertMin: $endingSoonAlertMin, ')
          ..write('dailyFocusBudgetMin: $dailyFocusBudgetMin, ')
          ..write('effectiveDayHours: $effectiveDayHours, ')
          ..write('defaultTaskEstimateMin: $defaultTaskEstimateMin, ')
          ..write('weeklyReviewDay: $weeklyReviewDay, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#1F4E43'),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('folder'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ProjectsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ProjectsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($ProjectsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ProjectsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    colorHex,
    icon,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Project> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: $ProjectsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ProjectsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $ProjectsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $ProjectsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class Project extends DataClass implements Insertable<Project> {
  final String id;
  final String userId;
  final String name;
  final String colorHex;
  final String icon;
  final int sortOrder;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const Project({
    required this.id,
    required this.userId,
    required this.name,
    required this.colorHex,
    required this.icon,
    required this.sortOrder,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<String>(colorHex);
    map['icon'] = Variable<String>(icon);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<bool>(isArchived);
    {
      map['created_at'] = Variable<String>(
        $ProjectsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $ProjectsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $ProjectsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $ProjectsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      colorHex: Value(colorHex),
      icon: Value(icon),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      icon: serializer.fromJson<String>(json['icon']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<String>(colorHex),
      'icon': serializer.toJson<String>(icon),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  Project copyWith({
    String? id,
    String? userId,
    String? name,
    String? colorHex,
    String? icon,
    int? sortOrder,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => Project(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    icon: icon ?? this.icon,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      icon: data.icon.present ? data.icon.value : this.icon,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    colorHex,
    icon,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.icon == this.icon &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String> colorHex;
  final Value<String> icon;
  final Value<int> sortOrder;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.icon = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String id,
    required String userId,
    required String name,
    this.colorHex = const Value.absent(),
    this.icon = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Project> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? colorHex,
    Expression<String>? icon,
    Expression<int>? sortOrder,
    Expression<bool>? isArchived,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (icon != null) 'icon': icon,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? name,
    Value<String>? colorHex,
    Value<String>? icon,
    Value<int>? sortOrder,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $ProjectsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ProjectsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $ProjectsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt.value),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $ProjectsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InboxItemsTable extends InboxItems
    with TableInfo<$InboxItemsTable, InboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InboxItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedMinutesMeta = const VerificationMeta(
    'estimatedMinutes',
  );
  @override
  late final GeneratedColumn<int> estimatedMinutes = GeneratedColumn<int>(
    'estimated_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InboxItemsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InboxItemsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($InboxItemsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($InboxItemsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    title,
    projectId,
    estimatedMinutes,
    priority,
    note,
    isArchived,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<InboxItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('estimated_minutes')) {
      context.handle(
        _estimatedMinutesMeta,
        estimatedMinutes.isAcceptableOrUnknown(
          data['estimated_minutes']!,
          _estimatedMinutesMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      estimatedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_minutes'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: $InboxItemsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $InboxItemsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $InboxItemsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $InboxItemsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $InboxItemsTable createAlias(String alias) {
    return $InboxItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class InboxItem extends DataClass implements Insertable<InboxItem> {
  final String id;
  final String userId;
  final String title;
  final String? projectId;
  final int estimatedMinutes;
  final int priority;
  final String? note;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const InboxItem({
    required this.id,
    required this.userId,
    required this.title,
    this.projectId,
    required this.estimatedMinutes,
    required this.priority,
    this.note,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    map['estimated_minutes'] = Variable<int>(estimatedMinutes);
    map['priority'] = Variable<int>(priority);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    {
      map['created_at'] = Variable<String>(
        $InboxItemsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $InboxItemsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $InboxItemsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $InboxItemsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  InboxItemsCompanion toCompanion(bool nullToAbsent) {
    return InboxItemsCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      estimatedMinutes: Value(estimatedMinutes),
      priority: Value(priority),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory InboxItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxItem(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      estimatedMinutes: serializer.fromJson<int>(json['estimatedMinutes']),
      priority: serializer.fromJson<int>(json['priority']),
      note: serializer.fromJson<String?>(json['note']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'projectId': serializer.toJson<String?>(projectId),
      'estimatedMinutes': serializer.toJson<int>(estimatedMinutes),
      'priority': serializer.toJson<int>(priority),
      'note': serializer.toJson<String?>(note),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  InboxItem copyWith({
    String? id,
    String? userId,
    String? title,
    Value<String?> projectId = const Value.absent(),
    int? estimatedMinutes,
    int? priority,
    Value<String?> note = const Value.absent(),
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => InboxItem(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    projectId: projectId.present ? projectId.value : this.projectId,
    estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    priority: priority ?? this.priority,
    note: note.present ? note.value : this.note,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  InboxItem copyWithCompanion(InboxItemsCompanion data) {
    return InboxItem(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      estimatedMinutes: data.estimatedMinutes.present
          ? data.estimatedMinutes.value
          : this.estimatedMinutes,
      priority: data.priority.present ? data.priority.value : this.priority,
      note: data.note.present ? data.note.value : this.note,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxItem(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('projectId: $projectId, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('priority: $priority, ')
          ..write('note: $note, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    title,
    projectId,
    estimatedMinutes,
    priority,
    note,
    isArchived,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxItem &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.projectId == this.projectId &&
          other.estimatedMinutes == this.estimatedMinutes &&
          other.priority == this.priority &&
          other.note == this.note &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class InboxItemsCompanion extends UpdateCompanion<InboxItem> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String?> projectId;
  final Value<int> estimatedMinutes;
  final Value<int> priority;
  final Value<String?> note;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const InboxItemsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.projectId = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.priority = const Value.absent(),
    this.note = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxItemsCompanion.insert({
    required String id,
    required String userId,
    required String title,
    this.projectId = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.priority = const Value.absent(),
    this.note = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InboxItem> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? projectId,
    Expression<int>? estimatedMinutes,
    Expression<int>? priority,
    Expression<String>? note,
    Expression<bool>? isArchived,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (projectId != null) 'project_id': projectId,
      if (estimatedMinutes != null) 'estimated_minutes': estimatedMinutes,
      if (priority != null) 'priority': priority,
      if (note != null) 'note': note,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? title,
    Value<String?>? projectId,
    Value<int>? estimatedMinutes,
    Value<int>? priority,
    Value<String?>? note,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return InboxItemsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      projectId: projectId ?? this.projectId,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      priority: priority ?? this.priority,
      note: note ?? this.note,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (estimatedMinutes.present) {
      map['estimated_minutes'] = Variable<int>(estimatedMinutes.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $InboxItemsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $InboxItemsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $InboxItemsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $InboxItemsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxItemsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('projectId: $projectId, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('priority: $priority, ')
          ..write('note: $note, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyLogsTable extends DailyLogs
    with TableInfo<$DailyLogsTable, DailyLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productivityScoreMeta = const VerificationMeta(
    'productivityScore',
  );
  @override
  late final GeneratedColumn<int> productivityScore = GeneratedColumn<int>(
    'productivity_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _antiWasteScoreMeta = const VerificationMeta(
    'antiWasteScore',
  );
  @override
  late final GeneratedColumn<int> antiWasteScore = GeneratedColumn<int>(
    'anti_waste_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesTextMeta = const VerificationMeta(
    'notesText',
  );
  @override
  late final GeneratedColumn<String> notesText = GeneratedColumn<String>(
    'notes_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  extractedTags = GeneratedColumn<String>(
    'extracted_tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($DailyLogsTable.$converterextractedTags);
  static const VerificationMeta _highlightMeta = const VerificationMeta(
    'highlight',
  );
  @override
  late final GeneratedColumn<String> highlight = GeneratedColumn<String>(
    'highlight',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayTypeMeta = const VerificationMeta(
    'dayType',
  );
  @override
  late final GeneratedColumn<String> dayType = GeneratedColumn<String>(
    'day_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _sleepHoursMeta = const VerificationMeta(
    'sleepHours',
  );
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
    'sleep_hours',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyLevelMeta = const VerificationMeta(
    'energyLevel',
  );
  @override
  late final GeneratedColumn<int> energyLevel = GeneratedColumn<int>(
    'energy_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> closedAt =
      GeneratedColumn<String>(
        'closed_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DailyLogsTable.$converterclosedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DailyLogsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DailyLogsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($DailyLogsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DailyLogsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    date,
    productivityScore,
    antiWasteScore,
    notesText,
    extractedTags,
    highlight,
    dayType,
    sleepHours,
    energyLevel,
    closedAt,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('productivity_score')) {
      context.handle(
        _productivityScoreMeta,
        productivityScore.isAcceptableOrUnknown(
          data['productivity_score']!,
          _productivityScoreMeta,
        ),
      );
    }
    if (data.containsKey('anti_waste_score')) {
      context.handle(
        _antiWasteScoreMeta,
        antiWasteScore.isAcceptableOrUnknown(
          data['anti_waste_score']!,
          _antiWasteScoreMeta,
        ),
      );
    }
    if (data.containsKey('notes_text')) {
      context.handle(
        _notesTextMeta,
        notesText.isAcceptableOrUnknown(data['notes_text']!, _notesTextMeta),
      );
    }
    if (data.containsKey('highlight')) {
      context.handle(
        _highlightMeta,
        highlight.isAcceptableOrUnknown(data['highlight']!, _highlightMeta),
      );
    }
    if (data.containsKey('day_type')) {
      context.handle(
        _dayTypeMeta,
        dayType.isAcceptableOrUnknown(data['day_type']!, _dayTypeMeta),
      );
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
        _sleepHoursMeta,
        sleepHours.isAcceptableOrUnknown(data['sleep_hours']!, _sleepHoursMeta),
      );
    }
    if (data.containsKey('energy_level')) {
      context.handle(
        _energyLevelMeta,
        energyLevel.isAcceptableOrUnknown(
          data['energy_level']!,
          _energyLevelMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      productivityScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}productivity_score'],
      ),
      antiWasteScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anti_waste_score'],
      ),
      notesText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_text'],
      )!,
      extractedTags: $DailyLogsTable.$converterextractedTags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}extracted_tags'],
        )!,
      ),
      highlight: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}highlight'],
      ),
      dayType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_type'],
      )!,
      sleepHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_hours'],
      ),
      energyLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy_level'],
      ),
      closedAt: $DailyLogsTable.$converterclosedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}closed_at'],
        ),
      ),
      createdAt: $DailyLogsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $DailyLogsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $DailyLogsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $DailyLogsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $DailyLogsTable createAlias(String alias) {
    return $DailyLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterextractedTags =
      const StringListConverter();
  static TypeConverter<DateTime, String> $converterclosedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterclosedAtn =
      NullAwareTypeConverter.wrap($converterclosedAt);
  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class DailyLog extends DataClass implements Insertable<DailyLog> {
  final String id;
  final String userId;
  final String date;
  final int? productivityScore;
  final int? antiWasteScore;
  final String notesText;
  final List<String> extractedTags;
  final String? highlight;
  final String dayType;
  final double? sleepHours;
  final int? energyLevel;
  final DateTime? closedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const DailyLog({
    required this.id,
    required this.userId,
    required this.date,
    this.productivityScore,
    this.antiWasteScore,
    required this.notesText,
    required this.extractedTags,
    this.highlight,
    required this.dayType,
    this.sleepHours,
    this.energyLevel,
    this.closedAt,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || productivityScore != null) {
      map['productivity_score'] = Variable<int>(productivityScore);
    }
    if (!nullToAbsent || antiWasteScore != null) {
      map['anti_waste_score'] = Variable<int>(antiWasteScore);
    }
    map['notes_text'] = Variable<String>(notesText);
    {
      map['extracted_tags'] = Variable<String>(
        $DailyLogsTable.$converterextractedTags.toSql(extractedTags),
      );
    }
    if (!nullToAbsent || highlight != null) {
      map['highlight'] = Variable<String>(highlight);
    }
    map['day_type'] = Variable<String>(dayType);
    if (!nullToAbsent || sleepHours != null) {
      map['sleep_hours'] = Variable<double>(sleepHours);
    }
    if (!nullToAbsent || energyLevel != null) {
      map['energy_level'] = Variable<int>(energyLevel);
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<String>(
        $DailyLogsTable.$converterclosedAtn.toSql(closedAt),
      );
    }
    {
      map['created_at'] = Variable<String>(
        $DailyLogsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $DailyLogsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $DailyLogsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $DailyLogsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  DailyLogsCompanion toCompanion(bool nullToAbsent) {
    return DailyLogsCompanion(
      id: Value(id),
      userId: Value(userId),
      date: Value(date),
      productivityScore: productivityScore == null && nullToAbsent
          ? const Value.absent()
          : Value(productivityScore),
      antiWasteScore: antiWasteScore == null && nullToAbsent
          ? const Value.absent()
          : Value(antiWasteScore),
      notesText: Value(notesText),
      extractedTags: Value(extractedTags),
      highlight: highlight == null && nullToAbsent
          ? const Value.absent()
          : Value(highlight),
      dayType: Value(dayType),
      sleepHours: sleepHours == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepHours),
      energyLevel: energyLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(energyLevel),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory DailyLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyLog(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<String>(json['date']),
      productivityScore: serializer.fromJson<int?>(json['productivityScore']),
      antiWasteScore: serializer.fromJson<int?>(json['antiWasteScore']),
      notesText: serializer.fromJson<String>(json['notesText']),
      extractedTags: serializer.fromJson<List<String>>(json['extractedTags']),
      highlight: serializer.fromJson<String?>(json['highlight']),
      dayType: serializer.fromJson<String>(json['dayType']),
      sleepHours: serializer.fromJson<double?>(json['sleepHours']),
      energyLevel: serializer.fromJson<int?>(json['energyLevel']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<String>(date),
      'productivityScore': serializer.toJson<int?>(productivityScore),
      'antiWasteScore': serializer.toJson<int?>(antiWasteScore),
      'notesText': serializer.toJson<String>(notesText),
      'extractedTags': serializer.toJson<List<String>>(extractedTags),
      'highlight': serializer.toJson<String?>(highlight),
      'dayType': serializer.toJson<String>(dayType),
      'sleepHours': serializer.toJson<double?>(sleepHours),
      'energyLevel': serializer.toJson<int?>(energyLevel),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  DailyLog copyWith({
    String? id,
    String? userId,
    String? date,
    Value<int?> productivityScore = const Value.absent(),
    Value<int?> antiWasteScore = const Value.absent(),
    String? notesText,
    List<String>? extractedTags,
    Value<String?> highlight = const Value.absent(),
    String? dayType,
    Value<double?> sleepHours = const Value.absent(),
    Value<int?> energyLevel = const Value.absent(),
    Value<DateTime?> closedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => DailyLog(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    date: date ?? this.date,
    productivityScore: productivityScore.present
        ? productivityScore.value
        : this.productivityScore,
    antiWasteScore: antiWasteScore.present
        ? antiWasteScore.value
        : this.antiWasteScore,
    notesText: notesText ?? this.notesText,
    extractedTags: extractedTags ?? this.extractedTags,
    highlight: highlight.present ? highlight.value : this.highlight,
    dayType: dayType ?? this.dayType,
    sleepHours: sleepHours.present ? sleepHours.value : this.sleepHours,
    energyLevel: energyLevel.present ? energyLevel.value : this.energyLevel,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  DailyLog copyWithCompanion(DailyLogsCompanion data) {
    return DailyLog(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      productivityScore: data.productivityScore.present
          ? data.productivityScore.value
          : this.productivityScore,
      antiWasteScore: data.antiWasteScore.present
          ? data.antiWasteScore.value
          : this.antiWasteScore,
      notesText: data.notesText.present ? data.notesText.value : this.notesText,
      extractedTags: data.extractedTags.present
          ? data.extractedTags.value
          : this.extractedTags,
      highlight: data.highlight.present ? data.highlight.value : this.highlight,
      dayType: data.dayType.present ? data.dayType.value : this.dayType,
      sleepHours: data.sleepHours.present
          ? data.sleepHours.value
          : this.sleepHours,
      energyLevel: data.energyLevel.present
          ? data.energyLevel.value
          : this.energyLevel,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyLog(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('productivityScore: $productivityScore, ')
          ..write('antiWasteScore: $antiWasteScore, ')
          ..write('notesText: $notesText, ')
          ..write('extractedTags: $extractedTags, ')
          ..write('highlight: $highlight, ')
          ..write('dayType: $dayType, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('closedAt: $closedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    date,
    productivityScore,
    antiWasteScore,
    notesText,
    extractedTags,
    highlight,
    dayType,
    sleepHours,
    energyLevel,
    closedAt,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyLog &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.productivityScore == this.productivityScore &&
          other.antiWasteScore == this.antiWasteScore &&
          other.notesText == this.notesText &&
          other.extractedTags == this.extractedTags &&
          other.highlight == this.highlight &&
          other.dayType == this.dayType &&
          other.sleepHours == this.sleepHours &&
          other.energyLevel == this.energyLevel &&
          other.closedAt == this.closedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class DailyLogsCompanion extends UpdateCompanion<DailyLog> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> date;
  final Value<int?> productivityScore;
  final Value<int?> antiWasteScore;
  final Value<String> notesText;
  final Value<List<String>> extractedTags;
  final Value<String?> highlight;
  final Value<String> dayType;
  final Value<double?> sleepHours;
  final Value<int?> energyLevel;
  final Value<DateTime?> closedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const DailyLogsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.productivityScore = const Value.absent(),
    this.antiWasteScore = const Value.absent(),
    this.notesText = const Value.absent(),
    this.extractedTags = const Value.absent(),
    this.highlight = const Value.absent(),
    this.dayType = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.energyLevel = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyLogsCompanion.insert({
    required String id,
    required String userId,
    required String date,
    this.productivityScore = const Value.absent(),
    this.antiWasteScore = const Value.absent(),
    this.notesText = const Value.absent(),
    this.extractedTags = const Value.absent(),
    this.highlight = const Value.absent(),
    this.dayType = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.energyLevel = const Value.absent(),
    this.closedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       date = Value(date),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailyLog> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? date,
    Expression<int>? productivityScore,
    Expression<int>? antiWasteScore,
    Expression<String>? notesText,
    Expression<String>? extractedTags,
    Expression<String>? highlight,
    Expression<String>? dayType,
    Expression<double>? sleepHours,
    Expression<int>? energyLevel,
    Expression<String>? closedAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (productivityScore != null) 'productivity_score': productivityScore,
      if (antiWasteScore != null) 'anti_waste_score': antiWasteScore,
      if (notesText != null) 'notes_text': notesText,
      if (extractedTags != null) 'extracted_tags': extractedTags,
      if (highlight != null) 'highlight': highlight,
      if (dayType != null) 'day_type': dayType,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (energyLevel != null) 'energy_level': energyLevel,
      if (closedAt != null) 'closed_at': closedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? date,
    Value<int?>? productivityScore,
    Value<int?>? antiWasteScore,
    Value<String>? notesText,
    Value<List<String>>? extractedTags,
    Value<String?>? highlight,
    Value<String>? dayType,
    Value<double?>? sleepHours,
    Value<int?>? energyLevel,
    Value<DateTime?>? closedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return DailyLogsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      productivityScore: productivityScore ?? this.productivityScore,
      antiWasteScore: antiWasteScore ?? this.antiWasteScore,
      notesText: notesText ?? this.notesText,
      extractedTags: extractedTags ?? this.extractedTags,
      highlight: highlight ?? this.highlight,
      dayType: dayType ?? this.dayType,
      sleepHours: sleepHours ?? this.sleepHours,
      energyLevel: energyLevel ?? this.energyLevel,
      closedAt: closedAt ?? this.closedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (productivityScore.present) {
      map['productivity_score'] = Variable<int>(productivityScore.value);
    }
    if (antiWasteScore.present) {
      map['anti_waste_score'] = Variable<int>(antiWasteScore.value);
    }
    if (notesText.present) {
      map['notes_text'] = Variable<String>(notesText.value);
    }
    if (extractedTags.present) {
      map['extracted_tags'] = Variable<String>(
        $DailyLogsTable.$converterextractedTags.toSql(extractedTags.value),
      );
    }
    if (highlight.present) {
      map['highlight'] = Variable<String>(highlight.value);
    }
    if (dayType.present) {
      map['day_type'] = Variable<String>(dayType.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (energyLevel.present) {
      map['energy_level'] = Variable<int>(energyLevel.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<String>(
        $DailyLogsTable.$converterclosedAtn.toSql(closedAt.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $DailyLogsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $DailyLogsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $DailyLogsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt.value),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $DailyLogsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyLogsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('productivityScore: $productivityScore, ')
          ..write('antiWasteScore: $antiWasteScore, ')
          ..write('notesText: $notesText, ')
          ..write('extractedTags: $extractedTags, ')
          ..write('highlight: $highlight, ')
          ..write('dayType: $dayType, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('closedAt: $closedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurringTasksTable extends RecurringTasks
    with TableInfo<$RecurringTasksTable, RecurringTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> daysOfWeek =
      GeneratedColumn<String>(
        'days_of_week',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<int>>($RecurringTasksTable.$converterdaysOfWeek);
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _parentRecurringIdMeta = const VerificationMeta(
    'parentRecurringId',
  );
  @override
  late final GeneratedColumn<String> parentRecurringId =
      GeneratedColumn<String>(
        'parent_recurring_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RecurringTasksTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RecurringTasksTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($RecurringTasksTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($RecurringTasksTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    title,
    daysOfWeek,
    isActive,
    parentRecurringId,
    sortOrder,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecurringTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('parent_recurring_id')) {
      context.handle(
        _parentRecurringIdMeta,
        parentRecurringId.isAcceptableOrUnknown(
          data['parent_recurring_id']!,
          _parentRecurringIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      daysOfWeek: $RecurringTasksTable.$converterdaysOfWeek.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}days_of_week'],
        )!,
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      parentRecurringId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_recurring_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: $RecurringTasksTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $RecurringTasksTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $RecurringTasksTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $RecurringTasksTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $RecurringTasksTable createAlias(String alias) {
    return $RecurringTasksTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterdaysOfWeek =
      const IntListConverter();
  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class RecurringTask extends DataClass implements Insertable<RecurringTask> {
  final String id;
  final String userId;
  final String title;
  final List<int> daysOfWeek;
  final bool isActive;
  final String? parentRecurringId;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const RecurringTask({
    required this.id,
    required this.userId,
    required this.title,
    required this.daysOfWeek,
    required this.isActive,
    this.parentRecurringId,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    {
      map['days_of_week'] = Variable<String>(
        $RecurringTasksTable.$converterdaysOfWeek.toSql(daysOfWeek),
      );
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || parentRecurringId != null) {
      map['parent_recurring_id'] = Variable<String>(parentRecurringId);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    {
      map['created_at'] = Variable<String>(
        $RecurringTasksTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $RecurringTasksTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $RecurringTasksTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $RecurringTasksTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  RecurringTasksCompanion toCompanion(bool nullToAbsent) {
    return RecurringTasksCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      daysOfWeek: Value(daysOfWeek),
      isActive: Value(isActive),
      parentRecurringId: parentRecurringId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentRecurringId),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory RecurringTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringTask(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      daysOfWeek: serializer.fromJson<List<int>>(json['daysOfWeek']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      parentRecurringId: serializer.fromJson<String?>(
        json['parentRecurringId'],
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'daysOfWeek': serializer.toJson<List<int>>(daysOfWeek),
      'isActive': serializer.toJson<bool>(isActive),
      'parentRecurringId': serializer.toJson<String?>(parentRecurringId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  RecurringTask copyWith({
    String? id,
    String? userId,
    String? title,
    List<int>? daysOfWeek,
    bool? isActive,
    Value<String?> parentRecurringId = const Value.absent(),
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => RecurringTask(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    daysOfWeek: daysOfWeek ?? this.daysOfWeek,
    isActive: isActive ?? this.isActive,
    parentRecurringId: parentRecurringId.present
        ? parentRecurringId.value
        : this.parentRecurringId,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  RecurringTask copyWithCompanion(RecurringTasksCompanion data) {
    return RecurringTask(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      daysOfWeek: data.daysOfWeek.present
          ? data.daysOfWeek.value
          : this.daysOfWeek,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      parentRecurringId: data.parentRecurringId.present
          ? data.parentRecurringId.value
          : this.parentRecurringId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTask(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('daysOfWeek: $daysOfWeek, ')
          ..write('isActive: $isActive, ')
          ..write('parentRecurringId: $parentRecurringId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    title,
    daysOfWeek,
    isActive,
    parentRecurringId,
    sortOrder,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringTask &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.daysOfWeek == this.daysOfWeek &&
          other.isActive == this.isActive &&
          other.parentRecurringId == this.parentRecurringId &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class RecurringTasksCompanion extends UpdateCompanion<RecurringTask> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<List<int>> daysOfWeek;
  final Value<bool> isActive;
  final Value<String?> parentRecurringId;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const RecurringTasksCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.daysOfWeek = const Value.absent(),
    this.isActive = const Value.absent(),
    this.parentRecurringId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecurringTasksCompanion.insert({
    required String id,
    required String userId,
    required String title,
    this.daysOfWeek = const Value.absent(),
    this.isActive = const Value.absent(),
    this.parentRecurringId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RecurringTask> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? daysOfWeek,
    Expression<bool>? isActive,
    Expression<String>? parentRecurringId,
    Expression<int>? sortOrder,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (daysOfWeek != null) 'days_of_week': daysOfWeek,
      if (isActive != null) 'is_active': isActive,
      if (parentRecurringId != null) 'parent_recurring_id': parentRecurringId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecurringTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? title,
    Value<List<int>>? daysOfWeek,
    Value<bool>? isActive,
    Value<String?>? parentRecurringId,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return RecurringTasksCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      isActive: isActive ?? this.isActive,
      parentRecurringId: parentRecurringId ?? this.parentRecurringId,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (daysOfWeek.present) {
      map['days_of_week'] = Variable<String>(
        $RecurringTasksTable.$converterdaysOfWeek.toSql(daysOfWeek.value),
      );
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (parentRecurringId.present) {
      map['parent_recurring_id'] = Variable<String>(parentRecurringId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $RecurringTasksTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $RecurringTasksTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $RecurringTasksTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $RecurringTasksTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTasksCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('daysOfWeek: $daysOfWeek, ')
          ..write('isActive: $isActive, ')
          ..write('parentRecurringId: $parentRecurringId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<String> bucket = GeneratedColumn<String>(
    'bucket',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('scheduled'),
  );
  static const VerificationMeta _plannedWeekStartMeta = const VerificationMeta(
    'plannedWeekStart',
  );
  @override
  late final GeneratedColumn<String> plannedWeekStart = GeneratedColumn<String>(
    'planned_week_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> completedAt =
      GeneratedColumn<String>(
        'completed_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TasksTable.$convertercompletedAtn);
  static const VerificationMeta _parentTaskIdMeta = const VerificationMeta(
    'parentTaskId',
  );
  @override
  late final GeneratedColumn<String> parentTaskId = GeneratedColumn<String>(
    'parent_task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurringTaskIdMeta = const VerificationMeta(
    'recurringTaskId',
  );
  @override
  late final GeneratedColumn<String> recurringTaskId = GeneratedColumn<String>(
    'recurring_task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carriedFromTaskIdMeta = const VerificationMeta(
    'carriedFromTaskId',
  );
  @override
  late final GeneratedColumn<String> carriedFromTaskId =
      GeneratedColumn<String>(
        'carried_from_task_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedMinutesMeta = const VerificationMeta(
    'estimatedMinutes',
  );
  @override
  late final GeneratedColumn<int> estimatedMinutes = GeneratedColumn<int>(
    'estimated_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _customPomodoroMinMeta = const VerificationMeta(
    'customPomodoroMin',
  );
  @override
  late final GeneratedColumn<int> customPomodoroMin = GeneratedColumn<int>(
    'custom_pomodoro_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTopPriorityMeta = const VerificationMeta(
    'isTopPriority',
  );
  @override
  late final GeneratedColumn<bool> isTopPriority = GeneratedColumn<bool>(
    'is_top_priority',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_top_priority" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deferCountMeta = const VerificationMeta(
    'deferCount',
  );
  @override
  late final GeneratedColumn<int> deferCount = GeneratedColumn<int>(
    'defer_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TasksTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TasksTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($TasksTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TasksTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    title,
    date,
    bucket,
    plannedWeekStart,
    isCompleted,
    completedAt,
    parentTaskId,
    recurringTaskId,
    carriedFromTaskId,
    sortOrder,
    projectId,
    estimatedMinutes,
    customPomodoroMin,
    priority,
    note,
    isTopPriority,
    deferCount,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('bucket')) {
      context.handle(
        _bucketMeta,
        bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta),
      );
    }
    if (data.containsKey('planned_week_start')) {
      context.handle(
        _plannedWeekStartMeta,
        plannedWeekStart.isAcceptableOrUnknown(
          data['planned_week_start']!,
          _plannedWeekStartMeta,
        ),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('parent_task_id')) {
      context.handle(
        _parentTaskIdMeta,
        parentTaskId.isAcceptableOrUnknown(
          data['parent_task_id']!,
          _parentTaskIdMeta,
        ),
      );
    }
    if (data.containsKey('recurring_task_id')) {
      context.handle(
        _recurringTaskIdMeta,
        recurringTaskId.isAcceptableOrUnknown(
          data['recurring_task_id']!,
          _recurringTaskIdMeta,
        ),
      );
    }
    if (data.containsKey('carried_from_task_id')) {
      context.handle(
        _carriedFromTaskIdMeta,
        carriedFromTaskId.isAcceptableOrUnknown(
          data['carried_from_task_id']!,
          _carriedFromTaskIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('estimated_minutes')) {
      context.handle(
        _estimatedMinutesMeta,
        estimatedMinutes.isAcceptableOrUnknown(
          data['estimated_minutes']!,
          _estimatedMinutesMeta,
        ),
      );
    }
    if (data.containsKey('custom_pomodoro_min')) {
      context.handle(
        _customPomodoroMinMeta,
        customPomodoroMin.isAcceptableOrUnknown(
          data['custom_pomodoro_min']!,
          _customPomodoroMinMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_top_priority')) {
      context.handle(
        _isTopPriorityMeta,
        isTopPriority.isAcceptableOrUnknown(
          data['is_top_priority']!,
          _isTopPriorityMeta,
        ),
      );
    }
    if (data.containsKey('defer_count')) {
      context.handle(
        _deferCountMeta,
        deferCount.isAcceptableOrUnknown(data['defer_count']!, _deferCountMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      ),
      bucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bucket'],
      )!,
      plannedWeekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_week_start'],
      ),
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      completedAt: $TasksTable.$convertercompletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}completed_at'],
        ),
      ),
      parentTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_task_id'],
      ),
      recurringTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurring_task_id'],
      ),
      carriedFromTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carried_from_task_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      estimatedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_minutes'],
      )!,
      customPomodoroMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}custom_pomodoro_min'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isTopPriority: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_top_priority'],
      )!,
      deferCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}defer_count'],
      )!,
      createdAt: $TasksTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $TasksTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $TasksTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $TasksTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercompletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $convertercompletedAtn =
      NullAwareTypeConverter.wrap($convertercompletedAt);
  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class TaskItem extends DataClass implements Insertable<TaskItem> {
  final String id;
  final String userId;
  final String title;
  final String? date;
  final String bucket;
  final String? plannedWeekStart;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? parentTaskId;
  final String? recurringTaskId;
  final String? carriedFromTaskId;
  final int sortOrder;
  final String? projectId;
  final int estimatedMinutes;
  final int? customPomodoroMin;
  final int priority;
  final String? note;
  final bool isTopPriority;
  final int deferCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const TaskItem({
    required this.id,
    required this.userId,
    required this.title,
    this.date,
    required this.bucket,
    this.plannedWeekStart,
    required this.isCompleted,
    this.completedAt,
    this.parentTaskId,
    this.recurringTaskId,
    this.carriedFromTaskId,
    required this.sortOrder,
    this.projectId,
    required this.estimatedMinutes,
    this.customPomodoroMin,
    required this.priority,
    this.note,
    required this.isTopPriority,
    required this.deferCount,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<String>(date);
    }
    map['bucket'] = Variable<String>(bucket);
    if (!nullToAbsent || plannedWeekStart != null) {
      map['planned_week_start'] = Variable<String>(plannedWeekStart);
    }
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<String>(
        $TasksTable.$convertercompletedAtn.toSql(completedAt),
      );
    }
    if (!nullToAbsent || parentTaskId != null) {
      map['parent_task_id'] = Variable<String>(parentTaskId);
    }
    if (!nullToAbsent || recurringTaskId != null) {
      map['recurring_task_id'] = Variable<String>(recurringTaskId);
    }
    if (!nullToAbsent || carriedFromTaskId != null) {
      map['carried_from_task_id'] = Variable<String>(carriedFromTaskId);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    map['estimated_minutes'] = Variable<int>(estimatedMinutes);
    if (!nullToAbsent || customPomodoroMin != null) {
      map['custom_pomodoro_min'] = Variable<int>(customPomodoroMin);
    }
    map['priority'] = Variable<int>(priority);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_top_priority'] = Variable<bool>(isTopPriority);
    map['defer_count'] = Variable<int>(deferCount);
    {
      map['created_at'] = Variable<String>(
        $TasksTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $TasksTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $TasksTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $TasksTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      bucket: Value(bucket),
      plannedWeekStart: plannedWeekStart == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedWeekStart),
      isCompleted: Value(isCompleted),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      parentTaskId: parentTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentTaskId),
      recurringTaskId: recurringTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringTaskId),
      carriedFromTaskId: carriedFromTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(carriedFromTaskId),
      sortOrder: Value(sortOrder),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      estimatedMinutes: Value(estimatedMinutes),
      customPomodoroMin: customPomodoroMin == null && nullToAbsent
          ? const Value.absent()
          : Value(customPomodoroMin),
      priority: Value(priority),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isTopPriority: Value(isTopPriority),
      deferCount: Value(deferCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory TaskItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskItem(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<String?>(json['date']),
      bucket: serializer.fromJson<String>(json['bucket']),
      plannedWeekStart: serializer.fromJson<String?>(json['plannedWeekStart']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      parentTaskId: serializer.fromJson<String?>(json['parentTaskId']),
      recurringTaskId: serializer.fromJson<String?>(json['recurringTaskId']),
      carriedFromTaskId: serializer.fromJson<String?>(
        json['carriedFromTaskId'],
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      estimatedMinutes: serializer.fromJson<int>(json['estimatedMinutes']),
      customPomodoroMin: serializer.fromJson<int?>(json['customPomodoroMin']),
      priority: serializer.fromJson<int>(json['priority']),
      note: serializer.fromJson<String?>(json['note']),
      isTopPriority: serializer.fromJson<bool>(json['isTopPriority']),
      deferCount: serializer.fromJson<int>(json['deferCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<String?>(date),
      'bucket': serializer.toJson<String>(bucket),
      'plannedWeekStart': serializer.toJson<String?>(plannedWeekStart),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'parentTaskId': serializer.toJson<String?>(parentTaskId),
      'recurringTaskId': serializer.toJson<String?>(recurringTaskId),
      'carriedFromTaskId': serializer.toJson<String?>(carriedFromTaskId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'projectId': serializer.toJson<String?>(projectId),
      'estimatedMinutes': serializer.toJson<int>(estimatedMinutes),
      'customPomodoroMin': serializer.toJson<int?>(customPomodoroMin),
      'priority': serializer.toJson<int>(priority),
      'note': serializer.toJson<String?>(note),
      'isTopPriority': serializer.toJson<bool>(isTopPriority),
      'deferCount': serializer.toJson<int>(deferCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  TaskItem copyWith({
    String? id,
    String? userId,
    String? title,
    Value<String?> date = const Value.absent(),
    String? bucket,
    Value<String?> plannedWeekStart = const Value.absent(),
    bool? isCompleted,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> parentTaskId = const Value.absent(),
    Value<String?> recurringTaskId = const Value.absent(),
    Value<String?> carriedFromTaskId = const Value.absent(),
    int? sortOrder,
    Value<String?> projectId = const Value.absent(),
    int? estimatedMinutes,
    Value<int?> customPomodoroMin = const Value.absent(),
    int? priority,
    Value<String?> note = const Value.absent(),
    bool? isTopPriority,
    int? deferCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => TaskItem(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    date: date.present ? date.value : this.date,
    bucket: bucket ?? this.bucket,
    plannedWeekStart: plannedWeekStart.present
        ? plannedWeekStart.value
        : this.plannedWeekStart,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    parentTaskId: parentTaskId.present ? parentTaskId.value : this.parentTaskId,
    recurringTaskId: recurringTaskId.present
        ? recurringTaskId.value
        : this.recurringTaskId,
    carriedFromTaskId: carriedFromTaskId.present
        ? carriedFromTaskId.value
        : this.carriedFromTaskId,
    sortOrder: sortOrder ?? this.sortOrder,
    projectId: projectId.present ? projectId.value : this.projectId,
    estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    customPomodoroMin: customPomodoroMin.present
        ? customPomodoroMin.value
        : this.customPomodoroMin,
    priority: priority ?? this.priority,
    note: note.present ? note.value : this.note,
    isTopPriority: isTopPriority ?? this.isTopPriority,
    deferCount: deferCount ?? this.deferCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  TaskItem copyWithCompanion(TasksCompanion data) {
    return TaskItem(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      plannedWeekStart: data.plannedWeekStart.present
          ? data.plannedWeekStart.value
          : this.plannedWeekStart,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      parentTaskId: data.parentTaskId.present
          ? data.parentTaskId.value
          : this.parentTaskId,
      recurringTaskId: data.recurringTaskId.present
          ? data.recurringTaskId.value
          : this.recurringTaskId,
      carriedFromTaskId: data.carriedFromTaskId.present
          ? data.carriedFromTaskId.value
          : this.carriedFromTaskId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      estimatedMinutes: data.estimatedMinutes.present
          ? data.estimatedMinutes.value
          : this.estimatedMinutes,
      customPomodoroMin: data.customPomodoroMin.present
          ? data.customPomodoroMin.value
          : this.customPomodoroMin,
      priority: data.priority.present ? data.priority.value : this.priority,
      note: data.note.present ? data.note.value : this.note,
      isTopPriority: data.isTopPriority.present
          ? data.isTopPriority.value
          : this.isTopPriority,
      deferCount: data.deferCount.present
          ? data.deferCount.value
          : this.deferCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskItem(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('bucket: $bucket, ')
          ..write('plannedWeekStart: $plannedWeekStart, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('recurringTaskId: $recurringTaskId, ')
          ..write('carriedFromTaskId: $carriedFromTaskId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('projectId: $projectId, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('customPomodoroMin: $customPomodoroMin, ')
          ..write('priority: $priority, ')
          ..write('note: $note, ')
          ..write('isTopPriority: $isTopPriority, ')
          ..write('deferCount: $deferCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    userId,
    title,
    date,
    bucket,
    plannedWeekStart,
    isCompleted,
    completedAt,
    parentTaskId,
    recurringTaskId,
    carriedFromTaskId,
    sortOrder,
    projectId,
    estimatedMinutes,
    customPomodoroMin,
    priority,
    note,
    isTopPriority,
    deferCount,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskItem &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.date == this.date &&
          other.bucket == this.bucket &&
          other.plannedWeekStart == this.plannedWeekStart &&
          other.isCompleted == this.isCompleted &&
          other.completedAt == this.completedAt &&
          other.parentTaskId == this.parentTaskId &&
          other.recurringTaskId == this.recurringTaskId &&
          other.carriedFromTaskId == this.carriedFromTaskId &&
          other.sortOrder == this.sortOrder &&
          other.projectId == this.projectId &&
          other.estimatedMinutes == this.estimatedMinutes &&
          other.customPomodoroMin == this.customPomodoroMin &&
          other.priority == this.priority &&
          other.note == this.note &&
          other.isTopPriority == this.isTopPriority &&
          other.deferCount == this.deferCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class TasksCompanion extends UpdateCompanion<TaskItem> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String?> date;
  final Value<String> bucket;
  final Value<String?> plannedWeekStart;
  final Value<bool> isCompleted;
  final Value<DateTime?> completedAt;
  final Value<String?> parentTaskId;
  final Value<String?> recurringTaskId;
  final Value<String?> carriedFromTaskId;
  final Value<int> sortOrder;
  final Value<String?> projectId;
  final Value<int> estimatedMinutes;
  final Value<int?> customPomodoroMin;
  final Value<int> priority;
  final Value<String?> note;
  final Value<bool> isTopPriority;
  final Value<int> deferCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.bucket = const Value.absent(),
    this.plannedWeekStart = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    this.recurringTaskId = const Value.absent(),
    this.carriedFromTaskId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.projectId = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.customPomodoroMin = const Value.absent(),
    this.priority = const Value.absent(),
    this.note = const Value.absent(),
    this.isTopPriority = const Value.absent(),
    this.deferCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String userId,
    required String title,
    this.date = const Value.absent(),
    this.bucket = const Value.absent(),
    this.plannedWeekStart = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    this.recurringTaskId = const Value.absent(),
    this.carriedFromTaskId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.projectId = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.customPomodoroMin = const Value.absent(),
    this.priority = const Value.absent(),
    this.note = const Value.absent(),
    this.isTopPriority = const Value.absent(),
    this.deferCount = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TaskItem> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? date,
    Expression<String>? bucket,
    Expression<String>? plannedWeekStart,
    Expression<bool>? isCompleted,
    Expression<String>? completedAt,
    Expression<String>? parentTaskId,
    Expression<String>? recurringTaskId,
    Expression<String>? carriedFromTaskId,
    Expression<int>? sortOrder,
    Expression<String>? projectId,
    Expression<int>? estimatedMinutes,
    Expression<int>? customPomodoroMin,
    Expression<int>? priority,
    Expression<String>? note,
    Expression<bool>? isTopPriority,
    Expression<int>? deferCount,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (bucket != null) 'bucket': bucket,
      if (plannedWeekStart != null) 'planned_week_start': plannedWeekStart,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt,
      if (parentTaskId != null) 'parent_task_id': parentTaskId,
      if (recurringTaskId != null) 'recurring_task_id': recurringTaskId,
      if (carriedFromTaskId != null) 'carried_from_task_id': carriedFromTaskId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (projectId != null) 'project_id': projectId,
      if (estimatedMinutes != null) 'estimated_minutes': estimatedMinutes,
      if (customPomodoroMin != null) 'custom_pomodoro_min': customPomodoroMin,
      if (priority != null) 'priority': priority,
      if (note != null) 'note': note,
      if (isTopPriority != null) 'is_top_priority': isTopPriority,
      if (deferCount != null) 'defer_count': deferCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? title,
    Value<String?>? date,
    Value<String>? bucket,
    Value<String?>? plannedWeekStart,
    Value<bool>? isCompleted,
    Value<DateTime?>? completedAt,
    Value<String?>? parentTaskId,
    Value<String?>? recurringTaskId,
    Value<String?>? carriedFromTaskId,
    Value<int>? sortOrder,
    Value<String?>? projectId,
    Value<int>? estimatedMinutes,
    Value<int?>? customPomodoroMin,
    Value<int>? priority,
    Value<String?>? note,
    Value<bool>? isTopPriority,
    Value<int>? deferCount,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      date: date ?? this.date,
      bucket: bucket ?? this.bucket,
      plannedWeekStart: plannedWeekStart ?? this.plannedWeekStart,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      recurringTaskId: recurringTaskId ?? this.recurringTaskId,
      carriedFromTaskId: carriedFromTaskId ?? this.carriedFromTaskId,
      sortOrder: sortOrder ?? this.sortOrder,
      projectId: projectId ?? this.projectId,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      customPomodoroMin: customPomodoroMin ?? this.customPomodoroMin,
      priority: priority ?? this.priority,
      note: note ?? this.note,
      isTopPriority: isTopPriority ?? this.isTopPriority,
      deferCount: deferCount ?? this.deferCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<String>(bucket.value);
    }
    if (plannedWeekStart.present) {
      map['planned_week_start'] = Variable<String>(plannedWeekStart.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<String>(
        $TasksTable.$convertercompletedAtn.toSql(completedAt.value),
      );
    }
    if (parentTaskId.present) {
      map['parent_task_id'] = Variable<String>(parentTaskId.value);
    }
    if (recurringTaskId.present) {
      map['recurring_task_id'] = Variable<String>(recurringTaskId.value);
    }
    if (carriedFromTaskId.present) {
      map['carried_from_task_id'] = Variable<String>(carriedFromTaskId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (estimatedMinutes.present) {
      map['estimated_minutes'] = Variable<int>(estimatedMinutes.value);
    }
    if (customPomodoroMin.present) {
      map['custom_pomodoro_min'] = Variable<int>(customPomodoroMin.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isTopPriority.present) {
      map['is_top_priority'] = Variable<bool>(isTopPriority.value);
    }
    if (deferCount.present) {
      map['defer_count'] = Variable<int>(deferCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $TasksTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $TasksTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $TasksTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt.value),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $TasksTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('bucket: $bucket, ')
          ..write('plannedWeekStart: $plannedWeekStart, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('recurringTaskId: $recurringTaskId, ')
          ..write('carriedFromTaskId: $carriedFromTaskId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('projectId: $projectId, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('customPomodoroMin: $customPomodoroMin, ')
          ..write('priority: $priority, ')
          ..write('note: $note, ')
          ..write('isTopPriority: $isTopPriority, ')
          ..write('deferCount: $deferCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChallengesTable extends Challenges
    with TableInfo<$ChallengesTable, Challenge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _streakThresholdMeta = const VerificationMeta(
    'streakThreshold',
  );
  @override
  late final GeneratedColumn<int> streakThreshold = GeneratedColumn<int>(
    'streak_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChallengesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChallengesTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($ChallengesTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ChallengesTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    title,
    startDate,
    endDate,
    isActive,
    streakThreshold,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenges';
  @override
  VerificationContext validateIntegrity(
    Insertable<Challenge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('streak_threshold')) {
      context.handle(
        _streakThresholdMeta,
        streakThreshold.isAcceptableOrUnknown(
          data['streak_threshold']!,
          _streakThresholdMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Challenge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Challenge(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      streakThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_threshold'],
      )!,
      createdAt: $ChallengesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ChallengesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $ChallengesTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $ChallengesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $ChallengesTable createAlias(String alias) {
    return $ChallengesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class Challenge extends DataClass implements Insertable<Challenge> {
  final String id;
  final String userId;
  final String title;
  final String startDate;
  final String endDate;
  final bool isActive;
  final int streakThreshold;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const Challenge({
    required this.id,
    required this.userId,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.streakThreshold,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['is_active'] = Variable<bool>(isActive);
    map['streak_threshold'] = Variable<int>(streakThreshold);
    {
      map['created_at'] = Variable<String>(
        $ChallengesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $ChallengesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $ChallengesTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $ChallengesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  ChallengesCompanion toCompanion(bool nullToAbsent) {
    return ChallengesCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      startDate: Value(startDate),
      endDate: Value(endDate),
      isActive: Value(isActive),
      streakThreshold: Value(streakThreshold),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory Challenge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Challenge(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      streakThreshold: serializer.fromJson<int>(json['streakThreshold']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'isActive': serializer.toJson<bool>(isActive),
      'streakThreshold': serializer.toJson<int>(streakThreshold),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  Challenge copyWith({
    String? id,
    String? userId,
    String? title,
    String? startDate,
    String? endDate,
    bool? isActive,
    int? streakThreshold,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => Challenge(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    isActive: isActive ?? this.isActive,
    streakThreshold: streakThreshold ?? this.streakThreshold,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  Challenge copyWithCompanion(ChallengesCompanion data) {
    return Challenge(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      streakThreshold: data.streakThreshold.present
          ? data.streakThreshold.value
          : this.streakThreshold,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Challenge(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isActive: $isActive, ')
          ..write('streakThreshold: $streakThreshold, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    title,
    startDate,
    endDate,
    isActive,
    streakThreshold,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Challenge &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.isActive == this.isActive &&
          other.streakThreshold == this.streakThreshold &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class ChallengesCompanion extends UpdateCompanion<Challenge> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<bool> isActive;
  final Value<int> streakThreshold;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const ChallengesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.isActive = const Value.absent(),
    this.streakThreshold = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChallengesCompanion.insert({
    required String id,
    required String userId,
    required String title,
    required String startDate,
    required String endDate,
    this.isActive = const Value.absent(),
    this.streakThreshold = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title),
       startDate = Value(startDate),
       endDate = Value(endDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Challenge> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<bool>? isActive,
    Expression<int>? streakThreshold,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (isActive != null) 'is_active': isActive,
      if (streakThreshold != null) 'streak_threshold': streakThreshold,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChallengesCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? title,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<bool>? isActive,
    Value<int>? streakThreshold,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return ChallengesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      streakThreshold: streakThreshold ?? this.streakThreshold,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (streakThreshold.present) {
      map['streak_threshold'] = Variable<int>(streakThreshold.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $ChallengesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ChallengesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $ChallengesTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $ChallengesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isActive: $isActive, ')
          ..write('streakThreshold: $streakThreshold, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChallengeLogsTable extends ChallengeLogs
    with TableInfo<$ChallengeLogsTable, ChallengeLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengeLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challengeIdMeta = const VerificationMeta(
    'challengeId',
  );
  @override
  late final GeneratedColumn<String> challengeId = GeneratedColumn<String>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lowScoreReasonMeta = const VerificationMeta(
    'lowScoreReason',
  );
  @override
  late final GeneratedColumn<String> lowScoreReason = GeneratedColumn<String>(
    'low_score_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChallengeLogsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChallengeLogsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($ChallengeLogsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ChallengeLogsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    challengeId,
    date,
    score,
    lowScoreReason,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenge_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallengeLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(
          data['challenge_id']!,
          _challengeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('low_score_reason')) {
      context.handle(
        _lowScoreReasonMeta,
        lowScoreReason.isAcceptableOrUnknown(
          data['low_score_reason']!,
          _lowScoreReasonMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChallengeLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallengeLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}challenge_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      lowScoreReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}low_score_reason'],
      ),
      createdAt: $ChallengeLogsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ChallengeLogsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $ChallengeLogsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $ChallengeLogsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $ChallengeLogsTable createAlias(String alias) {
    return $ChallengeLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class ChallengeLog extends DataClass implements Insertable<ChallengeLog> {
  final String id;
  final String userId;
  final String challengeId;
  final String date;
  final int score;
  final String? lowScoreReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const ChallengeLog({
    required this.id,
    required this.userId,
    required this.challengeId,
    required this.date,
    required this.score,
    this.lowScoreReason,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['challenge_id'] = Variable<String>(challengeId);
    map['date'] = Variable<String>(date);
    map['score'] = Variable<int>(score);
    if (!nullToAbsent || lowScoreReason != null) {
      map['low_score_reason'] = Variable<String>(lowScoreReason);
    }
    {
      map['created_at'] = Variable<String>(
        $ChallengeLogsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $ChallengeLogsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $ChallengeLogsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $ChallengeLogsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  ChallengeLogsCompanion toCompanion(bool nullToAbsent) {
    return ChallengeLogsCompanion(
      id: Value(id),
      userId: Value(userId),
      challengeId: Value(challengeId),
      date: Value(date),
      score: Value(score),
      lowScoreReason: lowScoreReason == null && nullToAbsent
          ? const Value.absent()
          : Value(lowScoreReason),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory ChallengeLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallengeLog(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      challengeId: serializer.fromJson<String>(json['challengeId']),
      date: serializer.fromJson<String>(json['date']),
      score: serializer.fromJson<int>(json['score']),
      lowScoreReason: serializer.fromJson<String?>(json['lowScoreReason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'challengeId': serializer.toJson<String>(challengeId),
      'date': serializer.toJson<String>(date),
      'score': serializer.toJson<int>(score),
      'lowScoreReason': serializer.toJson<String?>(lowScoreReason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  ChallengeLog copyWith({
    String? id,
    String? userId,
    String? challengeId,
    String? date,
    int? score,
    Value<String?> lowScoreReason = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => ChallengeLog(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    challengeId: challengeId ?? this.challengeId,
    date: date ?? this.date,
    score: score ?? this.score,
    lowScoreReason: lowScoreReason.present
        ? lowScoreReason.value
        : this.lowScoreReason,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  ChallengeLog copyWithCompanion(ChallengeLogsCompanion data) {
    return ChallengeLog(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      challengeId: data.challengeId.present
          ? data.challengeId.value
          : this.challengeId,
      date: data.date.present ? data.date.value : this.date,
      score: data.score.present ? data.score.value : this.score,
      lowScoreReason: data.lowScoreReason.present
          ? data.lowScoreReason.value
          : this.lowScoreReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeLog(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('challengeId: $challengeId, ')
          ..write('date: $date, ')
          ..write('score: $score, ')
          ..write('lowScoreReason: $lowScoreReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    challengeId,
    date,
    score,
    lowScoreReason,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallengeLog &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.challengeId == this.challengeId &&
          other.date == this.date &&
          other.score == this.score &&
          other.lowScoreReason == this.lowScoreReason &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class ChallengeLogsCompanion extends UpdateCompanion<ChallengeLog> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> challengeId;
  final Value<String> date;
  final Value<int> score;
  final Value<String?> lowScoreReason;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const ChallengeLogsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.challengeId = const Value.absent(),
    this.date = const Value.absent(),
    this.score = const Value.absent(),
    this.lowScoreReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChallengeLogsCompanion.insert({
    required String id,
    required String userId,
    required String challengeId,
    required String date,
    required int score,
    this.lowScoreReason = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       challengeId = Value(challengeId),
       date = Value(date),
       score = Value(score),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ChallengeLog> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? challengeId,
    Expression<String>? date,
    Expression<int>? score,
    Expression<String>? lowScoreReason,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (challengeId != null) 'challenge_id': challengeId,
      if (date != null) 'date': date,
      if (score != null) 'score': score,
      if (lowScoreReason != null) 'low_score_reason': lowScoreReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChallengeLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? challengeId,
    Value<String>? date,
    Value<int>? score,
    Value<String?>? lowScoreReason,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return ChallengeLogsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      challengeId: challengeId ?? this.challengeId,
      date: date ?? this.date,
      score: score ?? this.score,
      lowScoreReason: lowScoreReason ?? this.lowScoreReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (challengeId.present) {
      map['challenge_id'] = Variable<String>(challengeId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (lowScoreReason.present) {
      map['low_score_reason'] = Variable<String>(lowScoreReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $ChallengeLogsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ChallengeLogsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $ChallengeLogsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $ChallengeLogsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeLogsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('challengeId: $challengeId, ')
          ..write('date: $date, ')
          ..write('score: $score, ')
          ..write('lowScoreReason: $lowScoreReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeeklyReviewsTable extends WeeklyReviews
    with TableInfo<$WeeklyReviewsTable, WeeklyReview> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklyReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartDateMeta = const VerificationMeta(
    'weekStartDate',
  );
  @override
  late final GeneratedColumn<String> weekStartDate = GeneratedColumn<String>(
    'week_start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextWeekAdjustmentMeta =
      const VerificationMeta('nextWeekAdjustment');
  @override
  late final GeneratedColumn<String> nextWeekAdjustment =
      GeneratedColumn<String>(
        'next_week_adjustment',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WeeklyReviewsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WeeklyReviewsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($WeeklyReviewsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($WeeklyReviewsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    weekStartDate,
    nextWeekAdjustment,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeeklyReview> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('week_start_date')) {
      context.handle(
        _weekStartDateMeta,
        weekStartDate.isAcceptableOrUnknown(
          data['week_start_date']!,
          _weekStartDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weekStartDateMeta);
    }
    if (data.containsKey('next_week_adjustment')) {
      context.handle(
        _nextWeekAdjustmentMeta,
        nextWeekAdjustment.isAcceptableOrUnknown(
          data['next_week_adjustment']!,
          _nextWeekAdjustmentMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeeklyReview map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklyReview(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      weekStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start_date'],
      )!,
      nextWeekAdjustment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_week_adjustment'],
      )!,
      createdAt: $WeeklyReviewsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $WeeklyReviewsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $WeeklyReviewsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $WeeklyReviewsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $WeeklyReviewsTable createAlias(String alias) {
    return $WeeklyReviewsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class WeeklyReview extends DataClass implements Insertable<WeeklyReview> {
  final String id;
  final String userId;
  final String weekStartDate;
  final String nextWeekAdjustment;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const WeeklyReview({
    required this.id,
    required this.userId,
    required this.weekStartDate,
    required this.nextWeekAdjustment,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['week_start_date'] = Variable<String>(weekStartDate);
    map['next_week_adjustment'] = Variable<String>(nextWeekAdjustment);
    {
      map['created_at'] = Variable<String>(
        $WeeklyReviewsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $WeeklyReviewsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $WeeklyReviewsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $WeeklyReviewsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  WeeklyReviewsCompanion toCompanion(bool nullToAbsent) {
    return WeeklyReviewsCompanion(
      id: Value(id),
      userId: Value(userId),
      weekStartDate: Value(weekStartDate),
      nextWeekAdjustment: Value(nextWeekAdjustment),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory WeeklyReview.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklyReview(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      weekStartDate: serializer.fromJson<String>(json['weekStartDate']),
      nextWeekAdjustment: serializer.fromJson<String>(
        json['nextWeekAdjustment'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'weekStartDate': serializer.toJson<String>(weekStartDate),
      'nextWeekAdjustment': serializer.toJson<String>(nextWeekAdjustment),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  WeeklyReview copyWith({
    String? id,
    String? userId,
    String? weekStartDate,
    String? nextWeekAdjustment,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => WeeklyReview(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    weekStartDate: weekStartDate ?? this.weekStartDate,
    nextWeekAdjustment: nextWeekAdjustment ?? this.nextWeekAdjustment,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  WeeklyReview copyWithCompanion(WeeklyReviewsCompanion data) {
    return WeeklyReview(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      weekStartDate: data.weekStartDate.present
          ? data.weekStartDate.value
          : this.weekStartDate,
      nextWeekAdjustment: data.nextWeekAdjustment.present
          ? data.nextWeekAdjustment.value
          : this.nextWeekAdjustment,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyReview(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('weekStartDate: $weekStartDate, ')
          ..write('nextWeekAdjustment: $nextWeekAdjustment, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    weekStartDate,
    nextWeekAdjustment,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklyReview &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.weekStartDate == this.weekStartDate &&
          other.nextWeekAdjustment == this.nextWeekAdjustment &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class WeeklyReviewsCompanion extends UpdateCompanion<WeeklyReview> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> weekStartDate;
  final Value<String> nextWeekAdjustment;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const WeeklyReviewsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.weekStartDate = const Value.absent(),
    this.nextWeekAdjustment = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklyReviewsCompanion.insert({
    required String id,
    required String userId,
    required String weekStartDate,
    this.nextWeekAdjustment = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       weekStartDate = Value(weekStartDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WeeklyReview> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? weekStartDate,
    Expression<String>? nextWeekAdjustment,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (weekStartDate != null) 'week_start_date': weekStartDate,
      if (nextWeekAdjustment != null)
        'next_week_adjustment': nextWeekAdjustment,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklyReviewsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? weekStartDate,
    Value<String>? nextWeekAdjustment,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return WeeklyReviewsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      weekStartDate: weekStartDate ?? this.weekStartDate,
      nextWeekAdjustment: nextWeekAdjustment ?? this.nextWeekAdjustment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (weekStartDate.present) {
      map['week_start_date'] = Variable<String>(weekStartDate.value);
    }
    if (nextWeekAdjustment.present) {
      map['next_week_adjustment'] = Variable<String>(nextWeekAdjustment.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $WeeklyReviewsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $WeeklyReviewsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $WeeklyReviewsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $WeeklyReviewsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyReviewsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('weekStartDate: $weekStartDate, ')
          ..write('nextWeekAdjustment: $nextWeekAdjustment, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PomodoroSessionsTable extends PomodoroSessions
    with TableInfo<$PomodoroSessionsTable, PomodoroSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PomodoroSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> startedAt =
      GeneratedColumn<String>(
        'started_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PomodoroSessionsTable.$converterstartedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> endedAt =
      GeneratedColumn<String>(
        'ended_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PomodoroSessionsTable.$converterendedAtn);
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('focus'),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('countdown'),
  );
  static const VerificationMeta _plannedDurationSecMeta =
      const VerificationMeta('plannedDurationSec');
  @override
  late final GeneratedColumn<int> plannedDurationSec = GeneratedColumn<int>(
    'planned_duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualDurationSecMeta = const VerificationMeta(
    'actualDurationSec',
  );
  @override
  late final GeneratedColumn<int> actualDurationSec = GeneratedColumn<int>(
    'actual_duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wasInterruptedMeta = const VerificationMeta(
    'wasInterrupted',
  );
  @override
  late final GeneratedColumn<bool> wasInterrupted = GeneratedColumn<bool>(
    'was_interrupted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_interrupted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isManualMeta = const VerificationMeta(
    'isManual',
  );
  @override
  late final GeneratedColumn<bool> isManual = GeneratedColumn<bool>(
    'is_manual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_manual" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PomodoroSessionsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PomodoroSessionsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($PomodoroSessionsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PomodoroSessionsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    date,
    startedAt,
    endedAt,
    durationSec,
    kind,
    taskId,
    completed,
    projectId,
    mode,
    plannedDurationSec,
    actualDurationSec,
    wasInterrupted,
    isManual,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pomodoro_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PomodoroSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('planned_duration_sec')) {
      context.handle(
        _plannedDurationSecMeta,
        plannedDurationSec.isAcceptableOrUnknown(
          data['planned_duration_sec']!,
          _plannedDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('actual_duration_sec')) {
      context.handle(
        _actualDurationSecMeta,
        actualDurationSec.isAcceptableOrUnknown(
          data['actual_duration_sec']!,
          _actualDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('was_interrupted')) {
      context.handle(
        _wasInterruptedMeta,
        wasInterrupted.isAcceptableOrUnknown(
          data['was_interrupted']!,
          _wasInterruptedMeta,
        ),
      );
    }
    if (data.containsKey('is_manual')) {
      context.handle(
        _isManualMeta,
        isManual.isAcceptableOrUnknown(data['is_manual']!, _isManualMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PomodoroSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PomodoroSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      startedAt: $PomodoroSessionsTable.$converterstartedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}started_at'],
        )!,
      ),
      endedAt: $PomodoroSessionsTable.$converterendedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ended_at'],
        ),
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      plannedDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_duration_sec'],
      )!,
      actualDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_duration_sec'],
      )!,
      wasInterrupted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_interrupted'],
      )!,
      isManual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_manual'],
      )!,
      createdAt: $PomodoroSessionsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $PomodoroSessionsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $PomodoroSessionsTable.$converterserverUpdatedAtn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}server_updated_at'],
            ),
          ),
      deletedAt: $PomodoroSessionsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $PomodoroSessionsTable createAlias(String alias) {
    return $PomodoroSessionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterstartedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterendedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterendedAtn =
      NullAwareTypeConverter.wrap($converterendedAt);
  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class PomodoroSession extends DataClass implements Insertable<PomodoroSession> {
  final String id;
  final String userId;
  final String date;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int durationSec;
  final String kind;
  final String? taskId;
  final bool completed;
  final String? projectId;
  final String mode;
  final int plannedDurationSec;
  final int actualDurationSec;
  final bool wasInterrupted;
  final bool isManual;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const PomodoroSession({
    required this.id,
    required this.userId,
    required this.date,
    required this.startedAt,
    this.endedAt,
    required this.durationSec,
    required this.kind,
    this.taskId,
    required this.completed,
    this.projectId,
    required this.mode,
    required this.plannedDurationSec,
    required this.actualDurationSec,
    required this.wasInterrupted,
    required this.isManual,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<String>(date);
    {
      map['started_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterstartedAt.toSql(startedAt),
      );
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterendedAtn.toSql(endedAt),
      );
    }
    map['duration_sec'] = Variable<int>(durationSec);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    map['completed'] = Variable<bool>(completed);
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    map['mode'] = Variable<String>(mode);
    map['planned_duration_sec'] = Variable<int>(plannedDurationSec);
    map['actual_duration_sec'] = Variable<int>(actualDurationSec);
    map['was_interrupted'] = Variable<bool>(wasInterrupted);
    map['is_manual'] = Variable<bool>(isManual);
    {
      map['created_at'] = Variable<String>(
        $PomodoroSessionsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt,
        ),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  PomodoroSessionsCompanion toCompanion(bool nullToAbsent) {
    return PomodoroSessionsCompanion(
      id: Value(id),
      userId: Value(userId),
      date: Value(date),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      durationSec: Value(durationSec),
      kind: Value(kind),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
      completed: Value(completed),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      mode: Value(mode),
      plannedDurationSec: Value(plannedDurationSec),
      actualDurationSec: Value(actualDurationSec),
      wasInterrupted: Value(wasInterrupted),
      isManual: Value(isManual),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory PomodoroSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PomodoroSession(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<String>(json['date']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      kind: serializer.fromJson<String>(json['kind']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      completed: serializer.fromJson<bool>(json['completed']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      mode: serializer.fromJson<String>(json['mode']),
      plannedDurationSec: serializer.fromJson<int>(json['plannedDurationSec']),
      actualDurationSec: serializer.fromJson<int>(json['actualDurationSec']),
      wasInterrupted: serializer.fromJson<bool>(json['wasInterrupted']),
      isManual: serializer.fromJson<bool>(json['isManual']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<String>(date),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'durationSec': serializer.toJson<int>(durationSec),
      'kind': serializer.toJson<String>(kind),
      'taskId': serializer.toJson<String?>(taskId),
      'completed': serializer.toJson<bool>(completed),
      'projectId': serializer.toJson<String?>(projectId),
      'mode': serializer.toJson<String>(mode),
      'plannedDurationSec': serializer.toJson<int>(plannedDurationSec),
      'actualDurationSec': serializer.toJson<int>(actualDurationSec),
      'wasInterrupted': serializer.toJson<bool>(wasInterrupted),
      'isManual': serializer.toJson<bool>(isManual),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  PomodoroSession copyWith({
    String? id,
    String? userId,
    String? date,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    int? durationSec,
    String? kind,
    Value<String?> taskId = const Value.absent(),
    bool? completed,
    Value<String?> projectId = const Value.absent(),
    String? mode,
    int? plannedDurationSec,
    int? actualDurationSec,
    bool? wasInterrupted,
    bool? isManual,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => PomodoroSession(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    date: date ?? this.date,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    durationSec: durationSec ?? this.durationSec,
    kind: kind ?? this.kind,
    taskId: taskId.present ? taskId.value : this.taskId,
    completed: completed ?? this.completed,
    projectId: projectId.present ? projectId.value : this.projectId,
    mode: mode ?? this.mode,
    plannedDurationSec: plannedDurationSec ?? this.plannedDurationSec,
    actualDurationSec: actualDurationSec ?? this.actualDurationSec,
    wasInterrupted: wasInterrupted ?? this.wasInterrupted,
    isManual: isManual ?? this.isManual,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  PomodoroSession copyWithCompanion(PomodoroSessionsCompanion data) {
    return PomodoroSession(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      kind: data.kind.present ? data.kind.value : this.kind,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      completed: data.completed.present ? data.completed.value : this.completed,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      mode: data.mode.present ? data.mode.value : this.mode,
      plannedDurationSec: data.plannedDurationSec.present
          ? data.plannedDurationSec.value
          : this.plannedDurationSec,
      actualDurationSec: data.actualDurationSec.present
          ? data.actualDurationSec.value
          : this.actualDurationSec,
      wasInterrupted: data.wasInterrupted.present
          ? data.wasInterrupted.value
          : this.wasInterrupted,
      isManual: data.isManual.present ? data.isManual.value : this.isManual,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PomodoroSession(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('kind: $kind, ')
          ..write('taskId: $taskId, ')
          ..write('completed: $completed, ')
          ..write('projectId: $projectId, ')
          ..write('mode: $mode, ')
          ..write('plannedDurationSec: $plannedDurationSec, ')
          ..write('actualDurationSec: $actualDurationSec, ')
          ..write('wasInterrupted: $wasInterrupted, ')
          ..write('isManual: $isManual, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    date,
    startedAt,
    endedAt,
    durationSec,
    kind,
    taskId,
    completed,
    projectId,
    mode,
    plannedDurationSec,
    actualDurationSec,
    wasInterrupted,
    isManual,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PomodoroSession &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.durationSec == this.durationSec &&
          other.kind == this.kind &&
          other.taskId == this.taskId &&
          other.completed == this.completed &&
          other.projectId == this.projectId &&
          other.mode == this.mode &&
          other.plannedDurationSec == this.plannedDurationSec &&
          other.actualDurationSec == this.actualDurationSec &&
          other.wasInterrupted == this.wasInterrupted &&
          other.isManual == this.isManual &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class PomodoroSessionsCompanion extends UpdateCompanion<PomodoroSession> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> date;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int> durationSec;
  final Value<String> kind;
  final Value<String?> taskId;
  final Value<bool> completed;
  final Value<String?> projectId;
  final Value<String> mode;
  final Value<int> plannedDurationSec;
  final Value<int> actualDurationSec;
  final Value<bool> wasInterrupted;
  final Value<bool> isManual;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const PomodoroSessionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.kind = const Value.absent(),
    this.taskId = const Value.absent(),
    this.completed = const Value.absent(),
    this.projectId = const Value.absent(),
    this.mode = const Value.absent(),
    this.plannedDurationSec = const Value.absent(),
    this.actualDurationSec = const Value.absent(),
    this.wasInterrupted = const Value.absent(),
    this.isManual = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PomodoroSessionsCompanion.insert({
    required String id,
    required String userId,
    required String date,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.kind = const Value.absent(),
    this.taskId = const Value.absent(),
    this.completed = const Value.absent(),
    this.projectId = const Value.absent(),
    this.mode = const Value.absent(),
    this.plannedDurationSec = const Value.absent(),
    this.actualDurationSec = const Value.absent(),
    this.wasInterrupted = const Value.absent(),
    this.isManual = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       date = Value(date),
       startedAt = Value(startedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PomodoroSession> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? date,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<int>? durationSec,
    Expression<String>? kind,
    Expression<String>? taskId,
    Expression<bool>? completed,
    Expression<String>? projectId,
    Expression<String>? mode,
    Expression<int>? plannedDurationSec,
    Expression<int>? actualDurationSec,
    Expression<bool>? wasInterrupted,
    Expression<bool>? isManual,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (durationSec != null) 'duration_sec': durationSec,
      if (kind != null) 'kind': kind,
      if (taskId != null) 'task_id': taskId,
      if (completed != null) 'completed': completed,
      if (projectId != null) 'project_id': projectId,
      if (mode != null) 'mode': mode,
      if (plannedDurationSec != null)
        'planned_duration_sec': plannedDurationSec,
      if (actualDurationSec != null) 'actual_duration_sec': actualDurationSec,
      if (wasInterrupted != null) 'was_interrupted': wasInterrupted,
      if (isManual != null) 'is_manual': isManual,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PomodoroSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? date,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<int>? durationSec,
    Value<String>? kind,
    Value<String?>? taskId,
    Value<bool>? completed,
    Value<String?>? projectId,
    Value<String>? mode,
    Value<int>? plannedDurationSec,
    Value<int>? actualDurationSec,
    Value<bool>? wasInterrupted,
    Value<bool>? isManual,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return PomodoroSessionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationSec: durationSec ?? this.durationSec,
      kind: kind ?? this.kind,
      taskId: taskId ?? this.taskId,
      completed: completed ?? this.completed,
      projectId: projectId ?? this.projectId,
      mode: mode ?? this.mode,
      plannedDurationSec: plannedDurationSec ?? this.plannedDurationSec,
      actualDurationSec: actualDurationSec ?? this.actualDurationSec,
      wasInterrupted: wasInterrupted ?? this.wasInterrupted,
      isManual: isManual ?? this.isManual,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterstartedAt.toSql(startedAt.value),
      );
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterendedAtn.toSql(endedAt.value),
      );
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (plannedDurationSec.present) {
      map['planned_duration_sec'] = Variable<int>(plannedDurationSec.value);
    }
    if (actualDurationSec.present) {
      map['actual_duration_sec'] = Variable<int>(actualDurationSec.value);
    }
    if (wasInterrupted.present) {
      map['was_interrupted'] = Variable<bool>(wasInterrupted.value);
    }
    if (isManual.present) {
      map['is_manual'] = Variable<bool>(isManual.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $PomodoroSessionsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $PomodoroSessionsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PomodoroSessionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('kind: $kind, ')
          ..write('taskId: $taskId, ')
          ..write('completed: $completed, ')
          ..write('projectId: $projectId, ')
          ..write('mode: $mode, ')
          ..write('plannedDurationSec: $plannedDurationSec, ')
          ..write('actualDurationSec: $actualDurationSec, ')
          ..write('wasInterrupted: $wasInterrupted, ')
          ..write('isManual: $isManual, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimeWasteEntriesTable extends TimeWasteEntries
    with TableInfo<$TimeWasteEntriesTable, TimeWasteEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimeWasteEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> occurredAt =
      GeneratedColumn<String>(
        'occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TimeWasteEntriesTable.$converteroccurredAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TimeWasteEntriesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TimeWasteEntriesTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($TimeWasteEntriesTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TimeWasteEntriesTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    date,
    reason,
    minutes,
    note,
    occurredAt,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'time_waste_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimeWasteEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimeWasteEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeWasteEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: $TimeWasteEntriesTable.$converteroccurredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}occurred_at'],
        )!,
      ),
      createdAt: $TimeWasteEntriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $TimeWasteEntriesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $TimeWasteEntriesTable.$converterserverUpdatedAtn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}server_updated_at'],
            ),
          ),
      deletedAt: $TimeWasteEntriesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $TimeWasteEntriesTable createAlias(String alias) {
    return $TimeWasteEntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converteroccurredAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class TimeWasteEntry extends DataClass implements Insertable<TimeWasteEntry> {
  final String id;
  final String userId;
  final String date;
  final String reason;
  final int minutes;
  final String? note;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const TimeWasteEntry({
    required this.id,
    required this.userId,
    required this.date,
    required this.reason,
    required this.minutes,
    this.note,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<String>(date);
    map['reason'] = Variable<String>(reason);
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['occurred_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converteroccurredAt.toSql(occurredAt),
      );
    }
    {
      map['created_at'] = Variable<String>(
        $TimeWasteEntriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt,
        ),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  TimeWasteEntriesCompanion toCompanion(bool nullToAbsent) {
    return TimeWasteEntriesCompanion(
      id: Value(id),
      userId: Value(userId),
      date: Value(date),
      reason: Value(reason),
      minutes: Value(minutes),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory TimeWasteEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimeWasteEntry(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<String>(json['date']),
      reason: serializer.fromJson<String>(json['reason']),
      minutes: serializer.fromJson<int>(json['minutes']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<String>(date),
      'reason': serializer.toJson<String>(reason),
      'minutes': serializer.toJson<int>(minutes),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  TimeWasteEntry copyWith({
    String? id,
    String? userId,
    String? date,
    String? reason,
    int? minutes,
    Value<String?> note = const Value.absent(),
    DateTime? occurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => TimeWasteEntry(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    date: date ?? this.date,
    reason: reason ?? this.reason,
    minutes: minutes ?? this.minutes,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  TimeWasteEntry copyWithCompanion(TimeWasteEntriesCompanion data) {
    return TimeWasteEntry(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      reason: data.reason.present ? data.reason.value : this.reason,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimeWasteEntry(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('reason: $reason, ')
          ..write('minutes: $minutes, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    date,
    reason,
    minutes,
    note,
    occurredAt,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimeWasteEntry &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.reason == this.reason &&
          other.minutes == this.minutes &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class TimeWasteEntriesCompanion extends UpdateCompanion<TimeWasteEntry> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> date;
  final Value<String> reason;
  final Value<int> minutes;
  final Value<String?> note;
  final Value<DateTime> occurredAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const TimeWasteEntriesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.reason = const Value.absent(),
    this.minutes = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimeWasteEntriesCompanion.insert({
    required String id,
    required String userId,
    required String date,
    required String reason,
    required int minutes,
    this.note = const Value.absent(),
    required DateTime occurredAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       date = Value(date),
       reason = Value(reason),
       minutes = Value(minutes),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TimeWasteEntry> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? date,
    Expression<String>? reason,
    Expression<int>? minutes,
    Expression<String>? note,
    Expression<String>? occurredAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (reason != null) 'reason': reason,
      if (minutes != null) 'minutes': minutes,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimeWasteEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? date,
    Value<String>? reason,
    Value<int>? minutes,
    Value<String?>? note,
    Value<DateTime>? occurredAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return TimeWasteEntriesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      minutes: minutes ?? this.minutes,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converteroccurredAt.toSql(occurredAt.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $TimeWasteEntriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $TimeWasteEntriesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimeWasteEntriesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('reason: $reason, ')
          ..write('minutes: $minutes, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BlockedAppsTable extends BlockedApps
    with TableInfo<$BlockedAppsTable, BlockedApp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BlockedAppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appNameMeta = const VerificationMeta(
    'appName',
  );
  @override
  late final GeneratedColumn<String> appName = GeneratedColumn<String>(
    'app_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BlockedAppsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    packageName,
    appName,
    isEnabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blocked_apps';
  @override
  VerificationContext validateIntegrity(
    Insertable<BlockedApp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('app_name')) {
      context.handle(
        _appNameMeta,
        appName.isAcceptableOrUnknown(data['app_name']!, _appNameMeta),
      );
    } else if (isInserting) {
      context.missing(_appNameMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageName};
  @override
  BlockedApp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BlockedApp(
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      appName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_name'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      createdAt: $BlockedAppsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $BlockedAppsTable createAlias(String alias) {
    return $BlockedAppsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
}

class BlockedApp extends DataClass implements Insertable<BlockedApp> {
  final String packageName;
  final String appName;
  final bool isEnabled;
  final DateTime createdAt;
  const BlockedApp({
    required this.packageName,
    required this.appName,
    required this.isEnabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_name'] = Variable<String>(packageName);
    map['app_name'] = Variable<String>(appName);
    map['is_enabled'] = Variable<bool>(isEnabled);
    {
      map['created_at'] = Variable<String>(
        $BlockedAppsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  BlockedAppsCompanion toCompanion(bool nullToAbsent) {
    return BlockedAppsCompanion(
      packageName: Value(packageName),
      appName: Value(appName),
      isEnabled: Value(isEnabled),
      createdAt: Value(createdAt),
    );
  }

  factory BlockedApp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BlockedApp(
      packageName: serializer.fromJson<String>(json['packageName']),
      appName: serializer.fromJson<String>(json['appName']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packageName': serializer.toJson<String>(packageName),
      'appName': serializer.toJson<String>(appName),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BlockedApp copyWith({
    String? packageName,
    String? appName,
    bool? isEnabled,
    DateTime? createdAt,
  }) => BlockedApp(
    packageName: packageName ?? this.packageName,
    appName: appName ?? this.appName,
    isEnabled: isEnabled ?? this.isEnabled,
    createdAt: createdAt ?? this.createdAt,
  );
  BlockedApp copyWithCompanion(BlockedAppsCompanion data) {
    return BlockedApp(
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      appName: data.appName.present ? data.appName.value : this.appName,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BlockedApp(')
          ..write('packageName: $packageName, ')
          ..write('appName: $appName, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(packageName, appName, isEnabled, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BlockedApp &&
          other.packageName == this.packageName &&
          other.appName == this.appName &&
          other.isEnabled == this.isEnabled &&
          other.createdAt == this.createdAt);
}

class BlockedAppsCompanion extends UpdateCompanion<BlockedApp> {
  final Value<String> packageName;
  final Value<String> appName;
  final Value<bool> isEnabled;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BlockedAppsCompanion({
    this.packageName = const Value.absent(),
    this.appName = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BlockedAppsCompanion.insert({
    required String packageName,
    required String appName,
    this.isEnabled = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : packageName = Value(packageName),
       appName = Value(appName),
       createdAt = Value(createdAt);
  static Insertable<BlockedApp> custom({
    Expression<String>? packageName,
    Expression<String>? appName,
    Expression<bool>? isEnabled,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageName != null) 'package_name': packageName,
      if (appName != null) 'app_name': appName,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BlockedAppsCompanion copyWith({
    Value<String>? packageName,
    Value<String>? appName,
    Value<bool>? isEnabled,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BlockedAppsCompanion(
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (appName.present) {
      map['app_name'] = Variable<String>(appName.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $BlockedAppsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BlockedAppsCompanion(')
          ..write('packageName: $packageName, ')
          ..write('appName: $appName, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyStatsTable extends DailyStats
    with TableInfo<$DailyStatsTable, DailyStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedTasksMeta = const VerificationMeta(
    'completedTasks',
  );
  @override
  late final GeneratedColumn<int> completedTasks = GeneratedColumn<int>(
    'completed_tasks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalTasksMeta = const VerificationMeta(
    'totalTasks',
  );
  @override
  late final GeneratedColumn<int> totalTasks = GeneratedColumn<int>(
    'total_tasks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wastedMinutesMeta = const VerificationMeta(
    'wastedMinutes',
  );
  @override
  late final GeneratedColumn<int> wastedMinutes = GeneratedColumn<int>(
    'wasted_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _focusMinutesMeta = const VerificationMeta(
    'focusMinutes',
  );
  @override
  late final GeneratedColumn<int> focusMinutes = GeneratedColumn<int>(
    'focus_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DailyStatsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    date,
    completedTasks,
    totalTasks,
    wastedMinutes,
    focusMinutes,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('completed_tasks')) {
      context.handle(
        _completedTasksMeta,
        completedTasks.isAcceptableOrUnknown(
          data['completed_tasks']!,
          _completedTasksMeta,
        ),
      );
    }
    if (data.containsKey('total_tasks')) {
      context.handle(
        _totalTasksMeta,
        totalTasks.isAcceptableOrUnknown(data['total_tasks']!, _totalTasksMeta),
      );
    }
    if (data.containsKey('wasted_minutes')) {
      context.handle(
        _wastedMinutesMeta,
        wastedMinutes.isAcceptableOrUnknown(
          data['wasted_minutes']!,
          _wastedMinutesMeta,
        ),
      );
    }
    if (data.containsKey('focus_minutes')) {
      context.handle(
        _focusMinutesMeta,
        focusMinutes.isAcceptableOrUnknown(
          data['focus_minutes']!,
          _focusMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, date};
  @override
  DailyStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStat(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      completedTasks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_tasks'],
      )!,
      totalTasks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_tasks'],
      )!,
      wastedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wasted_minutes'],
      )!,
      focusMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}focus_minutes'],
      )!,
      updatedAt: $DailyStatsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $DailyStatsTable createAlias(String alias) {
    return $DailyStatsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
}

class DailyStat extends DataClass implements Insertable<DailyStat> {
  final String userId;
  final String date;
  final int completedTasks;
  final int totalTasks;
  final int wastedMinutes;
  final int focusMinutes;
  final DateTime updatedAt;
  const DailyStat({
    required this.userId,
    required this.date,
    required this.completedTasks,
    required this.totalTasks,
    required this.wastedMinutes,
    required this.focusMinutes,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<String>(date);
    map['completed_tasks'] = Variable<int>(completedTasks);
    map['total_tasks'] = Variable<int>(totalTasks);
    map['wasted_minutes'] = Variable<int>(wastedMinutes);
    map['focus_minutes'] = Variable<int>(focusMinutes);
    {
      map['updated_at'] = Variable<String>(
        $DailyStatsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  DailyStatsCompanion toCompanion(bool nullToAbsent) {
    return DailyStatsCompanion(
      userId: Value(userId),
      date: Value(date),
      completedTasks: Value(completedTasks),
      totalTasks: Value(totalTasks),
      wastedMinutes: Value(wastedMinutes),
      focusMinutes: Value(focusMinutes),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailyStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStat(
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<String>(json['date']),
      completedTasks: serializer.fromJson<int>(json['completedTasks']),
      totalTasks: serializer.fromJson<int>(json['totalTasks']),
      wastedMinutes: serializer.fromJson<int>(json['wastedMinutes']),
      focusMinutes: serializer.fromJson<int>(json['focusMinutes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<String>(date),
      'completedTasks': serializer.toJson<int>(completedTasks),
      'totalTasks': serializer.toJson<int>(totalTasks),
      'wastedMinutes': serializer.toJson<int>(wastedMinutes),
      'focusMinutes': serializer.toJson<int>(focusMinutes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DailyStat copyWith({
    String? userId,
    String? date,
    int? completedTasks,
    int? totalTasks,
    int? wastedMinutes,
    int? focusMinutes,
    DateTime? updatedAt,
  }) => DailyStat(
    userId: userId ?? this.userId,
    date: date ?? this.date,
    completedTasks: completedTasks ?? this.completedTasks,
    totalTasks: totalTasks ?? this.totalTasks,
    wastedMinutes: wastedMinutes ?? this.wastedMinutes,
    focusMinutes: focusMinutes ?? this.focusMinutes,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DailyStat copyWithCompanion(DailyStatsCompanion data) {
    return DailyStat(
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      completedTasks: data.completedTasks.present
          ? data.completedTasks.value
          : this.completedTasks,
      totalTasks: data.totalTasks.present
          ? data.totalTasks.value
          : this.totalTasks,
      wastedMinutes: data.wastedMinutes.present
          ? data.wastedMinutes.value
          : this.wastedMinutes,
      focusMinutes: data.focusMinutes.present
          ? data.focusMinutes.value
          : this.focusMinutes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStat(')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('completedTasks: $completedTasks, ')
          ..write('totalTasks: $totalTasks, ')
          ..write('wastedMinutes: $wastedMinutes, ')
          ..write('focusMinutes: $focusMinutes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    date,
    completedTasks,
    totalTasks,
    wastedMinutes,
    focusMinutes,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStat &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.completedTasks == this.completedTasks &&
          other.totalTasks == this.totalTasks &&
          other.wastedMinutes == this.wastedMinutes &&
          other.focusMinutes == this.focusMinutes &&
          other.updatedAt == this.updatedAt);
}

class DailyStatsCompanion extends UpdateCompanion<DailyStat> {
  final Value<String> userId;
  final Value<String> date;
  final Value<int> completedTasks;
  final Value<int> totalTasks;
  final Value<int> wastedMinutes;
  final Value<int> focusMinutes;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DailyStatsCompanion({
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.completedTasks = const Value.absent(),
    this.totalTasks = const Value.absent(),
    this.wastedMinutes = const Value.absent(),
    this.focusMinutes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyStatsCompanion.insert({
    required String userId,
    required String date,
    this.completedTasks = const Value.absent(),
    this.totalTasks = const Value.absent(),
    this.wastedMinutes = const Value.absent(),
    this.focusMinutes = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       date = Value(date),
       updatedAt = Value(updatedAt);
  static Insertable<DailyStat> custom({
    Expression<String>? userId,
    Expression<String>? date,
    Expression<int>? completedTasks,
    Expression<int>? totalTasks,
    Expression<int>? wastedMinutes,
    Expression<int>? focusMinutes,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (completedTasks != null) 'completed_tasks': completedTasks,
      if (totalTasks != null) 'total_tasks': totalTasks,
      if (wastedMinutes != null) 'wasted_minutes': wastedMinutes,
      if (focusMinutes != null) 'focus_minutes': focusMinutes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyStatsCompanion copyWith({
    Value<String>? userId,
    Value<String>? date,
    Value<int>? completedTasks,
    Value<int>? totalTasks,
    Value<int>? wastedMinutes,
    Value<int>? focusMinutes,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DailyStatsCompanion(
      userId: userId ?? this.userId,
      date: date ?? this.date,
      completedTasks: completedTasks ?? this.completedTasks,
      totalTasks: totalTasks ?? this.totalTasks,
      wastedMinutes: wastedMinutes ?? this.wastedMinutes,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (completedTasks.present) {
      map['completed_tasks'] = Variable<int>(completedTasks.value);
    }
    if (totalTasks.present) {
      map['total_tasks'] = Variable<int>(totalTasks.value);
    }
    if (wastedMinutes.present) {
      map['wasted_minutes'] = Variable<int>(wastedMinutes.value);
    }
    if (focusMinutes.present) {
      map['focus_minutes'] = Variable<int>(focusMinutes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $DailyStatsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatsCompanion(')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('completedTasks: $completedTasks, ')
          ..write('totalTasks: $totalTasks, ')
          ..write('wastedMinutes: $wastedMinutes, ')
          ..write('focusMinutes: $focusMinutes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActiveTimersTable extends ActiveTimers
    with TableInfo<$ActiveTimersTable, ActiveTimer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActiveTimersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('current'),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('countdown'),
  );
  static const VerificationMeta _plannedDurationSecMeta =
      const VerificationMeta('plannedDurationSec');
  @override
  late final GeneratedColumn<int> plannedDurationSec = GeneratedColumn<int>(
    'planned_duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> startedAt =
      GeneratedColumn<String>(
        'started_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ActiveTimersTable.$converterstartedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> pausedAt =
      GeneratedColumn<String>(
        'paused_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ActiveTimersTable.$converterpausedAtn);
  static const VerificationMeta _accumulatedPausedSecMeta =
      const VerificationMeta('accumulatedPausedSec');
  @override
  late final GeneratedColumn<int> accumulatedPausedSec = GeneratedColumn<int>(
    'accumulated_paused_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('focus'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    sessionId,
    logicalDate,
    taskId,
    projectId,
    mode,
    plannedDurationSec,
    startedAt,
    pausedAt,
    accumulatedPausedSec,
    phase,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_timers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActiveTimer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('planned_duration_sec')) {
      context.handle(
        _plannedDurationSecMeta,
        plannedDurationSec.isAcceptableOrUnknown(
          data['planned_duration_sec']!,
          _plannedDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('accumulated_paused_sec')) {
      context.handle(
        _accumulatedPausedSecMeta,
        accumulatedPausedSec.isAcceptableOrUnknown(
          data['accumulated_paused_sec']!,
          _accumulatedPausedSecMeta,
        ),
      );
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActiveTimer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActiveTimer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      plannedDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_duration_sec'],
      )!,
      startedAt: $ActiveTimersTable.$converterstartedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}started_at'],
        )!,
      ),
      pausedAt: $ActiveTimersTable.$converterpausedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}paused_at'],
        ),
      ),
      accumulatedPausedSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accumulated_paused_sec'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
    );
  }

  @override
  $ActiveTimersTable createAlias(String alias) {
    return $ActiveTimersTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterstartedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterpausedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterpausedAtn =
      NullAwareTypeConverter.wrap($converterpausedAt);
}

class ActiveTimer extends DataClass implements Insertable<ActiveTimer> {
  final String id;
  final String userId;
  final String sessionId;
  final String logicalDate;
  final String? taskId;
  final String? projectId;
  final String mode;
  final int plannedDurationSec;
  final DateTime startedAt;
  final DateTime? pausedAt;
  final int accumulatedPausedSec;
  final String phase;
  const ActiveTimer({
    required this.id,
    required this.userId,
    required this.sessionId,
    required this.logicalDate,
    this.taskId,
    this.projectId,
    required this.mode,
    required this.plannedDurationSec,
    required this.startedAt,
    this.pausedAt,
    required this.accumulatedPausedSec,
    required this.phase,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['session_id'] = Variable<String>(sessionId);
    map['logical_date'] = Variable<String>(logicalDate);
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    map['mode'] = Variable<String>(mode);
    map['planned_duration_sec'] = Variable<int>(plannedDurationSec);
    {
      map['started_at'] = Variable<String>(
        $ActiveTimersTable.$converterstartedAt.toSql(startedAt),
      );
    }
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<String>(
        $ActiveTimersTable.$converterpausedAtn.toSql(pausedAt),
      );
    }
    map['accumulated_paused_sec'] = Variable<int>(accumulatedPausedSec);
    map['phase'] = Variable<String>(phase);
    return map;
  }

  ActiveTimersCompanion toCompanion(bool nullToAbsent) {
    return ActiveTimersCompanion(
      id: Value(id),
      userId: Value(userId),
      sessionId: Value(sessionId),
      logicalDate: Value(logicalDate),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      mode: Value(mode),
      plannedDurationSec: Value(plannedDurationSec),
      startedAt: Value(startedAt),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      accumulatedPausedSec: Value(accumulatedPausedSec),
      phase: Value(phase),
    );
  }

  factory ActiveTimer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActiveTimer(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      mode: serializer.fromJson<String>(json['mode']),
      plannedDurationSec: serializer.fromJson<int>(json['plannedDurationSec']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      accumulatedPausedSec: serializer.fromJson<int>(
        json['accumulatedPausedSec'],
      ),
      phase: serializer.fromJson<String>(json['phase']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'sessionId': serializer.toJson<String>(sessionId),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'taskId': serializer.toJson<String?>(taskId),
      'projectId': serializer.toJson<String?>(projectId),
      'mode': serializer.toJson<String>(mode),
      'plannedDurationSec': serializer.toJson<int>(plannedDurationSec),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'accumulatedPausedSec': serializer.toJson<int>(accumulatedPausedSec),
      'phase': serializer.toJson<String>(phase),
    };
  }

  ActiveTimer copyWith({
    String? id,
    String? userId,
    String? sessionId,
    String? logicalDate,
    Value<String?> taskId = const Value.absent(),
    Value<String?> projectId = const Value.absent(),
    String? mode,
    int? plannedDurationSec,
    DateTime? startedAt,
    Value<DateTime?> pausedAt = const Value.absent(),
    int? accumulatedPausedSec,
    String? phase,
  }) => ActiveTimer(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    sessionId: sessionId ?? this.sessionId,
    logicalDate: logicalDate ?? this.logicalDate,
    taskId: taskId.present ? taskId.value : this.taskId,
    projectId: projectId.present ? projectId.value : this.projectId,
    mode: mode ?? this.mode,
    plannedDurationSec: plannedDurationSec ?? this.plannedDurationSec,
    startedAt: startedAt ?? this.startedAt,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    accumulatedPausedSec: accumulatedPausedSec ?? this.accumulatedPausedSec,
    phase: phase ?? this.phase,
  );
  ActiveTimer copyWithCompanion(ActiveTimersCompanion data) {
    return ActiveTimer(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      mode: data.mode.present ? data.mode.value : this.mode,
      plannedDurationSec: data.plannedDurationSec.present
          ? data.plannedDurationSec.value
          : this.plannedDurationSec,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      accumulatedPausedSec: data.accumulatedPausedSec.present
          ? data.accumulatedPausedSec.value
          : this.accumulatedPausedSec,
      phase: data.phase.present ? data.phase.value : this.phase,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActiveTimer(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sessionId: $sessionId, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('taskId: $taskId, ')
          ..write('projectId: $projectId, ')
          ..write('mode: $mode, ')
          ..write('plannedDurationSec: $plannedDurationSec, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('accumulatedPausedSec: $accumulatedPausedSec, ')
          ..write('phase: $phase')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    sessionId,
    logicalDate,
    taskId,
    projectId,
    mode,
    plannedDurationSec,
    startedAt,
    pausedAt,
    accumulatedPausedSec,
    phase,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActiveTimer &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.sessionId == this.sessionId &&
          other.logicalDate == this.logicalDate &&
          other.taskId == this.taskId &&
          other.projectId == this.projectId &&
          other.mode == this.mode &&
          other.plannedDurationSec == this.plannedDurationSec &&
          other.startedAt == this.startedAt &&
          other.pausedAt == this.pausedAt &&
          other.accumulatedPausedSec == this.accumulatedPausedSec &&
          other.phase == this.phase);
}

class ActiveTimersCompanion extends UpdateCompanion<ActiveTimer> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> sessionId;
  final Value<String> logicalDate;
  final Value<String?> taskId;
  final Value<String?> projectId;
  final Value<String> mode;
  final Value<int> plannedDurationSec;
  final Value<DateTime> startedAt;
  final Value<DateTime?> pausedAt;
  final Value<int> accumulatedPausedSec;
  final Value<String> phase;
  final Value<int> rowid;
  const ActiveTimersCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.taskId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.mode = const Value.absent(),
    this.plannedDurationSec = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.accumulatedPausedSec = const Value.absent(),
    this.phase = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActiveTimersCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String sessionId,
    required String logicalDate,
    this.taskId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.mode = const Value.absent(),
    this.plannedDurationSec = const Value.absent(),
    required DateTime startedAt,
    this.pausedAt = const Value.absent(),
    this.accumulatedPausedSec = const Value.absent(),
    this.phase = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       sessionId = Value(sessionId),
       logicalDate = Value(logicalDate),
       startedAt = Value(startedAt);
  static Insertable<ActiveTimer> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? sessionId,
    Expression<String>? logicalDate,
    Expression<String>? taskId,
    Expression<String>? projectId,
    Expression<String>? mode,
    Expression<int>? plannedDurationSec,
    Expression<String>? startedAt,
    Expression<String>? pausedAt,
    Expression<int>? accumulatedPausedSec,
    Expression<String>? phase,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (sessionId != null) 'session_id': sessionId,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (taskId != null) 'task_id': taskId,
      if (projectId != null) 'project_id': projectId,
      if (mode != null) 'mode': mode,
      if (plannedDurationSec != null)
        'planned_duration_sec': plannedDurationSec,
      if (startedAt != null) 'started_at': startedAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (accumulatedPausedSec != null)
        'accumulated_paused_sec': accumulatedPausedSec,
      if (phase != null) 'phase': phase,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActiveTimersCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? sessionId,
    Value<String>? logicalDate,
    Value<String?>? taskId,
    Value<String?>? projectId,
    Value<String>? mode,
    Value<int>? plannedDurationSec,
    Value<DateTime>? startedAt,
    Value<DateTime?>? pausedAt,
    Value<int>? accumulatedPausedSec,
    Value<String>? phase,
    Value<int>? rowid,
  }) {
    return ActiveTimersCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sessionId: sessionId ?? this.sessionId,
      logicalDate: logicalDate ?? this.logicalDate,
      taskId: taskId ?? this.taskId,
      projectId: projectId ?? this.projectId,
      mode: mode ?? this.mode,
      plannedDurationSec: plannedDurationSec ?? this.plannedDurationSec,
      startedAt: startedAt ?? this.startedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      accumulatedPausedSec: accumulatedPausedSec ?? this.accumulatedPausedSec,
      phase: phase ?? this.phase,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (plannedDurationSec.present) {
      map['planned_duration_sec'] = Variable<int>(plannedDurationSec.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(
        $ActiveTimersTable.$converterstartedAt.toSql(startedAt.value),
      );
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<String>(
        $ActiveTimersTable.$converterpausedAtn.toSql(pausedAt.value),
      );
    }
    if (accumulatedPausedSec.present) {
      map['accumulated_paused_sec'] = Variable<int>(accumulatedPausedSec.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActiveTimersCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sessionId: $sessionId, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('taskId: $taskId, ')
          ..write('projectId: $projectId, ')
          ..write('mode: $mode, ')
          ..write('plannedDurationSec: $plannedDurationSec, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('accumulatedPausedSec: $accumulatedPausedSec, ')
          ..write('phase: $phase, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarEventsTable extends CalendarEvents
    with TableInfo<$CalendarEventsTable, CalendarEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>?, String> daysOfWeek =
      GeneratedColumn<String>(
        'days_of_week',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<int>?>($CalendarEventsTable.$converterdaysOfWeekn);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CalendarEventsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CalendarEventsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($CalendarEventsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CalendarEventsTable.$converterdeletedAtn);
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    title,
    startDate,
    endDate,
    startTime,
    endTime,
    daysOfWeek,
    note,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalendarEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      )!,
      daysOfWeek: $CalendarEventsTable.$converterdaysOfWeekn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}days_of_week'],
        ),
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: $CalendarEventsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $CalendarEventsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverUpdatedAt: $CalendarEventsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $CalendarEventsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $CalendarEventsTable createAlias(String alias) {
    return $CalendarEventsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterdaysOfWeek =
      const IntListConverter();
  static TypeConverter<List<int>?, String?> $converterdaysOfWeekn =
      NullAwareTypeConverter.wrap($converterdaysOfWeek);
  static TypeConverter<DateTime, String> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, String> $converterserverUpdatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class CalendarEvent extends DataClass implements Insertable<CalendarEvent> {
  final String id;
  final String userId;
  final String title;
  final String startDate;
  final String? endDate;
  final String startTime;
  final String endTime;
  final List<int>? daysOfWeek;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  const CalendarEvent({
    required this.id,
    required this.userId,
    required this.title,
    required this.startDate,
    this.endDate,
    required this.startTime,
    required this.endTime,
    this.daysOfWeek,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.deletedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['start_time'] = Variable<String>(startTime);
    map['end_time'] = Variable<String>(endTime);
    if (!nullToAbsent || daysOfWeek != null) {
      map['days_of_week'] = Variable<String>(
        $CalendarEventsTable.$converterdaysOfWeekn.toSql(daysOfWeek),
      );
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['created_at'] = Variable<String>(
        $CalendarEventsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<String>(
        $CalendarEventsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(
        $CalendarEventsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $CalendarEventsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  CalendarEventsCompanion toCompanion(bool nullToAbsent) {
    return CalendarEventsCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      startTime: Value(startTime),
      endTime: Value(endTime),
      daysOfWeek: daysOfWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(daysOfWeek),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isSynced: Value(isSynced),
    );
  }

  factory CalendarEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarEvent(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      startTime: serializer.fromJson<String>(json['startTime']),
      endTime: serializer.fromJson<String>(json['endTime']),
      daysOfWeek: serializer.fromJson<List<int>?>(json['daysOfWeek']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'startTime': serializer.toJson<String>(startTime),
      'endTime': serializer.toJson<String>(endTime),
      'daysOfWeek': serializer.toJson<List<int>?>(daysOfWeek),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  CalendarEvent copyWith({
    String? id,
    String? userId,
    String? title,
    String? startDate,
    Value<String?> endDate = const Value.absent(),
    String? startTime,
    String? endTime,
    Value<List<int>?> daysOfWeek = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isSynced,
  }) => CalendarEvent(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    daysOfWeek: daysOfWeek.present ? daysOfWeek.value : this.daysOfWeek,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  CalendarEvent copyWithCompanion(CalendarEventsCompanion data) {
    return CalendarEvent(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      daysOfWeek: data.daysOfWeek.present
          ? data.daysOfWeek.value
          : this.daysOfWeek,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEvent(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('daysOfWeek: $daysOfWeek, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    title,
    startDate,
    endDate,
    startTime,
    endTime,
    daysOfWeek,
    note,
    createdAt,
    updatedAt,
    serverUpdatedAt,
    deletedAt,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarEvent &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.daysOfWeek == this.daysOfWeek &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isSynced == this.isSynced);
}

class CalendarEventsCompanion extends UpdateCompanion<CalendarEvent> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<String> startTime;
  final Value<String> endTime;
  final Value<List<int>?> daysOfWeek;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const CalendarEventsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.daysOfWeek = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarEventsCompanion.insert({
    required String id,
    required String userId,
    required String title,
    required String startDate,
    this.endDate = const Value.absent(),
    required String startTime,
    required String endTime,
    this.daysOfWeek = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title),
       startDate = Value(startDate),
       startTime = Value(startTime),
       endTime = Value(endTime),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CalendarEvent> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? startTime,
    Expression<String>? endTime,
    Expression<String>? daysOfWeek,
    Expression<String>? note,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? deletedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (daysOfWeek != null) 'days_of_week': daysOfWeek,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? title,
    Value<String>? startDate,
    Value<String?>? endDate,
    Value<String>? startTime,
    Value<String>? endTime,
    Value<List<int>?>? daysOfWeek,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return CalendarEventsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    if (daysOfWeek.present) {
      map['days_of_week'] = Variable<String>(
        $CalendarEventsTable.$converterdaysOfWeekn.toSql(daysOfWeek.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $CalendarEventsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $CalendarEventsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(
        $CalendarEventsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $CalendarEventsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEventsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('daysOfWeek: $daysOfWeek, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $InboxItemsTable inboxItems = $InboxItemsTable(this);
  late final $DailyLogsTable dailyLogs = $DailyLogsTable(this);
  late final $RecurringTasksTable recurringTasks = $RecurringTasksTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $ChallengesTable challenges = $ChallengesTable(this);
  late final $ChallengeLogsTable challengeLogs = $ChallengeLogsTable(this);
  late final $WeeklyReviewsTable weeklyReviews = $WeeklyReviewsTable(this);
  late final $PomodoroSessionsTable pomodoroSessions = $PomodoroSessionsTable(
    this,
  );
  late final $TimeWasteEntriesTable timeWasteEntries = $TimeWasteEntriesTable(
    this,
  );
  late final $BlockedAppsTable blockedApps = $BlockedAppsTable(this);
  late final $DailyStatsTable dailyStats = $DailyStatsTable(this);
  late final $ActiveTimersTable activeTimers = $ActiveTimersTable(this);
  late final $CalendarEventsTable calendarEvents = $CalendarEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settings,
    projects,
    inboxItems,
    dailyLogs,
    recurringTasks,
    tasks,
    challenges,
    challengeLogs,
    weeklyReviews,
    pomodoroSessions,
    timeWasteEntries,
    blockedApps,
    dailyStats,
    activeTimers,
    calendarEvents,
  ];
}
