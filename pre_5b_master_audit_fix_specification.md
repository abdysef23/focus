# Pre-5B Master Audit & Fix Specification (Muhasabat Al-Nafs)

This is the complete, unified audit and fix specification for Phase 5A before starting Phase 5B. It covers critical performance/RAM/battery bottlenecks, silent data-loss & crash bugs, sync race conditions, architectural improvements, and UI/UX polish.

Execute in strict priority order: **P0 (Critical Performance, Crashes & Sync Safety)** → **P1 (Logic, Timer, State & Edge Cases)** → **P2 (UI/UX, Accessibility, Storage & Offline Themes)**. Add/update unit and widget tests for every P0/P1 fix.

---

## P0 — Critical Crashes, Sync Safety, Performance & RAM

### 1. Guest-to-User Migration Crash on Re-Login (`auth_repository.dart`)
* **Bug:** `_migrateGuestDataToUser` runs raw `UPDATE daily_logs SET user_id = ?`, `UPDATE daily_stats SET user_id = ?`, and `UPDATE weekly_reviews SET user_id = ?`. If a user signs out, opens the app (creating today's guest `daily_logs`/`daily_stats`), and signs back in on the same day, SQLite throws `UNIQUE constraint failed (user_id, date)` and blocks login. Also, `weekly_reviews.id` is never updated to the new user's deterministic UUIDv5.
* **Fix:**
  * Before reassigning `user_id`, detect colliding `(newUserId, date)` rows in `daily_logs`, `daily_stats`, and `weekly_reviews`.
  * For `daily_logs`: merge guest `notes_text` into the existing user row using `NotesMergeHelper.merge`, keep non-null scores, mark `is_synced = 0`, and delete the colliding guest row.
  * For `daily_stats`: delete colliding guest rows (they will be recomputed).
  * For `weekly_reviews`: merge or delete colliding guest rows, and update non-colliding `weekly_reviews.id` using `DeterministicUuid.forWeeklyReview`.

### 2. Sync Lost-Update Race Condition & Pagination Tie Bug (`sync_service.dart`)
* **Bugs:**
  1. **Lost Update Race:** `_pushInBatches` marks pushed rows `is_synced = 1 WHERE id IN (ids)`. If the user edits a task or note during the 1–3s network request, the newer local edit is marked synced and never pushed.
  2. **Pagination Tie Skip:** `pullDelta` uses `gt('server_updated_at', cursorIso)` with `LIMIT 500`. Bulk upserts share identical `now()` timestamps in Postgres; if row 500 and row 501 share the same `server_updated_at`, row 501+ are permanently skipped.
  3. **Task FK Ordering:** `_pushTasks` orders parents before subtasks, but ignores `carried_from_task_id` dependencies across dates.
  4. **Stale `daily_stats` & Lost Scalar Edits:** Pulling `tasks`, `pomodoro_sessions`, `time_waste_entries`, or `daily_logs` never recomputes `daily_stats` for affected dates. In `_mergeRemoteDailyLog`, `isSynced: Value(!keepDirty)` drops local scalar edits (`productivityScore`, `closedAt`) when notes match.
  5. **Tombstone Delete Storm:** `_cleanupTombstones` sends 11 `DELETE` requests to Supabase on *every* sync cycle.
* **Fixes:**
  * Mark pushed rows synced using `WHERE id = ? AND updated_at = ?` (so rows modified mid-flight remain `is_synced = 0`).
  * Switch `pullDelta` to composite keyset pagination on `(server_updated_at, id)` ordered by `server_updated_at ASC, id ASC`.
  * Order `_pushTasks` by `date ASC` (parents before children) to satisfy `carried_from_task_id` FKs.
  * Collect all `date` values modified during Pull and recompute `daily_stats` for each at the end of `synchronize()`.
  * In `_mergeRemoteDailyLog`, set `isSynced: Value(!(keepDirty || localWinsScalars))`.
  * Throttle `_cleanupTombstones` to run at most once every 24 hours (tracked via `SharedPreferences`).
  * Combine `countUnsyncedRows` into a single SQL query instead of 11 sequential queries.
  * Guard `SyncController` state updates against unmount/user-switch (`if (!ref.mounted) return;` or generation counter).

### 3. Full-App 1-Second Rebuild Storm & Background Battery Drain (`app_shell.dart`, `focus_timer_screen.dart`, `timer_controller.dart`)
* **Bugs:**
  * `AppShell.build()` watches the entire `timerControllerProvider`, rebuilding the entire app every second while the timer runs.
  * `FocusTimerScreen.build()` watches the entire `timerControllerProvider` instead of isolating the clock and ring.
  * `Timer.periodic(1s)` keeps firing when the app is paused/backgrounded.
  * `_TickedTimerRingPainter.shouldRepaint` repaints 90 ticks every second even though `litTicks` only changes once per minute in a 90-min session.
* **Fixes:**
  * In `AppShell`, use `.select((s) => (s.hasActiveSession, s.status == TimerStatus.needsRecovery, s.recoveredElapsedMinutes))`.
  * In `FocusTimerScreen`, isolate the clock and `_TickedTimerRingPainter` inside a `Consumer` wrapped in a `RepaintBoundary`.
  * In `_TickedTimerRingPainter.shouldRepaint`, compare computed `litTicks` (int) rather than raw `double progress`. Wrap `_MiniRingPainter` in `RepaintBoundary` as well.
  * Pause `_ticker` in `TimerController` on `AppLifecycleState.paused/hidden` and restart it on `onResume` alongside `syncClockOnResume()`.
  * Add a 2-minute cooldown for `onResume` sync when `pendingCount == 0`, and on `onPause` only push if `pendingCount > 0` (skip pull).

### 4. Analytics Query Storm & Unbounded Drift Queries (`analytics_screen.dart`, `analytics_repository.dart`, `today_repository.dart`, `search_screen.dart`, `tasks_hub_screen.dart`)
* **Bugs:**
  * `AnalyticsScreen.build()` calls `loadPeriodAnalytics()` inside `FutureBuilder`, running 8 SQLite queries on every rebuild. `AnalyticsRepository` also fetches `tasks` even when `daily_stats` has cached rows.
  * `TasksHubScreen` watches full `completedTasksStreamProvider` and `upcomingTasksStreamProvider` lists just to display 4 integer counts (`O(N)` RAM).
  * `TodayScreen` uses `ListView(children: [for ...])` (building all items eagerly) and watches `overdueTasksStreamProvider` even when collapsed.
  * `watchCurrentStreak` loads all completed tasks from all time; `watchOverdueTasks` and `watchCompletedTasks` load the full `tasks` table into Dart memory without `LIMIT`.
  * `SearchScreen` runs on every keystroke without debounce, only scans the latest 200–250 rows in Dart, and has no `onTap` on results.
  * `challenges_repository.dart` has an N+1 query loop in `watchChallengesWithSummary`.
* **Fixes:**
  * Move `loadPeriodAnalytics` into a Riverpod `FutureProvider.family` (or cached State `Future`) and only query `tasks` for dates missing from `daily_stats`.
  * Add `watchHubCounts(todayDate)` returning 4 SQL `COUNT(*)` integers for `TasksHubScreen`.
  * Convert `TodayScreen` task list to `CustomScrollView` + `SliverList.builder`, and only watch overdue `COUNT(*)` until expanded.
  * Bound `watchCurrentStreak` completed tasks query to `todayDate - 90 days`; filter `watchOverdueTasks` and `watchCompletedTasks` in SQL with `LIMIT`.
  * In `SearchScreen`: add 300ms debounce, use SQL `LIKE` across full history (`LIMIT 50` per section), and wire `onTap` on every result.
  * Replace N+1 queries in `watchChallengesWithSummary` with 1 query for `offDates` + 1 `WHERE challenge_id IN (...)` query.
  * Replace `existingCount.length` for `sortOrder` in `TodayRepository.addTask` and `InboxRepository.addInboxItem` with `SELECT COALESCE(MAX(sort_order), -1) + 1`.

### 5. SQLite Indexes, WAL Safety, & Generated Code Footprint (`database.dart`, `local_backup_service.dart`, `build.yaml`)
* **Fixes:**
  * Add `PRAGMA busy_timeout = 5000;` and `PRAGMA temp_store = MEMORY;` in `beforeOpen`.
  * Add Migration v2 → v3 (with pre-migration backup) adding partial indexes `WHERE is_synced = 0` on all 11 synced tables.
  * Execute `PRAGMA wal_checkpoint(TRUNCATE);` in `LocalBackupService` before copying the `.sqlite` file, compress JSON backups with `gzip` (`.json.gz`), and keep only the latest 5 automatic backups.
  * Add `build.yaml` with `generate_manager: false` for `drift_dev` to shrink `database.g.dart` by >50% and reduce APK size.
  * Add `backups/` to `.gitignore` so personal backup JSON files are never committed.

---

## P1 — Logic, Timer, State, Midnight, & Edge-Case Bugs

### 1. Pomodoro Timer Logic (`timer_controller.dart`, `pomodoro_math.dart`, `focus_timer_screen.dart`)
* **Crash-Recovery Over-Counting:** In `saveRecoveredSession()` and `_checkRecoveryOnStartup()`, clamp `actualSec` to `state.plannedSeconds` when `mode == TimerMode.countdown && plannedSeconds > 0`.
* **Silent Session Loss on Task Switch:** When starting focus on a task from `TodayScreen` or `TasksHubScreen` while `hasActiveSession == true`, call `switchTask(...)` (saving elapsed time) or prompt for confirmation instead of overwriting `activeTimers` via `start()`.
* **Stopwatch Counted as Completed Pomodoro:** In `PomodoroMath.countCompletedPomodoros`, require `s.mode == 'countdown' && s.completed && !s.wasInterrupted`.
* **Controller Defaults & Guards:** Watch `activeUserIdProvider` in `TimerController.build()`, initialize `plannedMinutes` from `settings.pomodoroFocusMin`, add an `_isCompleting` guard in `_onCountdownCompleted`, and trigger `scheduleInactivitySync()` on completion.
* **Manual Session End Time in Future:** In `_ManualSessionDialog`, dynamically compute `startedAtLocal = DateTime.now().subtract(Duration(minutes: _minutes))` when duration changes, and add a custom date/time picker + numeric minutes input.
* **Snackbar & Discard Guard:** Replace `l10n.snackbarDesignPreviewAction` in `_handleFinishEarly` with a proper localized message; add a confirmation dialog before `discardActiveSession()`.

### 2. Tab State Preservation & Midnight Rollover (`app_shell.dart`, `today_providers.dart`, `numbered_notes_card.dart`)
* **Tab Destruction:** Replace `switch (_selectedIndex)` in `AppShell` with a lazy `IndexedStack` so switching tabs preserves scroll position, avoids re-running `_ensureInitialized` and `Analytics` queries, and prevents `NumberedNotesCard` from disposing mid-edit.
* **Safe Notes Flush:** Cache `TodayRepository` in `NumberedNotesCard` (or convert to `ConsumerStatefulWidget`) so `dispose()` never throws `StateError` on `ref.read`. Auto-prefix `1. ` when typing into an empty notes field.
* **Midnight / Cutoff Rollover:** In `AppShell.onResume` and via a timer scheduled for the next `day_cutoff_hour`, check if the logical date changed and `ref.invalidate(logicalTodayProvider)`.
* **Cutoff Fallback Consistency:** Remove `LogicalDate.formatYmd(DateTime.now())` fallbacks in `inbox_screen.dart`, `tasks_hub_screen.dart`, and `_TimerTaskPickerSheet` (use `LogicalDate.computeLogicalDate` with `dayCutoffHour`).
* **Local vs UTC DatePicker:** Convert `LogicalDate.parseYmdUtc` to local `DateTime(y, m, d)` before passing to `showDatePicker` / `showDateRangePicker`.

### 3. Challenges, Streak, & Today Repository (`challenges_repository.dart`, `today_repository.dart`, `projects_repository.dart`, `main.dart`)
* **Challenge Streak on Off Days:** In `ChallengesRepository.computeStreak`, check `log != null && log.score >= challenge.streakThreshold` **before** `offDates.contains(cursor)`.
* **Reactive Streams:** Make `watchChallengeDetail`, `watchChallengesWithSummary`, and `watchCurrentStreak` react to `challenge_logs`, `daily_logs`, and `tasks` respectively.
* **Task Rescheduling UI:** Wire `TodayRepository.rescheduleTaskDate` to a quick date picker (Today / Tomorrow / In 7 Days / Calendar) in `_TaskEditorSheet` and task menu.
* **Centralized Inactivity Sync:** Ensure *all* local mutations (delete task, carryover, time waste, off-day toggle, quick capture, resolve absence, recurring CRUD, inbox delete, project archive, settings updates) trigger `scheduleInactivitySync()` — ideally via a centralized repository write hook.
* **Soft-Deleted Deterministic Rows:** In `ensureDailyLog` and `ensureSettings`, if a deterministic-ID row exists with `deleted_at IS NOT NULL`, revive it (`deleted_at = null, is_synced = 0`) instead of silently ignoring via `insertOrIgnore`.
* **Backfill Freeze & Subtask Restore:** In `checkAndInitializeDay`, freeze auto-backfilled missed days (1–3 days). In `restoreTask`, only restore subtasks whose `deletedAt` matches the parent's `deletedAt`.
* **Project Stats & Frozen Guard:** Avoid double-counting `estimated_minutes` between parent and subtasks in `watchProjectsWithStats`. Catch `FrozenDayException` in `_ProjectDetailScreen._addToToday` and `_TimerTaskPickerSheet`.
* **Offline Startup Safety:** Wrap `Supabase.initialize(...)` in `main.dart` inside `try/catch`.
* **Focus Seconds Precision:** Store `focus_seconds` (or compute from seconds before rounding at display) so Donut Chart slices match `Total Focus`.

### 4. Stable Keys for Time Waste Reasons (`today_sheets.dart`, `focus_timer_screen.dart`, `analytics_screen.dart`)
* **Fix:** Store stable keys (`telegram`, `whatsapp`, `youtube`, `browsing`, `daydreaming`, `other`) in `time_waste_entries.reason` instead of localized display strings, and translate via `AppLocalizations` at render time (with backward-compatible fallback for existing rows).

---

## P2 — UI/UX, Accessibility, Desktop Ergonomics & Lightweight Offline Themes

### 1. Keep All 8 Themes Lightweight & 100% Offline (`design_directions.dart`, `main.dart`, `pubspec.yaml`)
* **Keep all 8 `DesignDirectionSpec` themes** (color/token structs cost ~0 KB).
* **Bundle minimal offline fonts:** Include only **2 weights (`Regular 400` + `Bold 700`)** or **1 Variable Font** per family (`IBM Plex Sans Arabic`, `Cairo`, `Tajawal`) under `assets/fonts/` (total < 1 MB), register them in `pubspec.yaml`, and set `GoogleFonts.config.allowRuntimeFetching = false` (or use `TextTheme` with local `fontFamily` directly).
* **Memoize `ThemeData`:** Cache built `ThemeData` by `(directionIndex, brightness)` so `MuhasabatApp.build()` does not rebuild themes on every state change.

### 2. CustomPaint Heatmaps (RAM & 60/120fps Scroll)
* **Files:** `lib/features/analytics/analytics_screen.dart`, `lib/features/challenges/challenge_detail_screen.dart`
* **Fix:** Replace the 182–365 nested `Builder`/`Tooltip`/`Container` widget grids in `_YearlyHeatmap` and `_ChallengeHeatmapGrid` with a single `CustomPaint` + `GestureDetector` (reducing ~700–1,000 widgets to 2 widgets). Add color legends for both.

### 3. Today Screen & Header (`today_header_card.dart`, `today_screen.dart`, `today_sheets.dart`)
* Replace the `< 340px` `Wrap` in the 4-stat bar with a 2×2 grid on narrow screens (`< 360px`) or `Row` + `FittedBox`.
* Wrap `_ProgressRing` inner text in `FittedBox` for 200% system font-scale safety.
* Remove duplicate `+ ` from `todayQuickAddHint`.
* Put `Wasted Time` and `Start Pomodoro` in a single `Row` with `Expanded` buttons.
* Disable `Close Day` and `Off Day` toggle when `isFrozen == true`.
* Shorten `todayEstimatedMinutesLabel` / `todayCustomPomodoroLabel` so they don't clip in the 2-column row.
* Do not auto-close `_TimeWasteSheet` when deleting a single entry; add custom numeric minutes input.
* Add a "Clear / Move old overdue (>7 days) to Inbox" action to prevent overdue backlog fatigue.

### 4. Focus Timer & Mini Pill (`focus_timer_screen.dart`, `mini_timer_pill.dart`)
* Remove the translucent rectangular scrim inside `_TickedTimerRingPainter` that clips the inner ticks.
* Add `-5` / `+5` stepper buttons and numeric input in `_openCustomDurationSheet`; avoid duplicating `Presets` in both center chips and bottom bar; dim/hide the bottom bar while running to reduce clutter.
* In `_TimerTaskPickerSheet`, compute pomodoro count using `t.customPomodoroMin ?? unitMin`.
* Wrap `MiniTimerWidget` clock text in `FittedBox(fit: BoxFit.scaleDown)` so `HH:MM:SS` never overflows.

### 5. Analytics, Settings, Sync Visibility, & Desktop Shortcuts
* **`analytics_screen.dart`:** Set `showSelectedIcon: false` on `SegmentedButton`; use a responsive 2-column grid for KPI cards on mobile; change `Time lost today` to a period-aware label; localize `'min'` and `'${h}h ${m}m'`; render Off Days in `_CompletionBarPainter` with a distinct non-100% style + weekday labels; make arrows/chevrons RTL-aware.
* **`settings_screen.dart`:** Add a Pomodoro Settings section (focus min, short/long break, auto-start, disable breaks) wired to `TodayRepository.updateSettings`; rename `settingsBackToDesignLab`.
* **`app_shell.dart`:**
  * Add a subtle sync status dot/button in the AppBar/Rail and surface the 5-day stale-sync warning banner directly in `AppShell` (not buried in Settings Diagnostics).
  * In `_handleGlobalKeyEvent`, ignore `Space` whenever any interactive widget (Button, Checkbox, Switch, etc.) holds focus, and refine Compact Tile condition to `maxWidth < 450 || (maxWidth < 640 && maxHeight < 420)`.
  * Wire `N` shortcut to focus the inline quick-add field on `TodayScreen`.

---

## Verification Checklist
- [ ] `flutter analyze` passes with 0 errors and 0 warnings.
- [ ] `flutter test` passes with new tests covering: guest-to-user re-login merge, sync lost-update race (`updated_at` guard), composite keyset pagination, `daily_stats` recomputation after pull, `saveRecoveredSession` countdown clamping, `countCompletedPomodoros` stopwatch exclusion, and `computeStreak` on Off Days.
- [ ] Manual check: running the timer while viewing `AnalyticsScreen` triggers 0 SQLite queries per second and 0 full-shell rebuilds; all 8 themes switch cleanly 100% offline.