import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/utils/daily_capacity_math.dart';
import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/repositories/calendar_events_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/features/settings/settings_screen.dart';
import 'package:muhasabat_al_nafs/features/today/today_providers.dart';
import 'package:muhasabat_al_nafs/main.dart';

CalendarEvent _fakeEvent({
  required String id,
  required String startTime,
  required String endTime,
}) {
  final now = UtcTime.now();
  return CalendarEvent(
    id: id,
    userId: kDefaultLocalUserId,
    title: 'Event $id',
    startDate: '2026-12-12',
    endDate: null,
    startTime: startTime,
    endTime: endTime,
    daysOfWeek: null,
    note: null,
    createdAt: now,
    updatedAt: now,
    serverUpdatedAt: null,
    deletedAt: null,
    isSynced: true,
  );
}

TaskWithSubtasks _fakeTask({
  required String id,
  int estimatedMinutes = 0,
  bool isCompleted = false,
  List<TaskItem> subtasks = const [],
}) {
  final now = UtcTime.now();
  return TaskWithSubtasks(
    task: TaskItem(
      id: id,
      userId: kDefaultLocalUserId,
      title: 'Task $id',
      date: '2026-12-12',
      bucket: 'scheduled',
      plannedWeekStart: null,
      parentTaskId: null,
      projectId: null,
      estimatedMinutes: estimatedMinutes,
      customPomodoroMin: null,
      priority: 0,
      note: null,
      isCompleted: isCompleted,
      completedAt: null,
      isTopPriority: false,
      deferCount: 0,
      sortOrder: 0,
      recurringTaskId: null,
      carriedFromTaskId: null,
      createdAt: now,
      updatedAt: now,
      serverUpdatedAt: null,
      deletedAt: null,
      isSynced: true,
    ),
    subtasks: subtasks,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 5D-3: Daily Capacity Bar & Interval Union Math', () {
    test(
        'Merges overlapping calendar_events before subtracting from effectiveDayHours and caps by dailyFocusBudgetMin',
        () {
      // 09:00-11:00 (120m) overlapping 10:00-12:00 (120m) => union 180m (never 240m).
      final events = [
        _fakeEvent(id: 'e1', startTime: '09:00', endTime: '11:00'),
        _fakeEvent(id: 'e2', startTime: '10:00', endTime: '12:00'),
      ];
      final tasks = [
        _fakeTask(id: 't1', estimatedMinutes: 120),
        _fakeTask(id: 't2', estimatedMinutes: 60),
        _fakeTask(id: 't3', estimatedMinutes: 0), // unestimated -> +1 badge
        _fakeTask(id: 't4', estimatedMinutes: 90, isCompleted: true), // done -> excluded
      ];

      final res = DailyCapacityMath.compute(
        dayTasks: tasks,
        dayEvents: events,
        dailyFocusBudgetMin: 360,
        effectiveDayHours: 8, // 480m - 180m union = 300m
        isOffDay: false,
      );

      expect(res.eventUnionMinutes, 180);
      expect(res.availableMinutes, 300);
      expect(res.scheduledMinutes, 180);
      expect(res.unestimatedTaskCount, 1);
      expect(res.band, CapacityBand.comfortable);
      expect(res.ratio, closeTo(0.6, 0.001));

      // Budget lower than available hours clamps to budget.
      final capped = DailyCapacityMath.compute(
        dayTasks: tasks,
        dayEvents: events,
        dailyFocusBudgetMin: 150,
        effectiveDayHours: 8,
        isOffDay: false,
      );
      expect(capped.availableMinutes, 150);
      expect(capped.band, CapacityBand.overbooked);
      expect(capped.ratio, 1.0);
    });

    test('Handles 0 available minutes and day_type == off cleanly without NaN',
        () {
      final fullDayEvents = [
        _fakeEvent(id: 'e1', startTime: '08:00', endTime: '18:00'), // 600m
      ];
      final tasks = [_fakeTask(id: 't1', estimatedMinutes: 45)];

      final zeroAvail = DailyCapacityMath.compute(
        dayTasks: tasks,
        dayEvents: fullDayEvents,
        dailyFocusBudgetMin: 360,
        effectiveDayHours: 8, // 480m - 600m => clamped to 0m
        isOffDay: false,
      );
      expect(zeroAvail.availableMinutes, 0);
      expect(zeroAvail.ratio.isNaN, isFalse);
      expect(zeroAvail.ratio, 1.0);
      expect(zeroAvail.band, CapacityBand.overbooked);

      final offDay = DailyCapacityMath.compute(
        dayTasks: tasks,
        dayEvents: const [],
        dailyFocusBudgetMin: 360,
        effectiveDayHours: 8,
        isOffDay: true,
      );
      expect(offDay.isOffDay, isTrue);
      expect(offDay.availableMinutes, 0);
      expect(offDay.band, CapacityBand.offDay);
      expect(offDay.ratio, 0.0);
    });

    testWidgets(
        'PlanningScreen renders Daily Capacity Bar with Overbooked + unestimated badges and Settings renders Capacity controls',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final todayRepo = TodayRepository(db, userId: kDefaultLocalUserId);
      final eventsRepo =
          CalendarEventsRepository(db, userId: kDefaultLocalUserId);
      const today = '2026-12-12';

      await todayRepo.updateSettings(
        dailyFocusBudgetMin: 360,
        effectiveDayHours: 8,
      );
      // Overlapping events: 09:00-11:00 & 10:00-12:00 => union 180m => avail 300m
      await eventsRepo.createEvent(
        title: 'Lecture A',
        startDate: today,
        startTime: '09:00',
        endTime: '11:00',
      );
      await eventsRepo.createEvent(
        title: 'Lecture B',
        startDate: today,
        startTime: '10:00',
        endTime: '12:00',
      );
      // Overbooked: 330m scheduled > 300m available + 1 unestimated
      await todayRepo.addTask(
        date: today,
        title: 'Deep Anatomy',
        estimatedMinutes: 330,
      );
      await todayRepo.addTask(
        date: today,
        title: 'Quick Email',
        estimatedMinutes: 0,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            logicalTodayProvider.overrideWith((_) async => today),
          ],
          child: const MuhasabatApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Planning'));
      await tester.pumpAndSettle();

      expect(find.text('330m scheduled / 300m available'), findsOneWidget);
      expect(find.text('Overbooked'), findsOneWidget);
      expect(find.text('(+1 without estimate)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Verify SettingsScreen renders Daily Focus Capacity section cleanly.
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Daily Focus Capacity'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Daily Focus Capacity'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });
}
