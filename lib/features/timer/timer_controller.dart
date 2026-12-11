import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/pomodoro_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';

enum TimerMode { countdown, stopwatch }

enum TimerStatus { idle, running, paused, finished, needsRecovery }

class TimerPreset {
  const TimerPreset({
    required this.focusMin,
    required this.breakMin,
  });

  final int focusMin;
  final int breakMin;

  String get label => '$focusMin/$breakMin';
}

const List<TimerPreset> kDefaultTimerPresets = [
  TimerPreset(focusMin: 25, breakMin: 5),
  TimerPreset(focusMin: 50, breakMin: 10),
  TimerPreset(focusMin: 90, breakMin: 20),
];

class TimerState {
  const TimerState({
    required this.status,
    required this.mode,
    required this.plannedMinutes,
    required this.elapsedSeconds,
    required this.accumulatedPausedSec,
    this.sessionId,
    this.logicalDate,
    this.taskId,
    this.taskTitle,
    this.projectId,
    this.startedAtUtc,
    this.pausedAtUtc,
    this.recoveredElapsedMinutes = 0,
  });

  final TimerStatus status;
  final TimerMode mode;
  final int plannedMinutes;
  final int elapsedSeconds;
  final int accumulatedPausedSec;
  final String? sessionId;
  final String? logicalDate;
  final String? taskId;
  final String? taskTitle;
  final String? projectId;
  final DateTime? startedAtUtc;
  final DateTime? pausedAtUtc;
  final int recoveredElapsedMinutes;

  bool get hasActiveSession =>
      status == TimerStatus.running ||
      status == TimerStatus.paused ||
      status == TimerStatus.finished;

  int get plannedSeconds => plannedMinutes * 60;

  int get displaySeconds {
    if (mode == TimerMode.stopwatch) {
      return elapsedSeconds;
    }
    if (!hasActiveSession && status != TimerStatus.needsRecovery) {
      return plannedSeconds;
    }
    return PomodoroMath.remainingSeconds(
      plannedDurationSec: plannedSeconds,
      elapsedSec: elapsedSeconds,
    );
  }

  double get progress {
    if (mode == TimerMode.stopwatch || plannedSeconds <= 0) {
      return (elapsedSeconds % 3600) / 3600.0;
    }
    if (!hasActiveSession) return 0.0;
    return (elapsedSeconds / plannedSeconds).clamp(0.0, 1.0);
  }

  TimerState copyWith({
    TimerStatus? status,
    TimerMode? mode,
    int? plannedMinutes,
    int? elapsedSeconds,
    int? accumulatedPausedSec,
    String? sessionId,
    bool clearSessionId = false,
    String? logicalDate,
    bool clearLogicalDate = false,
    String? taskId,
    bool clearTaskId = false,
    String? taskTitle,
    bool clearTaskTitle = false,
    String? projectId,
    bool clearProjectId = false,
    DateTime? startedAtUtc,
    bool clearStartedAtUtc = false,
    DateTime? pausedAtUtc,
    bool clearPausedAtUtc = false,
    int? recoveredElapsedMinutes,
  }) {
    return TimerState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      accumulatedPausedSec: accumulatedPausedSec ?? this.accumulatedPausedSec,
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      logicalDate: clearLogicalDate ? null : (logicalDate ?? this.logicalDate),
      taskId: clearTaskId ? null : (taskId ?? this.taskId),
      taskTitle: clearTaskTitle ? null : (taskTitle ?? this.taskTitle),
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      startedAtUtc:
          clearStartedAtUtc ? null : (startedAtUtc ?? this.startedAtUtc),
      pausedAtUtc: clearPausedAtUtc ? null : (pausedAtUtc ?? this.pausedAtUtc),
      recoveredElapsedMinutes:
          recoveredElapsedMinutes ?? this.recoveredElapsedMinutes,
    );
  }

  static const initial = TimerState(
    status: TimerStatus.idle,
    mode: TimerMode.countdown,
    plannedMinutes: 25,
    elapsedSeconds: 0,
    accumulatedPausedSec: 0,
  );
}

class TimerController extends Notifier<TimerState> {
  Timer? _ticker;
  DateTime Function() _nowProvider = UtcTime.now;
  bool _isCompleting = false;
  bool _userCustomizedDuration = false;

  void overrideClockForTesting(DateTime Function() provider) {
    _nowProvider = provider;
  }

  @override
  TimerState build() {
    ref.watch(activeUserIdProvider);
    ref.onDispose(() {
      _ticker?.cancel();
    });
    _isCompleting = false;
    _userCustomizedDuration = false;
    unawaited(_initializeOnStartup());
    return TimerState.initial;
  }

