import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/features/timer/focus_timer_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';
import 'package:muhasabat_al_nafs/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 5D-1D: Circular Reveal Portal & Vertical Minute Wheel', () {
    testWidgets(
        'Center Focus tab opens FocusTimerScreen via ClipPath reveal portal and Minute Wheel updates plannedMinutes when idle & switches to fixed clock when running',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return const MuhasabatApp();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap center Focus destination -> inspect mid-transition for ClipPath reveal.
      await tester.tap(find.text('Focus'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(find.byKey(const ValueKey('focus-reveal-clip')), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(FocusTimerScreen), findsOneWidget);

      // Idle countdown displays LTR Vertical Minute Wheel inside ShaderMask.
      final wheelFinder = find.byKey(const ValueKey('timer-minute-wheel'));
      expect(wheelFinder, findsOneWidget);
      expect(
        Directionality.of(tester.element(wheelFinder)),
        TextDirection.ltr,
      );
      expect(find.byKey(const ValueKey('timer-fixed-clock')), findsNothing);
      expect(container.read(timerControllerProvider).plannedMinutes, 25);

      // Drag wheel vertically to pick a different duration.
      await tester.drag(wheelFinder, const Offset(0, -156));
      await tester.pumpAndSettle();
      expect(
        container.read(timerControllerProvider).plannedMinutes,
        greaterThan(25),
      );

      // Starting focus transitions smoothly to fixed clock digits.
      await container.read(timerControllerProvider.notifier).start();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('timer-fixed-clock')), findsOneWidget);
      expect(wheelFinder, findsNothing);

      // Discarding restores idle wheel cleanly.
      await container
          .read(timerControllerProvider.notifier)
          .discardActiveSession();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(wheelFinder, findsOneWidget);

      // Stopwatch mode hides countdown wheel cleanly.
      container
          .read(timerControllerProvider.notifier)
          .setMode(TimerMode.stopwatch);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('timer-fixed-clock')), findsOneWidget);
      expect(wheelFinder, findsNothing);

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });
}
