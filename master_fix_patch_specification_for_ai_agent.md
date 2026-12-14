# Muhasabat Al-Nafs — Master Patch & Fix Specification for AI Coding Agent

## Instructions for AI Coding Agent
- Apply **all 23 patches below sequentially** in one pass. Do not skip or defer any patch.
- Preserve existing architecture (Flutter + Riverpod + Drift SQLite + Supabase RPCs + AR RTL / EN LTR).
- After applying all patches, run:
  1. `flutter analyze` (must pass with 0 issues).
  2. `flutter test` (all existing 86 tests + new regression tests below must pass).
- **Note on Supabase:** Patch 10 bumps `SyncEngine.supportedSchemaVersion` to `AppDatabase.currentSchemaVersion` (`5`). Remind the developer to also verify `app_metadata (key = 'sync').schema_version = 5` and RPC column support on Supabase.

---

## Patch 1: `lib/core/utils/logical_date.dart`
**Fixes:** `L1` (DST 1-day shift in `computeLogicalDate`), `L2` (unbounded loop on corrupted device clock).

### Changes
1. Replace `local.subtract(const Duration(days: 1))` with calendar-day arithmetic `DateTime(local.year, local.month, local.day - 1)` so DST transitions never shift the date by an extra day.
2. Cap `datesBetweenExclusive` at `maxBackfillSpanDays = 3650`.

```dart
abstract final class LogicalDate {
  static const int maxBackfillSpanDays = 3650;

  static String computeLogicalDate(
    DateTime localInstant,
    int dayCutoffHour,
  ) {
    final local = localInstant.isUtc ? localInstant.toLocal() : localInstant;
    final effective = local.hour < dayCutoffHour
        ? DateTime(local.year, local.month, local.day - 1)
        : DateTime(local.year, local.month, local.day);
    return formatYmd(effective);
  }

  static List<String> datesBetweenExclusive(String fromYmd, String toYmd) {
    final diff = daysBetween(fromYmd, toYmd);
    if (diff <= 1) return const [];
    final bounded = diff > maxBackfillSpanDays ? maxBackfillSpanDays : diff;
    return [
      for (var i = 1; i < bounded; i++) addDays(fromYmd, i),
    ];
  }
}
```

---

## Patch 2: `lib/core/utils/notes_helper.dart` & `lib/core/utils/notes_merge_helper.dart`
**Fixes:** `M13` (prevent splitting UTF-16 surrogate pairs / emojis when clamping to `maxNotesLength`).

### Changes
1. Add `safeClamp` to `NotesHelper`:
```dart
static String safeClamp(String text, [int maxLen = maxNotesLength]) {
  if (text.length <= maxLen) return text;
  var end = maxLen;
  if (end > 0) {
    final lastUnit = text.codeUnitAt(end - 1);
    if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF) {
      end -= 1;
    }
  }
  return text.substring(0, end);
}
```
2. Replace `substring(0, maxNotesLength)` in `NotesHelper.appendNumberedLine`, `NotesMergeHelper.merge`, and `TodayRepository.updateNotes` with `NotesHelper.safeClamp(...)`.

---

## Patch 3: `lib/core/utils/daily_capacity_math.dart`
**Fixes:** `M2` (overnight calendar events ignored), `L5` (parent `estimatedMinutes` ignored when subtasks have `0` estimate).

### Changes
1. In `mergedEventMinutes`, if `endTime != startTime` and `!eDt.isAfter(sDt)` (overnight event like `22:00 -> 02:00`), clamp `eDt` to `DateTime.utc(2000, 1, 2, 0, 0)` (end of day).
2. In `compute`, match `TaskWithSubtasks.effectiveEstimatedMinutes`:
```dart
var scheduled = 0;
var unestimated = 0;
for (final item in dayTasks) {
  if (item.effectiveCompleted) continue;
  if (item.hasSubtasks) {
    var subEstSum = 0;
    var unestimatedSubs = 0;
    for (final sub in item.subtasks) {
      if (sub.isCompleted) continue;
      if (sub.estimatedMinutes > 0) {
        subEstSum += sub.estimatedMinutes;
      } else {
        unestimatedSubs++;
      }
    }
    if (subEstSum > 0) {
      scheduled += subEstSum;
      unestimated += unestimatedSubs;
    } else if (item.task.estimatedMinutes > 0) {
      scheduled += item.task.estimatedMinutes;
    } else {
      unestimated += unestimatedSubs;
    }
  } else {
    if (item.task.estimatedMinutes > 0) {
      scheduled += item.task.estimatedMinutes;
    } else {
      unestimated++;
    }
  }
}
```

