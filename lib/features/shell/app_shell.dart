import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/design_directions.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database_provider.dart';
import '../../data/local/local_backup_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../analytics/analytics_screen.dart';
import '../goals/goals_screen.dart';
import '../planning/planning_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import '../today/today_providers.dart';
import '../today/today_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;
  final Set<int> _visitedTabs = {0};
  int _compactTabIndex = 0; // 0 = Timer, 1 = Tasks
  late final AppLifecycleListener _lifecycleListener;
  Timer? _cutoffRolloverTimer;
  String? _lastKnownLogicalDate;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        ref.read(timerControllerProvider.notifier).syncClockOnResume();
        _checkDayRollover();
        unawaited(ref.read(syncControllerProvider.notifier).syncOnResume());
      },
      onPause: () {
        ref.read(timerControllerProvider.notifier).pauseTickerOnBackground();
        unawaited(ref.read(syncControllerProvider.notifier).syncOnPause());
      },
      onHide: () {
        ref.read(timerControllerProvider.notifier).pauseTickerOnBackground();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cutoff =
          ref.read(userSettingsStreamProvider).value?.dayCutoffHour ?? 4;
      _lastLogicalDateSync(cutoff);
      _scheduleCutoffRolloverTimer(cutoff);
      unawaited(ref.read(syncControllerProvider.notifier).syncOnResume());
      unawaited(
        LocalBackupService.runWeeklyAutoBackupIfDue(
          ref.read(appDatabaseProvider),
          ref.read(sharedPreferencesProvider),
        ),
      );
    });
  }

  void _lastLogicalDateSync(int cutoffHour) {
    _lastLogicalDateSet(LogicalDate.computeLogicalDate(DateTime.now(), cutoffHour));
  }

  void _lastLogicalDateSet(String ymd) {
    _lastKnownLogicalDate ??= ymd;
  }

  void _checkDayRollover() {
    final cutoff =
        ref.read(userSettingsStreamProvider).value?.dayCutoffHour ?? 4;
    final nowLogical =
        LogicalDate.computeLogicalDate(DateTime.now(), cutoff);
    if (_lastKnownLogicalDate != null && _lastKnownLogicalDate != nowLogical) {
      _lastKnownLogicalDate = nowLogical;
      ref.invalidate(logicalTodayProvider);
    } else {
      _lastKnownLogicalDate = nowLogical;
    }
    _scheduleCutoffRolloverTimer(cutoff);
  }

  void _scheduleCutoffRolloverTimer(int cutoffHour) {
    _cutoffRolloverTimer?.cancel();
    final now = DateTime.now();
    var nextCutoff = DateTime(now.year, now.month, now.day, cutoffHour);
    if (!nextCutoff.isAfter(now)) {
      nextCutoff = nextCutoff.add(const Duration(days: 1));
    }
    final delay = nextCutoff.difference(now) + const Duration(seconds: 2);
    _cutoffRolloverTimer = Timer(delay, () {
      if (!mounted) return;
      ref.invalidate(logicalTodayProvider);
      _scheduleCutoffRolloverTimer(cutoffHour);
    });
  }

  @override
  void dispose() {
    _cutoffRolloverTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  final GlobalKey _mobileFocusKey = GlobalKey();
  final GlobalKey _desktopFocusKey = GlobalKey();

  void _selectTab(int contentIndex) {
    setState(() {
      _selectedIndex = contentIndex;
      _visitedTabs.add(contentIndex);
    });
  }

  Offset? _resolveFocusOriginOffset() {
    final activeKey = _mobileFocusKey.currentContext != null
        ? _mobileFocusKey
        : _desktopFocusKey;
    final ctx = activeKey.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _openFocusTimer() {
    final origin = _resolveFocusOriginOffset();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) => const FocusTimerScreen(),
        transitionsBuilder: (context, animation, _, child) {
          final curvedReveal = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final curvedFade = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
          );
          return RepaintBoundary(
            child: AnimatedBuilder(
              animation: curvedReveal,
              builder: (_, _) => ClipPath(
                key: const ValueKey('focus-reveal-clip'),
                clipper: _CircularRevealClipper(
                  fraction: curvedReveal.value,
                  origin: origin,
                ),
                child: FadeTransition(
                  opacity: curvedFade,
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onNavDestinationSelected(int navIndex) {
    switch (navIndex) {
      case 0:
        _selectTab(0);
      case 1:
        _selectTab(1);
      case 2:
        _openFocusTimer();
      case 3:
        _selectTab(2);
      case 4:
        _selectTab(3);
    }
  }

  bool _isEditableOrInteractiveFocused() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) return false;
    final ctx = focus.context;
    if (ctx == null) return false;
    final w = ctx.widget;
    if (w is EditableText ||
        w is ButtonStyleButton ||
        w is Checkbox ||
        w is Switch ||
        w is Radio ||
        w is Slider) {
      return true;
    }
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null ||
        ctx.findAncestorWidgetOfExactType<ButtonStyleButton>() != null ||
        ctx.findAncestorWidgetOfExactType<Checkbox>() != null ||
        ctx.findAncestorWidgetOfExactType<Switch>() != null ||
        ctx.findAncestorWidgetOfExactType<Slider>() != null;
  }

  KeyEventResult _handleGlobalKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final focus = FocusManager.instance.primaryFocus;
    final focusCtx = focus?.context;
    final isTextInput = focusCtx != null &&
        (focusCtx.widget is EditableText ||
            focusCtx.findAncestorWidgetOfExactType<EditableText>() != null);
    if (isTextInput) return KeyEventResult.ignored;

    final timerCtrl = ref.read(timerControllerProvider.notifier);
    final timerState = ref.read(timerControllerProvider);

    if (event.logicalKey == LogicalKeyboardKey.space) {
      if (_isEditableOrInteractiveFocused()) return KeyEventResult.ignored;
      if (timerState.status == TimerStatus.running) {
        unawaited(timerCtrl.pause());
      } else if (timerState.status == TimerStatus.paused) {
        unawaited(timerCtrl.resume());
      } else if (timerState.status == TimerStatus.idle) {
        unawaited(timerCtrl.start());
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyF) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        _openFocusTimer();
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyN) {
      _selectTab(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(todayQuickAddTickProvider.notifier).requestFocus();
        }
      });
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.digit1) {
      _selectTab(0);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit2) {
      _selectTab(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit3) {
      _openFocusTimer();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit4) {
      _selectTab(2);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit5) {
      _selectTab(3);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final isDark = theme.brightness == Brightness.dark;
    final timerShell = ref.watch(
      timerControllerProvider.select((s) => (
            hasActiveSession: s.hasActiveSession,
            needsRecovery: s.status == TimerStatus.needsRecovery,
            recoveredMinutes: s.recoveredElapsedMinutes,
          )),
    );
    final syncState = ref.watch(syncControllerProvider);
    final auth = ref.watch(authControllerProvider);

    ref.listen<AsyncValue<dynamic>>(userSettingsStreamProvider, (prev, next) {
      final cutoff = next.value?.dayCutoffHour as int?;
      if (cutoff != null) {
        _scheduleCutoffRolloverTimer(cutoff);
      }
    });

    final body = IndexedStack(
      index: _selectedIndex,
      children: [
        _visitedTabs.contains(0)
            ? const TodayScreen()
            : const SizedBox.shrink(),
        _visitedTabs.contains(1)
            ? const PlanningScreen()
            : const SizedBox.shrink(),
        _visitedTabs.contains(2)
            ? const GoalsScreen()
            : const SizedBox.shrink(),
        _visitedTabs.contains(3)
            ? const AnalyticsScreen()
            : const SizedBox.shrink(),
      ],
    );
    final selectedNavIndex =
        _selectedIndex < 2 ? _selectedIndex : _selectedIndex + 1;

    final banners = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (syncState.schemaOutdated)
          _ShellAlertBanner(
            color: tokens.warningAmberColor,
            icon: Icons.system_update_rounded,
            text: l10n.syncSchemaOutdatedError,
          ),
        if (auth.isAuthenticated && syncState.isStale5Days)
          _ShellAlertBanner(
            color: tokens.warningAmberColor,
            icon: Icons.cloud_off_rounded,
            text: l10n.settingsDiagnosticsStaleWarning,
            actionLabel: l10n.syncBannerSyncNow,
            onAction: () =>
                ref.read(syncControllerProvider.notifier).syncNow(),
          ),
        if (timerShell.needsRecovery)
          _CrashRecoveryBanner(
            minutes: timerShell.recoveredMinutes,
            onSave: () => ref
                .read(timerControllerProvider.notifier)
                .saveRecoveredSession(),
            onDiscard: () => ref
                .read(timerControllerProvider.notifier)
                .discardActiveSession(),
          ),
      ],
    );

    final screenSize = MediaQuery.sizeOf(context);
    final isDesktopPlatform =
        defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS;
    final isCompactTile = isDesktopPlatform &&
        (screenSize.width < 450 ||
            (screenSize.width < 640 && screenSize.height < 420));
    final isDesktop = screenSize.width >= 840;

    return Focus(
      onKeyEvent: _handleGlobalKeyEvent,
      child: Builder(
        builder: (context) {
          if (isCompactTile) {
            return Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SegmentedButton<int>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: 0,
                                  label: Text(
                                    l10n.compactModeTimerTab,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ButtonSegment(
                                  value: 1,
                                  label: Text(
                                    l10n.compactModeTasksTab,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              selected: {_compactTabIndex},
                              onSelectionChanged: (s) =>
                                  setState(() => _compactTabIndex = s.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    banners,
                    Expanded(
                      child: _compactTabIndex == 0
                          ? const FocusTimerScreen(embedded: true)
                          : const TodayScreen(compactTasksOnly: true),
                    ),
                  ],
                ),
              ),
            );
          }

          if (isDesktop) {
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: selectedNavIndex,
                    onDestinationSelected: _onNavDestinationSelected,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        children: [
                          Icon(
                            Icons.balance_rounded,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () => ref
                                .read(localeProvider.notifier)
                                .toggleLocale(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(52, 40),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Text(
                              '${l10n.languageShortAr}/${l10n.languageShortEn}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          IconButton(
                            tooltip: l10n.navSearchTooltip,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _openSearch,
                            icon: const Icon(Icons.search_rounded),
                          ),
                          if (auth.isAuthenticated)
                            _SyncStatusButton(
                              syncState: syncState,
                              onTap: () => ref
                                  .read(syncControllerProvider.notifier)
                                  .syncNow(),
                            ),
                          IconButton(
                            tooltip: l10n.navSettingsTooltip,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _openSettings,
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                    ),
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: l10n.themeModeToggleTooltip,
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                onPressed: () => ref
                                    .read(themeModeProvider.notifier)
                                    .toggleLightDark(theme.brightness),
                                icon: Icon(
                                  isDark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.today_outlined),
                        selectedIcon: const Icon(Icons.today_rounded),
                        label: Text(l10n.navToday),
                      ),
                      NavigationRailDestination(
                        icon: const _PlanningNavIcon(selected: false),
                        selectedIcon: const _PlanningNavIcon(selected: true),
                        label: Text(l10n.navPlanning),
                      ),
                      NavigationRailDestination(
                        icon: KeyedSubtree(
                          key: _desktopFocusKey,
                          child: const _FocusNavIcon(),
                        ),
                        selectedIcon: const _FocusNavIcon(),
                        label: Text(l10n.navFocus),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.flag_outlined),
                        selectedIcon: const Icon(Icons.flag_rounded),
                        label: Text(l10n.navGoals),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.insights_outlined),
                        selectedIcon: const Icon(Icons.insights_rounded),
                        label: Text(l10n.navAnalytics),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: SafeArea(
                      child: Column(
                        children: [
                          banners,
                          Expanded(child: body),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.appTitle),
              actions: [
                if (auth.isAuthenticated)
                  _SyncStatusButton(
                    syncState: syncState,
                    onTap: () =>
                        ref.read(syncControllerProvider.notifier).syncNow(),
                  ),
                IconButton(
                  tooltip: l10n.navSearchTooltip,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: _openSearch,
                  icon: const Icon(Icons.search_rounded),
                ),
                IconButton(
                  tooltip: l10n.navSettingsTooltip,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: _openSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  banners,
                  Expanded(child: body),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedNavIndex,
              onDestinationSelected: _onNavDestinationSelected,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.today_outlined),
                  selectedIcon: const Icon(Icons.today_rounded),
                  label: l10n.navToday,
                ),
                NavigationDestination(
                  icon: const _PlanningNavIcon(selected: false),
                  selectedIcon: const _PlanningNavIcon(selected: true),
                  label: l10n.navPlanning,
                ),
                NavigationDestination(
                  icon: KeyedSubtree(
                    key: _mobileFocusKey,
                    child: const _FocusNavIcon(),
                  ),
                  selectedIcon: const _FocusNavIcon(),
                  label: l10n.navFocus,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.flag_outlined),
                  selectedIcon: const Icon(Icons.flag_rounded),
                  label: l10n.navGoals,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.insights_outlined),
                  selectedIcon: const Icon(Icons.insights_rounded),
                  label: l10n.navAnalytics,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SyncStatusButton extends StatelessWidget {
  const _SyncStatusButton({
    required this.syncState,
    required this.onTap,
  });

  final SyncStatusState syncState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    final IconData icon;
    final Color dotColor;
    final String tooltip;
    if (syncState.phase == SyncPhase.syncing) {
      icon = Icons.sync_rounded;
      dotColor = theme.colorScheme.primary;
      tooltip = l10n.syncTooltipSyncing;
    } else if (syncState.phase == SyncPhase.error || syncState.isStale5Days) {
      icon = Icons.cloud_off_rounded;
      dotColor = tokens.warningAmberColor;
      tooltip = l10n.syncTooltipError;
    } else if (syncState.pendingCount > 0) {
      icon = Icons.cloud_upload_outlined;
      dotColor = tokens.warningAmberColor;
      tooltip = l10n.syncTooltipPending(syncState.pendingCount);
    } else {
      icon = Icons.cloud_done_outlined;
      dotColor = tokens.successColor;
      tooltip = l10n.syncTooltipSynced;
    }

    return IconButton(
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, size: 22),
          Positioned(
            top: -1,
            right: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShellAlertBanner extends StatelessWidget {
  const _ShellAlertBanner({
    required this.color,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final Color color;
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: color.withValues(alpha: 0.14),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

class _CrashRecoveryBanner extends StatelessWidget {
  const _CrashRecoveryBanner({
    required this.minutes,
    required this.onSave,
    required this.onDiscard,
  });

  final int minutes;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.warningAmberColor.withValues(alpha: 0.14),
        border: Border(
          bottom: BorderSide(
            color: tokens.warningAmberColor.withValues(alpha: 0.35),
          ),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(Icons.restore_rounded, color: tokens.warningAmberColor),
          Text(
            l10n.timerRecoveryBanner(minutes),
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          FilledButton(
            onPressed: onSave,
            child: Text(l10n.timerRecoverySave(minutes)),
          ),
          OutlinedButton(
            onPressed: onDiscard,
            child: Text(l10n.timerRecoveryDiscard),
          ),
        ],
      ),
    );
  }
}

class _PlanningNavIcon extends ConsumerWidget {
  const _PlanningNavIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inboxCount = ref.watch(
      bucketTasksStreamProvider((bucket: 'inbox', plannedWeekStart: null))
          .select((async) => async.value?.length ?? 0),
    );
    final icon = Icon(
      selected ? Icons.calendar_month_rounded : Icons.calendar_month_outlined,
    );
    if (inboxCount <= 0) return icon;
    return Badge.count(
      count: inboxCount,
      child: icon,
    );
  }
}

class _FocusNavIcon extends ConsumerWidget {
  const _FocusNavIcon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final timerInfo = ref.watch(
      timerControllerProvider.select(
        (s) => (
          active: s.status == TimerStatus.running ||
              s.status == TimerStatus.paused,
          isRunning: s.status == TimerStatus.running,
          isStopwatch: s.mode == TimerMode.stopwatch,
          elapsedSec: s.elapsedSeconds,
          plannedSec: s.plannedSeconds,
        ),
      ),
    );

    if (!timerInfo.active) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.14),
          shape: BoxShape.circle,
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.4),
          ),
        ),
        child: Icon(
          Icons.center_focus_strong_rounded,
          color: theme.colorScheme.primary,
          size: 20,
        ),
      );
    }

    final double? progress;
    final int minutesDisplay;
    if (timerInfo.isStopwatch) {
      progress = null;
      minutesDisplay = timerInfo.elapsedSec ~/ 60;
    } else {
      final total = timerInfo.plannedSec <= 0 ? 1 : timerInfo.plannedSec;
      final remaining = (total - timerInfo.elapsedSec).clamp(0, total);
      progress = (remaining / total).clamp(0.0, 1.0);
      minutesDisplay = ((remaining + 59) ~/ 60).clamp(0, 999);
    }

    return RepaintBoundary(
      child: SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: progress,
              strokeWidth: 3,
              backgroundColor: tokens.ringTrackColor,
              color: theme.colorScheme.primary,
            ),
            Text(
              '${minutesDisplay}m',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularRevealClipper extends CustomClipper<Path> {
  const _CircularRevealClipper({
    required this.fraction,
    required this.origin,
  });

  final double fraction;
  final Offset? origin;

  @override
  Path getClip(Size size) {
    final center = origin ?? Offset(size.width / 2, size.height - 32);
    final maxDx = math.max(center.dx, size.width - center.dx);
    final maxDy = math.max(center.dy, size.height - center.dy);
    final maxRadius = math.sqrt(maxDx * maxDx + maxDy * maxDy);
    final radius = (12.0 + (maxRadius - 12.0) * fraction).clamp(0.0, maxRadius);
    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant _CircularRevealClipper oldClipper) {
    return oldClipper.fraction != fraction || oldClipper.origin != origin;
  }
}