  Future<void> _initializeOnStartup() async {
    await _loadDefaultFocusMinutes();
    await _checkRecoveryOnStartup();
  }

  Future<void> _loadDefaultFocusMinutes() async {
    try {
      final settings = await ref.read(todayRepositoryProvider).ensureSettings();
      if (state.status == TimerStatus.idle && !_userCustomizedDuration) {
        state = state.copyWith(
          plannedMinutes: settings.pomodoroFocusMin.clamp(1, 180),
        );
      }
    } catch (_) {
      // Ignore if DB disposed in fast tests.
    }
  }

  Future<void> _checkRecoveryOnStartup() async {
    final repo = ref.read(pomodoroRepositoryProvider);
    final saved = await repo.loadActiveTimer();
    if (saved == null) return;

    final nowUtc = _nowProvider().toUtc();
    final rawElapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: saved.startedAt,
      pausedAtUtc: saved.pausedAt,
      accumulatedPausedSec: saved.accumulatedPausedSec,
      nowUtc: nowUtc,
    );
    final mode = saved.mode == 'stopwatch'
        ? TimerMode.stopwatch
        : TimerMode.countdown;
    final plannedMin = saved.plannedDurationSec > 0
        ? (saved.plannedDurationSec / 60).round().clamp(1, 180)
        : 25;
    final plannedSec = mode == TimerMode.countdown ? plannedMin * 60 : 0;

    // Clamp countdown recovery elapsed seconds to planned duration.
    final clampedElapsed = (mode == TimerMode.countdown && plannedSec > 0)
        ? rawElapsed.clamp(0, plannedSec)
        : rawElapsed;

    String? taskTitle;
    if (saved.taskId != null) {
      final task =
          await ref.read(todayRepositoryProvider).getTaskById(saved.taskId!);
      taskTitle = task?.title;
    }