---

## Patch 4: `lib/data/local/local_backup_service.dart` & `lib/data/local/pre_migration_safety.dart`
**Fixes:** `L3` (CSV formula injection), `M12` (verify copied SQLite integrity before migration).

### Changes
1. In `LocalBackupService._csvCell`, prefix leading `=`, `+`, `-`, `@`, `\t`, `\r` with `'` before quoting.
2. In `PreMigrationSafety.ensureBackupBeforeOpen`, after `await dbFile.copy(sqliteCopyPath);`, run `PRAGMA quick_check;` on the copied file in read-only mode and throw `StateError` if result != `'ok'`.

---

## Patch 5: `lib/data/repositories/auth_repository.dart`
**Fixes:** `H5` (race condition between `onAuthStateChange` and `_migrateGuestDataToUser` causing default settings to overwrite and delete guest settings).

### Changes
In `AuthController`:
1. Add `Future<void>? _pendingMigration;`.
2. Add `_activateAuthenticatedUser(User user)` which awaits `_pendingMigration ??= _migrateGuestDataToUser(user.id)` **before** setting `state = AuthStateSnapshot(...)`.
3. Call `_activateAuthenticatedUser(user)` from `onAuthStateChange` listener, `signInWithEmail`, and `signUpWithEmail`.

---

## Patch 6: `lib/data/repositories/calendar_events_repository.dart`
**Fixes:** `M2` (missing validation on `HH:mm`, `endTime != startTime`, `endDate >= startDate`, `daysOfWeek` in `1..7`).

### Changes
Add `_validateAndNormalizeEvent` and call it at the start of both `createEvent` and `updateEvent`:
- Validate `title.trim().isNotEmpty`.
- Validate `startDate` and optional `endDate` via `LogicalDate.parseYmdUtc`, and `endDate >= startDate`.
- Validate `startTime` and `endTime` against `RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$')` and `startTime.trim() != endTime.trim()`.
- Filter `daysOfWeek` to `1..7`, deduplicate, and sort.

---

## Patch 7: `lib/data/repositories/inbox_repository.dart`
**Fixes:** `H3` (subtasks orphaned and invisible when scheduling or deleting an inbox parent task).

### Changes
1. In `softDeleteInboxItem(String id)`: update `(t.id.equals(id) | t.parentTaskId.equals(id)) & t.deletedAt.isNull()` inside `_db.transaction`.
2. In `scheduleToDate`: inside `_db.transaction`, after updating the parent row to `bucket: 'scheduled', date: targetDate, sortOrder: nextOrder`, also update all children matching `t.parentTaskId.equals(inboxItemId) & t.deletedAt.isNull()` to `bucket: 'scheduled', date: targetDate, plannedWeekStart: null, updatedAt: now, isSynced: false`.

---

## Patch 8: `lib/data/repositories/pomodoro_repository.dart`
**Fixes:** `H2` (frozen day or past manual date crashes `saveFocusSession`), `H6` (`insertOnConflictUpdate` fails to reset `isSynced = false` & `deletedAt = null` and overwrites `createdAt`), `M9` (manual session bounds).

### Changes
1. In `saveFocusSession`:
   - Only call `promoteUnscheduledTaskToToday` if `logicalDate == await _todayRepository.computeLogicalToday()`, wrapped in `try { ... } on FrozenDayException {}` so focus sessions on frozen days still save cleanly.
   - Check `existing` by `id`: if present, run `_db.update` preserving `createdAt` and explicitly setting `deletedAt: const Value(null), updatedAt: Value(now), isSynced: const Value(false)`; else `_db.into(_db.pomodoroSessions).insert(...)` with `isSynced: const Value(false)`.
2. In `addManualSession`:
   - Enforce `durationMinutes > 0 && durationMinutes <= 720`.
   - Reject `startedAtLocal.isAfter(DateTime.now().add(const Duration(minutes: 5)))`.

---

