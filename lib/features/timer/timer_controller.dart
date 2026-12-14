import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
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

enum TimerSessionPhase { focus, shortBreak, longBreak }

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
    this.phase = TimerSessionPhase.focus,
    this.completedFocusCountInCycle = 0,
    this.nextSuggestedBreakMin,
    this.nextBreakIsLong = false,
    this.endingSoonTick = 0,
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
  final TimerSessionPhase phase;
  final int completedFocusCountInCycle;
  final int? nextSuggestedBreakMin;
  final bool nextBreakIsLong;
  final int endingSoonTick;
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
    TimerSessionPhase? phase,
    int? completedFocusCountInCycle,
    int? nextSuggestedBreakMin,
    bool clearNextSuggestedBreakMin = false,
    bool? nextBreakIsLong,
    int? endingSoonTick,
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
      phase: phase ?? this.phase,
      completedFocusCountInCycle:
          completedFocusCountInCycle ?? this.completedFocusCountInCycle,
      nextSuggestedBreakMin: clearNextSuggestedBreakMin
          ? null
          : (nextSuggestedBreakMin ?? this.nextSuggestedBreakMin),
      nextBreakIsLong: nextBreakIsLong ?? this.nextBreakIsLong,
      endingSoonTick: endingSoonTick ?? this.endingSoonTick,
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
  static const int maxStopwatchRecoverySec = 4 * 3600;

  Timer? _ticker;
  DateTime Function() _nowProvider = UtcTime.now;
  bool _isCompleting = false;
  bool _isStarting = false;
  bool _isFinishing = false;
  bool _userCustomizedDuration = false;
  bool _endingSoonFiredForSession = false;
  int _cachedFocusMin = 25;
  int _cachedEndingSoonAlertMin = 0;
  int _generation = 0;
  Completer<void> _readyCompleter = Completer<void>()..complete();

  /// Completes once initial settings load & crash-recovery check finish for
  /// the current user generation.
  Future<void> get ready => _readyCompleter.future;

  void overrideClockForTesting(DateTime Function() provider) {
    _nowProvider = provider;
  }

  @override
  TimerState build() {
    ref.watch(activeUserIdProvider);
    ref.onDispose(() {
      _generation++;
      _ticker?.cancel();
      if (!_readyCompleter.isCompleted) {
        _readyCompleter.complete();
      }
    });
    _generation++;
    final gen = _generation;
    _readyCompleter = Completer<void>();
    _isCompleting = false;
    _userCustomizedDuration = false;
    _endingSoonFiredForSession = false;
    unawaited(_initializeOnStartup(gen));
    return TimerState.initial;
  }

  Future<void> _initializeOnStartup(int gen) async {
    try {
      await _loadDefaultFocusMinutes(gen);
      if (!ref.mounted || gen != _generation) return;
      await _checkRecoveryOnStartup(gen);
    } finally {
      if (!_readyCompleter.isCompleted) {
        _readyCompleter.complete();
      }
    }
  }

  Future<void> _loadDefaultFocusMinutes([int? expectedGen]) async {
    final gen = expectedGen ?? _generation;
    try {
      final settings = await ref.read(todayRepositoryProvider).ensureSettings();
      if (!ref.mounted || gen != _generation) return;
      _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
      _cachedEndingSoonAlertMin = settings.endingSoonAlertMin.clamp(0, 15);
      if (state.status == TimerStatus.idle && !_userCustomizedDuration) {
        state = state.copyWith(
          plannedMinutes: _cachedFocusMin,
        );
      }
    } catch (_) {
      // Ignore if DB disposed in fast tests.
    }
  }

  /// Syncs cached focus duration when user updates Pomodoro defaults in Settings.
  Future<void> refreshDefaultsFromSettings() => _loadDefaultFocusMinutes();

  Future<void> _checkRecoveryOnStartup(int gen) async {
    final repo = ref.read(pomodoroRepositoryProvider);
    final saved = await repo.loadActiveTimer();
    if (!ref.mounted || gen != _generation || saved == null) return;
    if (state.hasActiveSession) return;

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
    final recoveredPhase = TimerSessionPhase.values.firstWhere(
      (e) => e.name == saved.phase,
      orElse: () => TimerSessionPhase.focus,
    );
    final plannedMin = saved.plannedDurationSec > 0
        ? (saved.plannedDurationSec / 60).round().clamp(1, 180)
        : 25;
    final plannedSec = mode == TimerMode.countdown ? plannedMin * 60 : 0;

    // Clamp countdown to planned duration and cap stopwatch recovery at 4 hours.
    final clampedElapsed = (mode == TimerMode.countdown && plannedSec > 0)
        ? rawElapsed.clamp(0, plannedSec)
        : rawElapsed.clamp(0, maxStopwatchRecoverySec);

    String? taskTitle;
    if (saved.taskId != null) {
      final task =
          await ref.read(todayRepositoryProvider).getTaskById(saved.taskId!);
      if (!ref.mounted || gen != _generation) return;
      taskTitle = task?.title;
    }

    state = TimerState(
      status: TimerStatus.needsRecovery,
      mode: mode,
      plannedMinutes: plannedMin,
      elapsedSeconds: clampedElapsed,
      accumulatedPausedSec: saved.accumulatedPausedSec,
      phase: recoveredPhase,
      sessionId: saved.sessionId,
      logicalDate: saved.logicalDate,
      taskId: saved.taskId,
      taskTitle: taskTitle,
      projectId: saved.projectId,
      startedAtUtc: saved.startedAt.toUtc(),
      pausedAtUtc: saved.pausedAt?.toUtc(),
      recoveredElapsedMinutes: (clampedElapsed / 60).round().clamp(
            1,
            mode == TimerMode.countdown
                ? plannedMin
                : (maxStopwatchRecoverySec ~/ 60),
          ),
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

  /// Starts focus on a task if idle, or returns `false` if another session is
  /// currently active (`running`/`paused`) so the user must stop it first.
  /// Returns `true` if focus was started or the active session is already on [taskId].
  Future<bool> startOrSwitchTask({
    required String? taskId,
    required String? taskTitle,
    required String? projectId,
    int? customPomodoroMin,
  }) async {
    if (state.status == TimerStatus.finished) {
      dismissFinished();
    }
    if (state.status == TimerStatus.running ||
        state.status == TimerStatus.paused) {
      return state.taskId == taskId;
    }
    await start(
      taskId: taskId,
      taskTitle: taskTitle,
      projectId: projectId,
      plannedMinutes: customPomodoroMin,
    );
    return true;
  }

  Future<void> start({
    String? taskId,
    String? taskTitle,
    String? projectId,
    TimerMode? mode,
    int? plannedMinutes,
    TimerSessionPhase phase = TimerSessionPhase.focus,
    bool allowReplaceActive = false,
  }) async {
    await _readyCompleter.future;
    if (_isStarting) return;
    if (!allowReplaceActive &&
        (state.status == TimerStatus.running ||
            state.status == TimerStatus.paused)) {
      return;
    }
    _isStarting = true;
    try {
      final gen = _generation;
      if (!ref.mounted) return;
      final todayRepo = ref.read(todayRepositoryProvider);
      final pomRepo = ref.read(pomodoroRepositoryProvider);
      final settings = await todayRepo.ensureSettings();
      if (!ref.mounted || gen != _generation) return;
      _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
      _cachedEndingSoonAlertMin = settings.endingSoonAlertMin.clamp(0, 15);
      _endingSoonFiredForSession = false;

      final nowUtc = _nowProvider().toUtc();
      final logicalDate = LogicalDate.computeLogicalDate(
        nowUtc.toLocal(),
        settings.dayCutoffHour,
      );

      final resolvedMode = phase == TimerSessionPhase.focus
          ? (mode ?? state.mode)
          : TimerMode.countdown;
      final defaultFocusMin =
          _userCustomizedDuration ? state.plannedMinutes : _cachedFocusMin;
      final resolvedMinutes =
          (plannedMinutes ?? defaultFocusMin).clamp(1, 240);
      final plannedSec =
          resolvedMode == TimerMode.countdown ? resolvedMinutes * 60 : 0;
      final resolvedTaskId = taskId ?? state.taskId;
      final resolvedTaskTitle = taskTitle ?? state.taskTitle;
      final resolvedProjectId = projectId ?? state.projectId;
      final sessionId = DeterministicUuid.v4();

      if (phase == TimerSessionPhase.focus && resolvedTaskId != null) {
        try {
          await todayRepo.promoteUnscheduledTaskToToday(
            taskId: resolvedTaskId,
            todayDate: logicalDate,
          );
        } on FrozenDayException {
          // Allow focusing even if today has already been closed/frozen.
        }
        if (!ref.mounted || gen != _generation) return;
      }

      // Persist active_timer ONLY on start (no 1-second writes, zero Supabase calls).
      await pomRepo.upsertActiveTimer(
        sessionId: sessionId,
        logicalDate: logicalDate,
        taskId: resolvedTaskId,
        projectId: resolvedProjectId,
        mode: resolvedMode.name,
        phase: phase.name,
        plannedDurationSec: plannedSec,
        startedAtUtc: nowUtc,
        pausedAtUtc: null,
        accumulatedPausedSec: 0,
      );
      if (!ref.mounted || gen != _generation) return;

      state = TimerState(
        status: TimerStatus.running,
        mode: resolvedMode,
        plannedMinutes: resolvedMinutes,
        elapsedSeconds: 0,
        accumulatedPausedSec: 0,
        phase: phase,
        completedFocusCountInCycle: state.completedFocusCountInCycle,
        endingSoonTick: state.endingSoonTick,
        sessionId: sessionId,
        logicalDate: logicalDate,
        taskId: resolvedTaskId,
        taskTitle: resolvedTaskTitle,
        projectId: resolvedProjectId,
        startedAtUtc: nowUtc,
        pausedAtUtc: null,
      );

      _startTicker();
    } finally {
      _isStarting = false;
    }
  }

  /// Starts a short or long break session, preserving the selected task/project
  /// for the next focus block.
  Future<void> startBreak({bool? isLong, int? minutes}) async {
    final settings = await ref.read(todayRepositoryProvider).ensureSettings();
    if (settings.disableBreaks) {
      dismissFinished();
      return;
    }
    final useLong = isLong ?? state.nextBreakIsLong;
    final breakMin = (minutes ??
            (useLong ? settings.longBreakMin : settings.shortBreakMin))
        .clamp(1, 120);
    await start(
      phase: useLong ? TimerSessionPhase.longBreak : TimerSessionPhase.shortBreak,
      mode: TimerMode.countdown,
      plannedMinutes: breakMin,
    );
  }

  /// Skips the current break (either suggested after focus or actively running)
  /// and prepares the next focus block.
  Future<void> skipBreak() async {
    _ticker?.cancel();
    unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
    await ref.read(pomodoroRepositoryProvider).clearActiveTimer();
    final settings = await ref.read(todayRepositoryProvider).ensureSettings();
    _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
    _userCustomizedDuration = false;
    state = TimerState.initial.copyWith(
      mode: TimerMode.countdown,
      phase: TimerSessionPhase.focus,
      plannedMinutes: _cachedFocusMin,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  /// Extends an active or just-finished countdown session by [extraMinutes] (e.g. +5m).
  Future<void> extendSession(int extraMinutes) async {
    if (extraMinutes <= 0) return;
    if (state.status == TimerStatus.finished) {
      await start(
        mode: TimerMode.countdown,
        plannedMinutes: extraMinutes.clamp(1, 240),
        phase: state.phase,
      );
      return;
    }
    if ((state.status != TimerStatus.running &&
            state.status != TimerStatus.paused) ||
        state.mode != TimerMode.countdown ||
        state.startedAtUtc == null) {
      return;
    }
    final nextMinutes = (state.plannedMinutes + extraMinutes).clamp(1, 240);
    _endingSoonFiredForSession = false;
    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: state.sessionId!,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          phase: state.phase.name,
          plannedDurationSec: nextMinutes * 60,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: state.pausedAtUtc,
          accumulatedPausedSec: state.accumulatedPausedSec,
        );
    state = state.copyWith(plannedMinutes: nextMinutes);
  }

  Future<void> pause() async {
    await _readyCompleter.future;
    final gen = _generation;
    final activeSessionId = state.sessionId;
    if (!ref.mounted ||
        state.status != TimerStatus.running ||
        state.startedAtUtc == null ||
        activeSessionId == null) {
      return;
    }
    _ticker?.cancel();
    unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
    final nowUtc = _nowProvider().toUtc();
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: null,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );

    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: activeSessionId,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          phase: state.phase.name,
          plannedDurationSec:
              state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: nowUtc,
          accumulatedPausedSec: state.accumulatedPausedSec,
        );
    if (!ref.mounted ||
        gen != _generation ||
        state.status != TimerStatus.running ||
        state.sessionId != activeSessionId) {
      return;
    }

    state = state.copyWith(
      status: TimerStatus.paused,
      pausedAtUtc: nowUtc,
      elapsedSeconds: elapsed,
    );
  }

  Future<void> resume() async {
    await _readyCompleter.future;
    final gen = _generation;
    final activeSessionId = state.sessionId;
    if (!ref.mounted ||
        state.status != TimerStatus.paused ||
        state.startedAtUtc == null ||
        state.pausedAtUtc == null ||
        activeSessionId == null) {
      return;
    }
    final nowUtc = _nowProvider().toUtc();
    final pausedDelta = nowUtc.difference(state.pausedAtUtc!).inSeconds;
    final newAccumulated =
        state.accumulatedPausedSec + (pausedDelta > 0 ? pausedDelta : 0);

    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: activeSessionId,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          phase: state.phase.name,
          plannedDurationSec:
              state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: null,
          accumulatedPausedSec: newAccumulated,
        );
    if (!ref.mounted ||
        gen != _generation ||
        state.status != TimerStatus.paused ||
        state.sessionId != activeSessionId) {
      return;
    }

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
      var nextEndingSoonTick = state.endingSoonTick;
      if (state.mode == TimerMode.countdown &&
          _cachedEndingSoonAlertMin > 0 &&
          !_endingSoonFiredForSession &&
          state.plannedMinutes > _cachedEndingSoonAlertMin) {
        final remaining = PomodoroMath.remainingSeconds(
          plannedDurationSec: state.plannedSeconds,
          elapsedSec: elapsed,
        );
        if (remaining > 0 && remaining <= _cachedEndingSoonAlertMin * 60) {
          _endingSoonFiredForSession = true;
          nextEndingSoonTick++;
        }
      }
      state = state.copyWith(
        elapsedSeconds: elapsed,
        endingSoonTick: nextEndingSoonTick,
      );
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
    final sessionKind =
        state.phase == TimerSessionPhase.focus ? 'focus' : 'break';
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
        kind: sessionKind,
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
      phase: state.phase,
      allowReplaceActive: true,
    );
  }

  /// Completes a stopwatch session or finishes an interrupted countdown early.
  Future<void> finishAndSave({required bool wasInterrupted}) async {
    if (_isFinishing || !state.hasActiveSession || state.startedAtUtc == null) {
      return;
    }
    _isFinishing = true;
    try {
      _ticker?.cancel();
      unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());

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
        kind: state.phase == TimerSessionPhase.focus ? 'focus' : 'break',
        taskId: state.taskId,
        projectId: state.projectId,
      );

      await pomRepo.clearActiveTimer();
      state = TimerState.initial.copyWith(
        mode: state.mode,
        plannedMinutes: state.phase == TimerSessionPhase.focus
            ? state.plannedMinutes
            : _cachedFocusMin,
        completedFocusCountInCycle: state.completedFocusCountInCycle,
        taskId: state.taskId,
        taskTitle: state.taskTitle,
        projectId: state.projectId,
      );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } finally {
      _isFinishing = false;
    }
  }

  Future<void> discardActiveSession() async {
    _ticker?.cancel();
    unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
    await ref.read(pomodoroRepositoryProvider).clearActiveTimer();
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.phase == TimerSessionPhase.focus
          ? state.plannedMinutes
          : _cachedFocusMin,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  void dismissFinished() {
    if (state.status != TimerStatus.finished) return;
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.phase == TimerSessionPhase.focus
          ? state.plannedMinutes
          : _cachedFocusMin,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  /// Saves a crash-recovered session from `active_timer`.
  /// In countdown mode, clamps actual duration to `plannedSeconds`.
  /// In stopwatch mode, caps duration at 4 hours and marks `was_interrupted = true`.
  Future<void> saveRecoveredSession({int? overrideMinutes}) async {
    if (state.status != TimerStatus.needsRecovery ||
        state.startedAtUtc == null) {
      return;
    }
    final nowUtc = _nowProvider().toUtc();
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    var actualSec = overrideMinutes != null
        ? overrideMinutes.clamp(1, maxStopwatchRecoverySec ~/ 60) * 60
        : (state.elapsedSeconds > 0 ? state.elapsedSeconds : 60);

    if (state.mode == TimerMode.countdown && state.plannedSeconds > 0) {
      actualSec = actualSec.clamp(0, state.plannedSeconds);
    } else if (state.mode == TimerMode.stopwatch) {
      actualSec = actualSec.clamp(0, maxStopwatchRecoverySec);
    }

    final rawEndedAt = state.startedAtUtc!.add(
      Duration(seconds: actualSec + state.accumulatedPausedSec),
    );
    final endCap = state.pausedAtUtc ?? nowUtc;
    final endedAt = rawEndedAt.isAfter(endCap) ? endCap : rawEndedAt;
    final isFullCountdown = state.mode == TimerMode.countdown &&
        state.plannedSeconds > 0 &&
        actualSec >= state.plannedSeconds;
    final sessionKind =
        state.phase == TimerSessionPhase.focus ? 'focus' : 'break';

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
      wasInterrupted: state.mode == TimerMode.stopwatch || !isFullCountdown,
      isManual: false,
      kind: sessionKind,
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
      final settings = await ref.read(todayRepositoryProvider).ensureSettings();
      _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
      _cachedEndingSoonAlertMin = settings.endingSoonAlertMin.clamp(0, 15);
      final completedPhase = state.phase;
      final isFocusPhase = completedPhase == TimerSessionPhase.focus;

      final expectedEndedAt = state.startedAtUtc!.add(
        Duration(seconds: state.plannedSeconds + state.accumulatedPausedSec),
      );
      final effectiveEndedAt =
          expectedEndedAt.isBefore(nowUtc) ? expectedEndedAt : nowUtc;

      await pomRepo.saveFocusSession(
        sessionId: state.sessionId,
        logicalDate: state.logicalDate!,
        startedAtUtc: state.startedAtUtc!,
        endedAtUtc: effectiveEndedAt,
        mode: TimerMode.countdown.name,
        plannedDurationSec: state.plannedSeconds,
        actualDurationSec: state.plannedSeconds,
        completed: true,
        wasInterrupted: false,
        isManual: false,
        kind: isFocusPhase ? 'focus' : 'break',
        taskId: state.taskId,
        projectId: state.projectId,
      );
      await pomRepo.clearActiveTimer();
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();

      if (isFocusPhase) {
        final nextCycleCount = state.completedFocusCountInCycle + 1;
        final interval = settings.longBreakInterval.clamp(1, 12);
        final nextIsLong = nextCycleCount % interval == 0;
        final nextBreakMin =
            (nextIsLong ? settings.longBreakMin : settings.shortBreakMin)
                .clamp(1, 120);

        if (!settings.disableBreaks && settings.autoStartBreak) {
          state = state.copyWith(
            status: TimerStatus.finished,
            elapsedSeconds: state.plannedSeconds,
            completedFocusCountInCycle: nextCycleCount,
            clearPausedAtUtc: true,
          );
          _isCompleting = false;
          await startBreak(isLong: nextIsLong, minutes: nextBreakMin);
          return;
        }

        unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
        state = state.copyWith(
          status: TimerStatus.finished,
          elapsedSeconds: state.plannedSeconds,
          completedFocusCountInCycle: nextCycleCount,
          nextSuggestedBreakMin: settings.disableBreaks ? null : nextBreakMin,
          clearNextSuggestedBreakMin: settings.disableBreaks,
          nextBreakIsLong: !settings.disableBreaks && nextIsLong,
          clearPausedAtUtc: true,
        );
      } else {
        // Break completed -> auto-start next focus if enabled, else finished.
        if (settings.autoStartPomodoro) {
          state = state.copyWith(
            status: TimerStatus.finished,
            elapsedSeconds: state.plannedSeconds,
            clearPausedAtUtc: true,
          );
          _isCompleting = false;
          await start(
            mode: TimerMode.countdown,
            plannedMinutes: _cachedFocusMin,
            phase: TimerSessionPhase.focus,
          );
          return;
        }
        unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
        state = state.copyWith(
          status: TimerStatus.finished,
          elapsedSeconds: state.plannedSeconds,
          clearNextSuggestedBreakMin: true,
          clearPausedAtUtc: true,
        );
      }
    } catch (_) {
      state = state.copyWith(
        status: TimerStatus.paused,
        pausedAtUtc: nowUtc,
      );
    } finally {
      _isCompleting = false;
    }
  }
}

final timerControllerProvider =
    NotifierProvider<TimerController, TimerState>(TimerController.new);