    state = TimerState(
      status: TimerStatus.needsRecovery,
      mode: mode,
      plannedMinutes: plannedMin,
      elapsedSeconds: clampedElapsed,
      accumulatedPausedSec: saved.accumulatedPausedSec,
      sessionId: saved.sessionId,
      logicalDate: saved.logicalDate,
      taskId: saved.taskId,
      taskTitle: taskTitle,
      projectId: saved.projectId,
      startedAtUtc: saved.startedAt.toUtc(),
      pausedAtUtc: saved.pausedAt?.toUtc(),
      recoveredElapsedMinutes:
          (clampedElapsed / 60).round().clamp(1, mode == TimerMode.countdown ? plannedMin : 999),
    );
  }

  void setMode(TimerMode mode) {
    if (state.hasActiveSession) return;
    state = state.copyWith(mode: mode);
  }

  void setPlannedMinutes(int minutes) {
    if (state.hasActiveSession) return;
    _userCustomizedDuration = true;
    state = state.copyWith(plannedMinutes: minutes.clamp(1, 180));
  }

  void selectTaskForIdle({
    String? taskId,
    String? taskTitle,
    String? projectId,
    int? customPomodoroMin,
  }) {
    if (state.hasActiveSession) return;
    if (customPomodoroMin != null) {
      _userCustomizedDuration = true;
    }
    state = state.copyWith(
      taskId: taskId,
      clearTaskId: taskId == null,
      taskTitle: taskTitle,
      clearTaskTitle: taskTitle == null,
      projectId: projectId,
      clearProjectId: projectId == null,
      plannedMinutes: customPomodoroMin?.clamp(1, 180) ?? state.plannedMinutes,
    );
  }

  /// Starts focus on a task if idle, or switches cleanly if a session is active.
  Future<void> startOrSwitchTask({
    required String? taskId,
    required String? taskTitle,
    required String? projectId,
    int? customPomodoroMin,
  }) async {
    if (state.status == TimerStatus.finished) {
      dismissFinished();
    }
    if (state.hasActiveSession) {
      if (state.taskId == taskId) return;
      await switchTask(
        newTaskId: taskId,
        newTaskTitle: taskTitle,
        newProjectId: projectId,
      );
      return;
    }
    await start(
      taskId: taskId,
      taskTitle: taskTitle,
      projectId: projectId,
      plannedMinutes: customPomodoroMin,
    );
  }

  Future<void> start({
    String? taskId,
    String? taskTitle,
    String? projectId,
    TimerMode? mode,
    int? plannedMinutes,
  }) async {
    final todayRepo = ref.read(todayRepositoryProvider);
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    final settings = await todayRepo.ensureSettings();

    final nowUtc = _nowProvider().toUtc();
    final logicalDate = LogicalDate.computeLogicalDate(
      nowUtc.toLocal(),
      settings.dayCutoffHour,
    );

    final resolvedMode = mode ?? state.mode;
    final defaultFocusMin = _userCustomizedDuration
        ? state.plannedMinutes
        : settings.pomodoroFocusMin;
    final resolvedMinutes =
        (plannedMinutes ?? defaultFocusMin).clamp(1, 180);
    final plannedSec =
        resolvedMode == TimerMode.countdown ? resolvedMinutes * 60 : 0;
    final resolvedTaskId = taskId ?? state.taskId;
    final resolvedTaskTitle = taskTitle ?? state.taskTitle;
    final resolvedProjectId = projectId ?? state.projectId;
    final sessionId = DeterministicUuid.v4();

    // Persist active_timer ONLY on start (no 1-second writes, zero Supabase calls).
    await pomRepo.upsertActiveTimer(
      sessionId: sessionId,
      logicalDate: logicalDate,
      taskId: resolvedTaskId,
      projectId: resolvedProjectId,
      mode: resolvedMode.name,
      plannedDurationSec: plannedSec,
      startedAtUtc: nowUtc,
      pausedAtUtc: null,
      accumulatedPausedSec: 0,
    );

    state = TimerState(
      status: TimerStatus.running,
      mode: resolvedMode,
      plannedMinutes: resolvedMinutes,
      elapsedSeconds: 0,
      accumulatedPausedSec: 0,
      sessionId: sessionId,
      logicalDate: logicalDate,
      taskId: resolvedTaskId,
      taskTitle: resolvedTaskTitle,
      projectId: resolvedProjectId,
      startedAtUtc: nowUtc,
      pausedAtUtc: null,
    );

    _startTicker();
  }

  Future<void> pause() async {
    if (state.status != TimerStatus.running || state.startedAtUtc == null) {
      return;
    }
    _ticker?.cancel();
    final nowUtc = _nowProvider().toUtc();
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: null,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );

    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: state.sessionId!,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          plannedDurationSec:
              state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: nowUtc,
          accumulatedPausedSec: state.accumulatedPausedSec,
        );

    state = state.copyWith(
      status: TimerStatus.paused,
      pausedAtUtc: nowUtc,
      elapsedSeconds: elapsed,
    );
  }

  Future<void> resume() async {
    if (state.status != TimerStatus.paused ||
        state.startedAtUtc == null ||
        state.pausedAtUtc == null) {
      return;
    }
    final nowUtc = _nowProvider().toUtc();
    final pausedDelta = nowUtc.difference(state.pausedAtUtc!).inSeconds;
    final newAccumulated =
        state.accumulatedPausedSec + (pausedDelta > 0 ? pausedDelta : 0);

    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: state.sessionId!,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          plannedDurationSec:
              state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: null,
          accumulatedPausedSec: newAccumulated,
        );

    state = state.copyWith(
      status: TimerStatus.running,
      clearPausedAtUtc: true,
      accumulatedPausedSec: newAccumulated,
    );

    _startTicker();
  }

  /// Pauses the 1-second UI ticker when the app moves to the background so
  /// battery is never drained by hidden ticks. UTC timestamps remain intact.
  void pauseTickerOnBackground() {
    _ticker?.cancel();
    _ticker = null;
  }

  /// Recalculates elapsed time from UTC timestamps (e.g. after screen off / sleep)
  /// and restarts the foreground ticker if the session is still running.
  void syncClockOnResume() {
    if (state.status != TimerStatus.running || state.startedAtUtc == null) {
      return;
    }
    final nowUtc = _nowProvider().toUtc();
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: state.pausedAtUtc,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );
    if (state.mode == TimerMode.countdown && elapsed >= state.plannedSeconds) {
      unawaited(_onCountdownCompleted(nowUtc));
    } else {
      state = state.copyWith(elapsedSeconds: elapsed);
      _startTicker();
    }
  }

  /// Switches the active task mid-session by splitting into two consecutive
  /// sessions: saves the elapsed segment on the previous task, then starts a
  /// fresh consecutive session on the new task.
  Future<void> switchTask({
    required String? newTaskId,
    required String? newTaskTitle,
    required String? newProjectId,
  }) async {
    if (!state.hasActiveSession || state.startedAtUtc == null) {
      selectTaskForIdle(
        taskId: newTaskId,
        taskTitle: newTaskTitle,
        projectId: newProjectId,
      );
      return;
    }

    _ticker?.cancel();
    final nowUtc = _nowProvider().toUtc();
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: state.pausedAtUtc,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );

    // Save first segment if at least 1 second elapsed.
    if (elapsed > 0) {
      await pomRepo.saveFocusSession(
        sessionId: state.sessionId,
        logicalDate: state.logicalDate!,
        startedAtUtc: state.startedAtUtc!,
        endedAtUtc: nowUtc,
        mode: state.mode.name,
        plannedDurationSec:
            state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
        actualDurationSec: elapsed,
        completed: false,
        wasInterrupted: true,
        isManual: false,
        taskId: state.taskId,
        projectId: state.projectId,
      );
    }

    // Start second consecutive segment with remaining planned time (or full if <60s).
    final remainingMin = state.mode == TimerMode.countdown
        ? ((state.plannedSeconds - elapsed) / 60).ceil().clamp(1, 180)
        : state.plannedMinutes;

    await start(
      taskId: newTaskId,
      taskTitle: newTaskTitle,
      projectId: newProjectId,
      mode: state.mode,
      plannedMinutes: remainingMin,
    );
  }

  /// Completes a stopwatch session or finishes an interrupted countdown early.
  Future<void> finishAndSave({required bool wasInterrupted}) async {
    if (!state.hasActiveSession || state.startedAtUtc == null) return;
    _ticker?.cancel();

    final nowUtc = _nowProvider().toUtc();
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: state.pausedAtUtc,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );

    final effectiveSec = state.mode == TimerMode.countdown && !wasInterrupted
        ? state.plannedSeconds
        : elapsed;

    await pomRepo.saveFocusSession(
      sessionId: state.sessionId,
      logicalDate: state.logicalDate!,
      startedAtUtc: state.startedAtUtc!,
      endedAtUtc: nowUtc,
      mode: state.mode.name,
      plannedDurationSec:
          state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
      actualDurationSec: effectiveSec,
      completed: state.mode == TimerMode.countdown && !wasInterrupted,
      wasInterrupted: wasInterrupted,
      isManual: false,
      taskId: state.taskId,
      projectId: state.projectId,
    );

    await pomRepo.clearActiveTimer();
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.plannedMinutes,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  Future<void> discardActiveSession() async {
    _ticker?.cancel();
    await ref.read(pomodoroRepositoryProvider).clearActiveTimer();
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.plannedMinutes,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  void dismissFinished() {
    if (state.status != TimerStatus.finished) return;
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.plannedMinutes,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  /// Saves a crash-recovered session from `active_timer`.
  /// In countdown mode, clamps actual focus duration to `plannedSeconds`.
  Future<void> saveRecoveredSession({int? overrideMinutes}) async {
    if (state.status != TimerStatus.needsRecovery ||
        state.startedAtUtc == null) {
      return;
    }
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    var actualSec = overrideMinutes != null
        ? overrideMinutes.clamp(1, 720) * 60
        : (state.elapsedSeconds > 0 ? state.elapsedSeconds : 60);

    if (state.mode == TimerMode.countdown && state.plannedSeconds > 0) {
      actualSec = actualSec.clamp(0, state.plannedSeconds);
    }

    final endedAt = state.startedAtUtc!.add(Duration(seconds: actualSec));
    final isFullCountdown = state.mode == TimerMode.countdown &&
        state.plannedSeconds > 0 &&
        actualSec >= state.plannedSeconds;

    await pomRepo.saveFocusSession(
      sessionId: state.sessionId,
      logicalDate: state.logicalDate!,
      startedAtUtc: state.startedAtUtc!,
      endedAtUtc: endedAt,
      mode: state.mode.name,
      plannedDurationSec:
          state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
      actualDurationSec: actualSec,
      completed: isFullCountdown,
      wasInterrupted: !isFullCountdown && state.mode == TimerMode.countdown,
      isManual: false,
      taskId: state.taskId,
      projectId: state.projectId,
    );
    await pomRepo.clearActiveTimer();
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.plannedMinutes,
    );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      syncClockOnResume();
    });
  }

  Future<void> _onCountdownCompleted(DateTime nowUtc) async {
    if (_isCompleting ||
        state.status != TimerStatus.running ||
        state.startedAtUtc == null) {
      return;
    }
    _isCompleting = true;
    _ticker?.cancel();
    try {
      final pomRepo = ref.read(pomodoroRepositoryProvider);
      await pomRepo.saveFocusSession(
        sessionId: state.sessionId,
        logicalDate: state.logicalDate!,
        startedAtUtc: state.startedAtUtc!,
        endedAtUtc: nowUtc,
        mode: TimerMode.countdown.name,
        plannedDurationSec: state.plannedSeconds,
        actualDurationSec: state.plannedSeconds,
        completed: true,
        wasInterrupted: false,
        isManual: false,
        taskId: state.taskId,
        projectId: state.projectId,
      );
      await pomRepo.clearActiveTimer();
      state = state.copyWith(
        status: TimerStatus.finished,
        elapsedSeconds: state.plannedSeconds,
        clearPausedAtUtc: true,
      );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } finally {
      _isCompleting = false;
    }
  }
}

final timerControllerProvider =
    NotifierProvider<TimerController, TimerState>(TimerController.new);