## Patch 9: `lib/data/repositories/today_repository.dart`
**Fixes:** `M3` (`CHECK` mismatch in `updateSettings`), `M8` (`ensureDailyLog` reviving with old `closedAt`), `H3` (subtask inheriting parent bucket/date/week), `H4` (reviving soft-deleted deterministic carried tasks + accurate count), `M4` (90-day streak cap), `M5` (ghost parent hiding older carryover), `M6` (`restoreTask` + `getSingleOrNull` in `carryOverSingleTask`), `L5` (`sortOrder` in `splitTaskIntoSubtasks` & `addTaskInBucket`), parent `projectId` propagation, `parent.isCompleted` sync, deterministic UUID in `saveWeeklyReview`, and freezing days in `resolveAbsence`.

### Changes
1. **`updateSettings`**: clamp `effectiveDayHours` to `(1, 24)` and `defaultTaskEstimateMin` to `(0, 180)`.
2. **`ensureDailyLog`**: when reviving `softDeleted != null`, also set `closedAt: const Value(null)`.
3. **`resolveAbsence`**: freeze each backfilled past `DailyLog` by setting `closedAt: Value(now)` if `log.closedAt == null`.
4. **Add helper `_syncParentCompletionState(String parentTaskId, DateTime now)`**: fetches active siblings; if non-empty, sets parent `isCompleted = siblings.every((s) => s.isCompleted)`, `completedAt = allDone ? now : null`, `updatedAt = now`, `isSynced = false`.
5. **Add helper `_insertOrReviveCarriedTask(...) -> Future<bool>`**:
   - Checks `tasks` by deterministic `id`.
   - If active (`deletedAt == null`), returns `false`.
   - If soft-deleted (`deletedAt != null`), revives it (`deletedAt: null`, `isCompleted: false`, `completedAt: null`, target bucket/date/week, `deferCount: source.deferCount + 1`, `updatedAt: now`, `isSynced: false`) and returns `true`.
   - Otherwise inserts and returns `true`.
   - Use this helper in `moveTaskBucketWithUndo` (frozen branch), `carryOverUnfinishedTasks`, and `carryOverSingleTask`; increment counts only when it returns `true`.
6. **`addTaskInBucket` & `addTask`**:
   - If `parentTaskId != null`, inherit `bucket`, `date`, `plannedWeekStart` from parent, compute `nextOrder` via `COALESCE(MAX(sort_order), -1) + 1`, and call `_syncParentCompletionState(parentTaskId, now)` after insert.
7. **`updateTask`**: inside `_db.transaction`, if `target.parentTaskId == null && (clearProjectId || projectId != null)`, propagate `projectId` to all active subtasks (`parentTaskId.equals(taskId)`).
8. **`softDeleteTask`**: if `existing?.parentTaskId != null`, call `_syncParentCompletionState(existing.parentTaskId!, now)` inside transaction.
9. **`restoreTask`**: if `existing.parentTaskId != null`, revive soft-deleted parent first (checking `assertDayNotFrozen` on parent date), then restore child and call `_syncParentCompletionState`.
10. **`findCarryoverCandidates`**: query `SELECT DISTINCT date FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND bucket = 'scheduled' AND date IS NOT NULL AND date < ? AND is_completed = 0 ORDER BY date DESC LIMIT 30` and return the first date where `_countUnfinishedNotCarried > 0`.
11. **`carryOverSingleTask`**: replace `.getSingle()` with `.getSingleOrNull()` for `rootTask`; return `false` if null.
12. **`splitTaskIntoSubtasks`**: compute `baseOrder = MAX(sort_order) + 1` of existing subtasks instead of starting from `0`.
13. **`watchCurrentStreak`**: remove the 90-day `lowerBoundDate` limit and loop back to the earliest log/completed-task date.
14. **`saveWeeklyReview`**: use `DeterministicUuid.forWeeklyReview(userId: userId, weekStartDate: weekStartDate)` and revive soft-deleted row if it exists.

---

## Patch 10: `lib/data/sync/sync_service.dart`
**Fixes:** Schema version mismatch (`4` vs `5`), `H1` (poison row blocks sync forever), `M1` (`updated_at` string format mismatch on push ack), false-success snackbar when timer is running.

