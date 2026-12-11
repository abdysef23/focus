import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/design_directions.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import '../../data/local/local_backup_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_dialog.dart';
import '../recurring/recurring_tasks_screen.dart';
import '../today/today_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    super.key,
    this.onBackToToday,
  });

  final VoidCallback? onBackToToday;

  Future<String> _readDbSizeFormatted() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final f = File(p.join(docs.path, 'muhasabat_al_nafs.sqlite'));
      if (await f.exists()) {
        final bytes = await f.length();
        if (bytes < 1024) return '$bytes B';
        if (bytes < 1024 * 1024) {
          return '${(bytes / 1024).toStringAsFixed(1)} KB';
        }
        return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
      }
    } catch (_) {
      // Ignore in test environments.
    }
    return '—';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final selectedDirection = ref.watch(designDirectionProvider);
    final activeSpec = kDesignDirections[selectedDirection];
    final settingsAsync = ref.watch(userSettingsStreamProvider);
    final todayAsync = ref.watch(logicalTodayProvider);
    final auth = ref.watch(authControllerProvider);
    final syncState = ref.watch(syncControllerProvider);

    final body = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: EdgeInsets.all(tokens.pagePadding),
          children: [
            Text(
              l10n.settingsTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Language & RTL/LTR Card
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.translate_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.settingsLanguageSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment<String>(
                          value: 'ar',
                          label: Text(l10n.settingsLanguageArabic),
                          icon: const Icon(Icons.format_textdirection_r_to_l),
                        ),
                        ButtonSegment<String>(
                          value: 'en',
                          label: Text(l10n.settingsLanguageEnglish),
                          icon: const Icon(Icons.format_textdirection_l_to_r),
                        ),
                      ],
                      selected: {locale.languageCode},
                      onSelectionChanged: (selection) async {
                        final code = selection.first;
                        await ref
                            .read(localeProvider.notifier)
                            .setLocale(Locale(code));
                        if (!context.mounted) return;
                        final updatedL10n = AppLocalizations.of(context);
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(updatedL10n.snackbarLanguageChanged),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Appearance / Theme Mode + 8 Themes Picker
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.palette_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.settingsAppearanceSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text(l10n.settingsThemeSystem),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text(l10n.settingsThemeLight),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text(l10n.settingsThemeDark),
                        ),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (selection) => ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(selection.first),
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    Text(
                      l10n.settingsDesignThemeSection,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final spec in kDesignDirections)
                          ChoiceChip(
                            selected: spec.index == selectedDirection,
                            label: Text(spec.localizedName(l10n)),
                            onSelected: (_) => ref
                                .read(designDirectionProvider.notifier)
                                .select(spec.index),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${l10n.designLabFontLabel}: ${activeSpec.fontFamily.displayName} · ${activeSpec.localizedTagline(l10n)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Day & Accountability Defaults
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_note_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.settingsDayDefaultsSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    settingsAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, _) => Text(err.toString()),
                      data: (userSettings) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.settingsDayCutoffLabel,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                              DropdownButton<int>(
                                value: userSettings.dayCutoffHour,
                                items: [
                                  for (var h = 0; h < 24; h++)
                                    DropdownMenuItem<int>(
                                      value: h,
                                      child: Text(
                                        '${h.toString().padLeft(2, '0')}:00',
                                      ),
                                    ),
                                ],
                                onChanged: (val) async {
                                  if (val == null) return;
                                  await ref
                                      .read(todayRepositoryProvider)
                                      .updateSettings(dayCutoffHour: val);
                                  ref.invalidate(logicalTodayProvider);
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.settingsDayCutoffHelper(
                              userSettings.dayCutoffHour,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.settingsWeekStartLabel,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                              DropdownButton<int>(
                                value: userSettings.weekStartDay,
                                items: [
                                  for (final d in [6, 7, 1, 2, 3, 4, 5])
                                    DropdownMenuItem<int>(
                                      value: d,
                                      child: Text(_fullWeekdayLabel(l10n, d)),
                                    ),
                                ],
                                onChanged: (val) async {
                                  if (val == null) return;
                                  await ref
                                      .read(todayRepositoryProvider)
                                      .updateSettings(weekStartDay: val);
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    OutlinedButton.icon(
                      onPressed: () {
                        final todayDate = todayAsync.value ?? '';
                        if (todayDate.isEmpty) return;
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => RecurringTasksScreen(
                              logicalTodayDate: todayDate,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.repeat_rounded),
                      label: Text(l10n.settingsRecurringManageButton),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Pomodoro Timer Defaults
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.settingsPomodoroSectionTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    settingsAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, _) => Text(err.toString()),
                      data: (userSettings) {
                        final focusChoices = {
                          15,
                          20,
                          25,
                          30,
                          45,
                          50,
                          60,
                          90,
                          userSettings.pomodoroFocusMin,
                        }.toList()
                          ..sort();
                        final shortChoices = {
                          3,
                          5,
                          10,
                          15,
                          userSettings.shortBreakMin,
                        }.toList()
                          ..sort();
                        final longChoices = {
                          10,
                          15,
                          20,
                          30,
                          userSettings.longBreakMin,
                        }.toList()
                          ..sort();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsPomodoroFocusMin,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.pomodoroFocusMin,
                                  items: [
                                    for (final m in focusChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(pomodoroFocusMin: val);
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsShortBreakMin,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.shortBreakMin,
                                  items: [
                                    for (final m in shortChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(shortBreakMin: val);
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsLongBreakMin,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.longBreakMin,
                                  items: [
                                    for (final m in longChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(longBreakMin: val);
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.settingsAutoStartBreak),
                              value: userSettings.autoStartBreak,
                              onChanged: (val) async {
                                await ref
                                    .read(todayRepositoryProvider)
                                    .updateSettings(autoStartBreak: val);
                                ref
                                    .read(syncControllerProvider.notifier)
                                    .scheduleInactivitySync();
                              },
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.settingsAutoStartPomodoro),
                              value: userSettings.autoStartPomodoro,
                              onChanged: (val) async {
                                await ref
                                    .read(todayRepositoryProvider)
                                    .updateSettings(autoStartPomodoro: val);
                                ref
                                    .read(syncControllerProvider.notifier)
                                    .scheduleInactivitySync();
                              },
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.settingsDisableBreaks),
                              value: userSettings.disableBreaks,
                              onChanged: (val) async {
                                await ref
                                    .read(todayRepositoryProvider)
                                    .updateSettings(disableBreaks: val);
                                ref
                                    .read(syncControllerProvider.notifier)
                                    .scheduleInactivitySync();
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Account & Cloud Sync
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_sync_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.syncSectionTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        auth.isAuthenticated
                            ? Icons.verified_user_outlined
                            : Icons.person_outline_rounded,
                        color: auth.isAuthenticated
                            ? tokens.successColor
                            : theme.colorScheme.secondary,
                      ),
                      title: Text(
                        auth.isAuthenticated && auth.email != null
                            ? l10n.authSignedInAs(auth.email!)
                            : l10n.authOfflineGuestMode,
                      ),
                      subtitle: Text(
                        syncState.lastSyncedAtUtc != null
                            ? l10n.syncLastSyncedLabel(
                                DateFormat.jm(locale.languageCode).format(
                                  syncState.lastSyncedAtUtc!.toLocal(),
                                ),
                              )
                            : l10n.syncNeverSyncedLabel,
                      ),
                    ),
                    if (syncState.schemaOutdated) ...[
                      const SizedBox(height: 6),
                      Text(
                        l10n.syncSchemaOutdatedError,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.warningAmberColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ] else if (syncState.lastError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        l10n.syncErrorPrefix(syncState.lastError!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.warningAmberColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (!auth.isAuthenticated)
                          FilledButton.icon(
                            onPressed: () => showAuthDialog(context),
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: Text(l10n.authSignInToSyncButton),
                          )
                        else ...[
                          FilledButton.icon(
                            onPressed: syncState.phase == SyncPhase.syncing
                                ? null
                                : () async {
                                    await ref
                                        .read(syncControllerProvider.notifier)
                                        .syncNow();
                                    if (!context.mounted) return;
                                    final after =
                                        ref.read(syncControllerProvider);
                                    if (after.phase == SyncPhase.idle) {
                                      ScaffoldMessenger.of(context)
                                        ..clearSnackBars()
                                        ..showSnackBar(
                                          SnackBar(
                                            content:
                                                Text(l10n.syncSuccessSnackbar),
                                          ),
                                        );
                                    }
                                  },
                            icon: const Icon(Icons.sync_rounded, size: 18),
                            label: Text(
                              syncState.phase == SyncPhase.syncing
                                  ? l10n.syncingLabel
                                  : l10n.syncNowButton,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => ref
                                .read(authControllerProvider.notifier)
                                .signOut(),
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: Text(l10n.authSignOutButton),
                          ),
                        ],
                      ],
                    ),
                    if (auth.isAuthenticated) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.syncPendingCount(syncState.pendingCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const Divider(height: 24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.storage_rounded,
                        color: tokens.successColor,
                      ),
                      title: Text(l10n.settingsDriftStatusTitle),
                      subtitle: Text(
                        l10n.settingsDriftStatusReady(
                          AppDatabase.localTableCount,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Local Backup & Hidden Diagnostics
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.backup_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.settingsBackupSectionTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final db = ref.read(appDatabaseProvider);
                        final result =
                            await LocalBackupService(db).createLocalBackup();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.settingsBackupCreated(result.jsonFilePath),
                              ),
                            ),
                          );
                      },
                      icon: const Icon(Icons.save_alt_rounded),
                      label: Text(l10n.settingsCreateBackupButton),
                    ),
                    const SizedBox(height: 8),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        l10n.settingsDiagnosticsTitle,
                        style: theme.textTheme.labelLarge,
                      ),
                      children: [
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            syncState.lastSyncedAtUtc != null
                                ? l10n.syncLastSyncedLabel(
                                    syncState.lastSyncedAtUtc!
                                        .toUtc()
                                        .toIso8601String(),
                                  )
                                : l10n.syncNeverSyncedLabel,
                          ),
                          subtitle: Text(
                            l10n.syncPendingCount(syncState.pendingCount),
                          ),
                        ),
                        FutureBuilder<String>(
                          future: _readDbSizeFormatted(),
                          builder: (_, snap) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              l10n.settingsDiagnosticsDbSize(
                                snap.data ?? '...',
                              ),
                            ),
                          ),
                        ),
                        if (syncState.isStale5Days)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              l10n.settingsDiagnosticsStaleWarning,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.warningAmberColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),
            FilledButton.icon(
              onPressed: () {
                if (onBackToToday != null) {
                  onBackToToday!();
                } else if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.today_rounded),
              label: Text(l10n.settingsBackToDesignLab),
            ),
          ],
        ),
      ),
    );

    if (onBackToToday != null) {
      return body;
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: body,
    );
  }

  String _fullWeekdayLabel(AppLocalizations l10n, int isoWeekday) =>
      switch (isoWeekday) {
        1 => l10n.weekdayFullMon,
        2 => l10n.weekdayFullTue,
        3 => l10n.weekdayFullWed,
        4 => l10n.weekdayFullThu,
        5 => l10n.weekdayFullFri,
        6 => l10n.weekdayFullSat,
        _ => l10n.weekdayFullSun,
      };
}
