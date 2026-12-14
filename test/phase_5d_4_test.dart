import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/utils/logical_date.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/repositories/calendar_events_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/features/planning/widgets/visual_calendar_grid.dart';
import 'package:muhasabat_al_nafs/features/today/today_providers.dart';
import 'package:muhasabat_al_nafs/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 5D-4: Visual Calendar Grid [ Lists | Grid ]', () {
    test('Adaptive visibleDatesForWidth shows 3 days on mobile and 7 on desktop',
        () {
      final weekDates = LogicalDate.weekDatesFor('2026-12-12', weekStartDay: 6);
      expect(weekDates.length, 7);

      final mobileDates = VisualCalendarGrid.visibleDatesForWidth(
        weekDates: weekDates,
        selectedDate: '2026-12-12',
        maxWidth: 360,
      );
      expect(mobileDates.length, 3);
      expect(mobileDates, ['2026-12-12', '2026-12-13', '2026-12-14']);

      final desktopDates = VisualCalendarGrid.visibleDatesForWidth(
        weekDates: weekDates,
        selectedDate: '2026-12-12',
        maxWidth: 960,
      );
      expect(desktopDates.length, 7);
    });

    testWidgets(
        'Grid view renders hourly events + top tasks strip with tap-to-add and 0 overflow on 360px & 1100px',
        (tester) async {
      const today = '2026-12-12';
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final todayRepo = TodayRepository(db, userId: kDefaultLocalUserId);
      final eventsRepo =
          CalendarEventsRepository(db, userId: kDefaultLocalUserId);

      await todayRepo.addTask(date: today, title: 'Review Notes');
      await eventsRepo.createEvent(
        title: 'Clinical Lecture',
        startDate: today,
        startTime: '09:00',
        endTime: '11:00',
      );

      // 1) Mobile 360px viewport: 3 days + zero overflow + tap empty hour slot.
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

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

      await tester.tap(find.text('Grid'));
      await tester.pumpAndSettle();

      expect(find.byType(VisualCalendarGrid), findsOneWidget);
      expect(find.text('Clinical Lecture'), findsOneWidget);
      expect(find.text('Tasks (1)'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Tap empty 14:00 hour slot -> opens Event Quick-Add pre-filled with 14:00..15:00.
      final slot14 = find.byKey(const ValueKey('grid-slot-$today-14'));
      await tester.scrollUntilVisible(
        slot14,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(slot14);
      await tester.pumpAndSettle();
      await tester.tap(slot14);
      await tester.pumpAndSettle();

      expect(find.text('Start: 14:00'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ).first,
        'OSCE Workshop',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('OSCE Workshop'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 2) Desktop 1100px viewport: all 7 days + zero overflow.
      await tester.binding.setSurfaceSize(const Size(1100, 820));
      await tester.pumpAndSettle();
      expect(find.text('Tasks (1)'), findsWidgets);
      expect(find.text('OSCE Workshop'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });
}