### Changes
1. Set `static const int supportedSchemaVersion = AppDatabase.currentSchemaVersion;`.
2. Add `_applyRowWithSavepoint` using `SAVEPOINT sp_sync_row` / `RELEASE SAVEPOINT` / `ROLLBACK TO SAVEPOINT` and store failed row metadata in SharedPreferences key `sync_quarantine_$userId` (capped at 50 entries). Wrap every row in `_applyPulledRowsForTable` with `_applyRowWithSavepoint`.
3. In `_insertRemoteTask`:
   - Normalize `bucket`/`date`/`plannedWeekStart` to always satisfy the SQLite `CHECK` constraint.
   - Flatten 2-level parent conflict (`parentTaskId = null`) if `parentTaskId == id` or parent already has `parentTaskId != null`.
4. In `_insertRemoteSetting`: clamp `dailyFocusBudgetMin (30..960)`, `effectiveDayHours (1..24)`, `defaultTaskEstimateMin (0..180)`, `weeklyReviewDay (1..7)`.
5. In `_mergeRemoteDailyLog`: replace `OR` + `getSingleOrNull()` with separate `byId` and `activeByDate` (`limit(1)`) queries; delete soft-deleted conflicting `byId` if `activeByDate` exists with a different `id`.
6. In `_mergeRemoteWeeklyReview`: check both `byId` and `activeByWeek` (`limit(1)`); if `activeByWeek` has a different `id` and remote wins, delete `activeByWeek` before `_insertRemoteWeeklyReview`.
7. In `_pushViaBatchRpc` (`applied` loop): match `WHERE id = ? AND updated_at = ?` using `sentUpdatedByKey['$table::$id']` instead of raw server `item['updated_at']`.
8. Change `SyncController.syncNow` return type from `Future<void>` to `Future<bool>` (returning `true` only when a sync actually ran and succeeded).

---

## Patch 11: `lib/data/repositories/analytics_repository.dart`
**Fixes:** Midnight-crossing Gantt blocks (`startMinuteOfDay > endMinuteOfDay`) and estimation accuracy SQL ignoring parent estimate when subtasks have `0` estimate.

### Changes
1. In `loadPeriodAnalytics` (section 3b), split any focus/waste span crossing midnight into two valid blocks: `[sMin, 1440]` and `[0, eMin]`.
2. In section 3c (`estRows` SQL), use the same `CASE` expression as `ProjectsRepository`: include parent's `estimated_minutes` if it has no subtasks OR if the sum of its subtasks' `estimated_minutes` is `0`.

---

## Patch 12: `lib/core/audio/audio_service.dart`
**Fixes:** White noise not playing at all on Android (AudioFocus conflict between `audioplayers` and `audio_session`), and headphone unplug (`becomingNoisyEventStream`) not updating `WhiteNoiseState.isPlaying`.

### Changes
1. Add `Stream<void> get onExternalStop;` to `AudioService` (empty stream in `NoopAudioService`, broadcast `StreamController<void>` in `AppAudioService`).
2. In `AppAudioService._ensureInitialized()`:
   - Configure `_player.setAudioContext(...)` with `AndroidAudioFocus.none` so `audioplayers` does not steal focus from `audio_session` and trigger an immediate self-pause.
   - Configure `audio_session` with `AndroidAudioFocusGainType.gain`.
   - On `becomingNoisyEventStream`, call `stop()` and emit on `_externalStopController`.
3. In `AppAudioService.playLoop`: reset `_pausedByInterruption = false`, call `await _player.stop()` before `setReleaseMode(ReleaseMode.loop)` and `_player.play(AssetSource(subpath))`.
4. In `WhiteNoiseController.build()`: subscribe to `audioServiceProvider.onExternalStop` to set `state = state.copyWith(isPlaying: false)`.
5. In `WhiteNoiseController.selectTrack`: wrap `playLoop` in `try/catch` with `debugPrint` so asset/audio errors are visible in logs.

---

## Patch 13: `lib/features/timer/timer_controller.dart`
**Fixes:** `H2` (`FrozenDayException` in `start`), `H7` (double-start, `pause`/`resume` races, unhandled error in `_onCountdownCompleted`, double `finishAndSave`), `M10` (late completion `endedAt` drift).

### Changes
1. Add `bool _isStarting = false;` and `bool _isFinishing = false;`.
2. In `start({..., bool allowReplaceActive = false})`:
   - Guard with `if (_isStarting) return;` and `if (!allowReplaceActive && (state.status == TimerStatus.running || state.status == TimerStatus.paused)) return;`.
   - Wrap `promoteUnscheduledTaskToToday` in `try { ... } on FrozenDayException {}`.
   - Release `_isStarting = false` in `finally`.
