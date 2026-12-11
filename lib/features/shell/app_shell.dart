import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/design_directions.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/utils/logical_date.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../analytics/analytics_screen.dart';
import '../challenges/challenges_screen.dart';
import '../hub/tasks_hub_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/mini_timer_pill.dart';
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

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
      _visitedTabs.add(index);
    });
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
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const FocusTimerScreen()),
      );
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
      _selectTab(2);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit4) {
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
    final locale = ref.watch(localeProvider);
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
            ? TasksHubScreen(onOpenTodayTab: () => _selectTab(0))
            : const SizedBox.shrink(),
        _visitedTabs.contains(2)
            ? const ChallengesScreen()
            : const SizedBox.shrink(),
        _visitedTabs.contains(3)
            ? const AnalyticsScreen()
            : const SizedBox.shrink(),
      ],
    );

    final languageToggleLabel = locale.languageCode == 'ar'
        ? l10n.languageShortEn
        : l10n.languageShortAr;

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

    return Focus(
      onKeyEvent: _handleGlobalKeyEvent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktopPlatform =
              defaultTargetPlatform == TargetPlatform.linux ||
                  defaultTargetPlatform == TargetPlatform.windows ||
                  defaultTargetPlatform == TargetPlatform.macOS;
          final isCompactTile = isDesktopPlatform &&
              (constraints.maxWidth < 450 ||
                  (constraints.maxWidth < 640 &&
                      constraints.maxHeight < 420));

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

          final isDesktop = constraints.maxWidth >= 840;

          if (isDesktop) {
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectTab,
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
                              if (timerShell.hasActiveSession) ...[
                                const MiniTimerWidget(compact: true),
                                const SizedBox(height: 12),
                              ],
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
                        icon: const Icon(Icons.dashboard_customize_outlined),
                        selectedIcon:
                            const Icon(Icons.dashboard_customize_rounded),
                        label: Text(l10n.navHub),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.emoji_events_outlined),
                        selectedIcon: const Icon(Icons.emoji_events_rounded),
                        label: Text(l10n.navChallenges),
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
                TextButton.icon(
                  onPressed: () =>
                      ref.read(localeProvider.notifier).toggleLocale(),
                  icon: const Icon(Icons.translate_rounded, size: 18),
                  label: Text(languageToggleLabel),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                ),
                IconButton(
                  tooltip: l10n.themeModeToggleTooltip,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: () => ref
                      .read(themeModeProvider.notifier)
                      .toggleLightDark(theme.brightness),
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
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
              child: Stack(
                children: [
                  Column(
                    children: [
                      banners,
                      Expanded(child: body),
                    ],
                  ),
                  if (timerShell.hasActiveSession)
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 12,
                      child: Center(child: MiniTimerWidget()),
                    ),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.today_outlined),
                  selectedIcon: const Icon(Icons.today_rounded),
                  label: l10n.navToday,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.dashboard_customize_outlined),
                  selectedIcon: const Icon(Icons.dashboard_customize_rounded),
                  label: l10n.navHub,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.emoji_events_outlined),
                  selectedIcon: const Icon(Icons.emoji_events_rounded),
                  label: l10n.navChallenges,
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