3. In `switchTask`: pass `allowReplaceActive: true` to `start(...)`.
4. In `pause()` and `resume()`: capture `activeSessionId = state.sessionId` before `await` and re-verify `state.status` and `state.sessionId == activeSessionId` after `await`.
5. In `finishAndSave`: guard with `_isFinishing` in `try/finally`.
6. In `_onCountdownCompleted(DateTime nowUtc)`:
   - Compute `expectedEndedAt = state.startedAtUtc!.add(Duration(seconds: state.plannedSeconds + state.accumulatedPausedSec))` and use `effectiveEndedAt = expectedEndedAt.isBefore(nowUtc) ? expectedEndedAt : nowUtc`.
   - Add `catch (_)` to transition stuck running state to `TimerStatus.paused` instead of leaving it frozen at `00:00` with no ticker.

---

## Patch 14: `lib/features/timer/focus_timer_screen.dart`
**Fixes:** Cluttered timer UI, color clash on dark backgrounds, duplicate bottom buttons, wheel/label overlap, white noise disabled while running, missing subtasks in task picker, duplicate `AppLifecycleListener`, and unhandled `addManualSession` error.

### Changes
1. Remove `_lifecycleListener` (already handled in `AppShell`).
2. **Top bar:** replace separate wallpaper + `PopupMenuButton` with a single settings icon (`Icons.tune_rounded`) opening `_openTimerSettingsHubSheet(context)` (Background, White Noise, Custom Duration when idle, Manual Session, Clear Task).
3. **Presets (`25/5`, `50/10`, `90/20`):** replace bright white `ChoiceChip` with translucent glassmorphic pill containers when `hasBackdrop == true`.
4. **Primary Start/Pause button:** when `hasBackdrop == true`, use high-contrast soft white button (`Colors.white.withValues(alpha: 0.92)` with dark text `#121619`) instead of clashing dark green.
5. **Running controls:** single primary `Pause/Resume` pill button + compact secondary row below (`+5m`, `Finish & Save`, discard `X` icon).
6. **Bottom bar:** remove duplicate `Switch Task` and `42m` buttons. Keep a single clean `Row` with **2 buttons only**:
   - Mode toggle (`Countdown / Stopwatch`, disabled while active).
   - `White Noise` (**always enabled even while timer is running**).
7. **Wheel overlap:** wrap `_IdleMinuteWheel` `ShaderMask` in `ClipRect`, use `itemExtent: 46`, `maxHeight: (ringSize * 0.36).clamp(58.0, 96.0)`, and increase gap above `phaseLabel` to `SizedBox(height: 10)`.
8. **Subtasks in `_TimerTaskPickerSheet`:** flatten `incomplete` tasks to include incomplete subtasks indented (`start: 32`) so users can start Pomodoro directly on any subtask.
9. Wrap `addManualSession` in `_openManualSessionDialog` with `try/catch` showing a SnackBar on error.

---

## Patch 15: `lib/features/today/today_screen.dart`
**Fixes:** Running/editing subtasks directly, account-switch initialization key, `Ctrl+Enter` on frozen day, unhandled `FrozenDayException` in Undo actions, empty `PopupMenuButton` on frozen completed tasks, `effectiveEstimatedMinutes` display, and refreshing carryover banner.

### Changes
1. Change `_initializedDate` to `_initializedKey = '$userId|$todayDate'` (reset to `null` in `catch`).
2. Guard `Ctrl+Enter` shortcut with `if (!isFrozen)`.
3. Set `Focus(autofocus: false)` inside `CallbackShortcuts` to avoid stealing focus from text fields.
4. Wrap Undo callbacks in `_handleToggleTask` and `_handleDeleteTask` with `try/on FrozenDayException`, and call `scheduleInactivitySync()` in `_handleToggleTask`'s Undo.
5. Wrap `reopenDay` in `_handleReopenDay` with `try/on StateError`.
6. Call `await _refreshCarryover(todayDate)` at the end of `_handleCarryoverToToday` and `_handleMoveOldOverdueToInbox`.
7. In `_TaskItemCard`:
   - Use `final est = item.effectiveEstimatedMinutes;`.
   - Hide `PopupMenuButton` when `isFrozen && completed`.
   - On each subtask row: allow tapping title to call `onEditTask(sub)` (when `!isFrozen`) and add a `play_circle_outline_rounded` button calling `onStartFocus(sub)` when `!sub.isCompleted`.

---

## Patch 16: `lib/features/planning/planning_screen.dart` & `lib/features/goals/goals_screen.dart`
**Fixes:** Inability to edit tasks, add subtasks, or run Pomodoro on subtasks from Planning; week navigation desync.

### Changes
1. In `PlanningScreen`:
   - On `onPrevWeek` / `onNextWeek`, also update `_selectedDate = LogicalDate.addDays(currentWeekStart, _weekOffset * 7)`.
   - Bind `thisWeekAsync` to `viewedWeekStart` instead of `currentWeekStart`.
2. In `_PlanningTaskTile`:
   - Add `editTask(TaskItem)`, `addSubtask(TaskItem parent)`, and `startFocus(TaskItem)`.
   - Wrap parent title in `InkWell(onTap: () => editTask(task))`.
   - Replace single delete icon with `PopupMenuButton` (`edit`, `subtask`, `move`, `delete`).
   - On each subtask row: tap title to `editTask(sub)`, add `play_circle_outline_rounded` button to `startFocus(sub)`, and `close_rounded` to `softDelete(sub.id)`.
3. In `GoalsScreen` (`ProjectDetailScreen`): add `play_circle_outline_rounded` button on each incomplete subtask row to start Pomodoro directly.

---

## Patch 17: `lib/features/planning/widgets/visual_calendar_grid.dart` & `lib/features/events/events_screen.dart`
**Fixes:** `23:00 -> 23:00` zero-duration event bug, pre-`06:00` events squashed onto `06:00`, and missing `endTime > startTime` check in `EventsScreen`.

### Changes
1. In `VisualCalendarGrid`:
   - On slot tap for hour `h`, compute `endStr = h >= 23 ? '23:59' : '${(h + 1).toString().padLeft(2, '0')}:00'`.
   - Skip rendering events where `eMin <= gridMinStart`.
2. In `EventsScreen` (`_EventEditorDialog`): prevent saving when `endTime == startTime` (or `endMins <= startMins` if same-day).

---

## Patch 18: `lib/features/today/widgets/today_sheets.dart`
**Fixes:** Editing an unscheduled task (`this_week`/`someday`) from Search forcefully rescheduling it to Today.

### Changes
In `_TaskEditorSheetState`:
1. Change `late String _targetDate;` to `String? _targetDate;` and initialize `_targetDate = widget.task.date;`.
2. Display `_targetDate ?? '—'` in the reschedule label and pass `todayYmd` as fallback to `_pickDate(todayYmd)`.

---

## Patch 19: `lib/features/today/widgets/numbered_notes_card.dart`
**Fixes:** Stale `TodayRepository` after login writing to guest account on `dispose()`, and losing unsaved notes on logical day rollover.

### Changes
1. In `build()`, add `ref.listen<TodayRepository>(todayRepositoryProvider, (_, next) => _cachedTodayRepo = next);`.
2. In `didUpdateWidget()`, if `oldWidget.logicalDate != widget.logicalDate` and `(_isDirty || _controller.text != _lastSavedText)`, flush pending text to `oldWidget.logicalDate` before resetting the controller.

---

## Patch 20: `lib/features/today/widgets/evening_closure_wizard.dart` & `lib/features/today/widgets/weekly_review_sheet.dart`
**Fixes:** Expired challenges shown in wizard, missing sync/max-3 snackbar on tomorrow top-priority star, unhandled `FrozenDayException` & missing sync in `WeeklyReviewSheet`.

### Changes
1. In `EveningClosureWizard` (`_Step2ScoresAndChallenges`): filter `activeChallenges` by `todayDate >= startDate && todayDate <= endDate`.
2. In `_Step3PrepareTomorrow`: check `bool ok = await setTaskTopPriority(...)`, show `todayTopPriorityMaxSnackbar` if `!ok`, and call `scheduleInactivitySync()`.
3. In `WeeklyReviewSheet`: wrap all 4 leftover `ActionChip` callbacks in `_runLeftoverAction` with `try/on FrozenDayException` + `scheduleInactivitySync()`.

---

## Patch 21: `lib/features/settings/settings_screen.dart` & `lib/features/shell/app_shell.dart`
**Fixes:** False sync success snackbar when timer is running, `defaultTaskEstimateMin` missing `0` option, DB size fallback path, duplicate `FocusTimerScreen` on `F` key.

### Changes
1. In `SettingsScreen`:
   - Check `final didSync = await ref.read(syncControllerProvider.notifier).syncNow();` and show `syncSuccessSnackbar` only if `didSync == true`.
   - Include `0` in `defaultEstChoices = [0, 15, 25, 30, 45, 60, 90]` (displaying `'—'` for `0`).
   - In `_readDbSizeFormatted`, also check `getApplicationSupportDirectory()`.
2. In `AppShell._handleGlobalKeyEvent`: for `LogicalKeyboardKey.keyF`, only call `_openFocusTimer()` if `ModalRoute.of(context)?.isCurrent == true`.

---

## Patch 22: `lib/features/shared/quick_add_sheet.dart`
**Fixes:** `M3` (`defaultTaskEstimateMin` never applied), keyboard animation lag.

### Changes
1. Seed `_estimateCtrl.text` once from `settings.defaultTaskEstimateMin` when `> 0`.
2. Apply Patch 23 keyboard optimization below.

---

## Patch 23: Keyboard Lag Elimination (`lib/features/shared/keyboard_spacer.dart`, `quick_add_sheet.dart`, `evening_closure_wizard.dart`, `weekly_review_sheet.dart`)
**Fixes:** Frame drops when opening keyboard inside bottom sheets.

### Changes
1. Create `lib/features/shared/keyboard_spacer.dart`:
```dart
import 'package:material_ui/material_ui.dart';

class KeyboardInsetSpacer extends StatelessWidget {
  const KeyboardInsetSpacer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: MediaQuery.viewInsetsOf(context).bottom);
  }
}
```
2. In `quick_add_sheet.dart`, `evening_closure_wizard.dart`, and `weekly_review_sheet.dart`:
   - Remove `final bottomInset = MediaQuery.viewInsetsOf(context).bottom;` from `build()`.
   - Use constant `EdgeInsets.all(tokens.pagePadding)` and place `const KeyboardInsetSpacer()` as the last child of the `Column`.
3. In `quick_add_sheet.dart`: set `autofocus: false` on `_titleCtrl`, attach a `FocusNode _titleFocus`, and call `Future.delayed(const Duration(milliseconds: 140), () { if (mounted) _titleFocus.requestFocus(); });` in `initState()`.

---

## Mandatory Regression Tests to Add (`test/regression_audit_test.dart`)
After applying all 23 patches, add and run tests covering:
1. **`H1` Poison Row Isolation:** Pull batch with 1 valid task + 1 invalid 2-level subtask -> valid task is applied, 2-level task is flattened or quarantined, cursor advances.
2. **`H2` Frozen Day + Timer:** Freeze today -> start timer on an `inbox` task & save manual session for yesterday -> no unhandled `FrozenDayException`, session saved cleanly.
3. **`H3` Inbox Subtasks:** Create inbox parent with 2 subtasks -> `scheduleToDate` -> parent and both subtasks have `bucket == 'scheduled'` and `date == targetDate`.
4. **`H4` Carry-Over Revival:** Carry over task from frozen day -> `undoTaskMove` (soft delete) -> carry over again -> returns active row and count `1`.
5. **`H6` Session Re-save Sync Flag:** Save focus session, mark `isSynced = true` -> re-save with same `sessionId` -> `isSynced` becomes `false` and `createdAt` is preserved.
6. **`H7` Timer Double-Start Guard:** Call `start()` twice concurrently -> only 1 `sessionId` is created.
7. **`M1` Push Ack Format:** Mock server returning `+00:00` timestamp format -> row still marked `isSynced = true` via `sentUpdatedByKey`.
8. **`M3` Settings `CHECK` Bounds:** `updateSettings(defaultTaskEstimateMin: 240)` and `0` -> clamps safely to `0..180` without SQLite error.
9. **`M4` Streak > 90 Days:** Seed 100 consecutive days -> `watchCurrentStreak` emits `100`.
10. **Parent/Subtask Sync:** Delete last incomplete subtask -> `parent.isCompleted == true`; update parent `projectId` -> subtasks inherit new `projectId`.