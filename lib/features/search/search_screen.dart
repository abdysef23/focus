import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/notes_helper.dart';
import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../hub/inbox_screen.dart';
import '../shared/keyboard_spacer.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import '../today/widgets/today_sheets.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryCtrl = TextEditingController();
  Timer? _debounce;
  String _debouncedQuery = '';
  Future<_SearchResults>? _searchFuture;

  @override
  void dispose() {
    _debounce?.cancel();
    _queryCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final trimmed = value.trim();
      setState(() {
        _debouncedQuery = trimmed;
        _searchFuture = trimmed.isEmpty ? null : _runSearch(trimmed);
      });
    });
  }

  Future<_SearchResults> _runSearch(String q) async {
    final db = ref.read(appDatabaseProvider);
    final userId = ref.read(activeUserIdProvider);
    final normalizedTag = NotesHelper.normalizeTag(q.replaceFirst('#', ''));
    final escaped = _escapeLike(q.toLowerCase());
    final pattern = '%$escaped%';
    final tagPattern =
        normalizedTag.isNotEmpty ? '%${_escapeLike(normalizedTag)}%' : pattern;

    final taskRows = await db.customSelect(
      '''
      SELECT *
      FROM tasks
      WHERE user_id = ?
        AND deleted_at IS NULL
        AND bucket != 'inbox'
        AND (LOWER(title) LIKE ? ESCAPE '\\' OR LOWER(COALESCE(note, '')) LIKE ? ESCAPE '\\')
      ORDER BY COALESCE(date, planned_week_start, '') DESC, created_at DESC
      LIMIT 50
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(pattern),
        Variable.withString(pattern),
      ],
    ).get();

    final inboxRows = await db.customSelect(
      '''
      SELECT *
      FROM tasks
      WHERE user_id = ?
        AND deleted_at IS NULL
        AND bucket = 'inbox'
        AND is_completed = 0
        AND (LOWER(title) LIKE ? ESCAPE '\\' OR LOWER(COALESCE(note, '')) LIKE ? ESCAPE '\\')
      ORDER BY created_at DESC
      LIMIT 50
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(pattern),
        Variable.withString(pattern),
      ],
    ).get();

    final logRows = await db.customSelect(
      '''
      SELECT *
      FROM daily_logs
      WHERE user_id = ?
        AND deleted_at IS NULL
        AND (LOWER(notes_text) LIKE ? ESCAPE '\\' OR LOWER(extracted_tags) LIKE ? ESCAPE '\\')
      ORDER BY date DESC
      LIMIT 50
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(pattern),
        Variable.withString(tagPattern),
      ],
    ).get();

    return _SearchResults(
      tasks: [for (final r in taskRows) db.tasks.map(r.data)],
      inboxItems: [for (final r in inboxRows) db.tasks.map(r.data)],
      logs: [for (final r in logRows) db.dailyLogs.map(r.data)],
    );
  }

  static String _escapeLike(String input) => input
      .replaceAll('\\', '\\\\')
      .replaceAll('%', '\\%')
      .replaceAll('_', '\\_');

  Future<void> _onTapTask(TaskItem task) async {
    final l10n = AppLocalizations.of(context);
    final projects = [
      for (final p
          in ref.read(projectsWithStatsStreamProvider(false)).value ??
              const <ProjectWithStats>[])
        p.project,
    ];
    final result = await showTaskEditorSheet(
      context,
      task: task,
      projects: projects,
    );
    if (result == null) return;
    try {
      await ref.read(todayRepositoryProvider).updateTask(
            taskId: task.id,
            title: result.title,
            projectId: result.projectId,
            clearProjectId: result.projectId == null,
            estimatedMinutes: result.estimatedMinutes,
            customPomodoroMin: result.customPomodoroMin,
            clearCustomPomodoroMin: result.customPomodoroMin == null,
            priority: result.priority,
            note: result.note,
            clearNote: result.note == null,
          );
      if (result.rescheduleDate != null &&
          result.rescheduleDate != task.date) {
        await ref.read(todayRepositoryProvider).rescheduleTaskDate(
              taskId: task.id,
              targetDate: result.rescheduleDate!,
            );
      }
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (mounted) {
        setState(() {
          _searchFuture = _runSearch(_debouncedQuery);
        });
      }
    } on FrozenDayException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
    }
  }

  Future<void> _onTapLog(DailyLog log) async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(log.date),
        content: SingleChildScrollView(
          child: SelectableText(log.notesText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(),
            child: Text(l10n.timerCloseButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchTitle),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(tokens.pagePadding),
                child: DelayedFocusField(
                  delay: const Duration(milliseconds: 260),
                  builder: (_, focusNode) => TextField(
                    controller: _queryCtrl,
                    focusNode: focusNode,
                    autofocus: false,
                    decoration: InputDecoration(
                      hintText: l10n.searchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(tokens.cardRadius),
                      ),
                    ),
                    onChanged: _onQueryChanged,
                  ),
                ),
              ),
              Expanded(
                child: _debouncedQuery.isEmpty
                    ? Center(child: Text(l10n.searchEmptyPrompt))
                    : FutureBuilder<_SearchResults>(
                        future: _searchFuture,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final res = snapshot.data!;
                          if (res.isEmpty) {
                            return Center(child: Text(l10n.searchNoResults));
                          }

                          return ListView(
                            padding: EdgeInsets.all(tokens.pagePadding),
                            children: [
                              if (res.tasks.isNotEmpty) ...[
                                Text(
                                  l10n.todayTasksSectionTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final t in res.tasks)
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      title: Text(t.title),
                                      subtitle: Text(t.date ?? ''),
                                      onTap: () => _onTapTask(t),
                                      trailing: t.isCompleted
                                          ? Icon(
                                              Icons.check_circle_rounded,
                                              color: tokens.successColor,
                                            )
                                          : Builder(
                                              builder: (btnCtx) {
                                                final activeTimer = ref.watch(
                                                  timerControllerProvider
                                                      .select(
                                                    (s) => (
                                                      active: s.status ==
                                                              TimerStatus
                                                                  .running ||
                                                          s.status ==
                                                              TimerStatus
                                                                  .paused,
                                                      taskId: s.taskId,
                                                    ),
                                                  ),
                                                );
                                                final blocked =
                                                    activeTimer.active &&
                                                        activeTimer.taskId !=
                                                            t.id;
                                                return IconButton(
                                                  tooltip: blocked
                                                      ? l10n
                                                          .timerStopFirstToSwitchTask
                                                      : l10n.todayStartPomodoro,
                                                  icon: Icon(
                                                    Icons.play_arrow_rounded,
                                                    color: blocked
                                                        ? theme.disabledColor
                                                        : null,
                                                  ),
                                                  onPressed: blocked
                                                      ? null
                                                      : () async {
                                                          final allowed = await ref
                                                              .read(
                                                                timerControllerProvider
                                                                    .notifier,
                                                              )
                                                              .startOrSwitchTask(
                                                                taskId: t.id,
                                                                taskTitle:
                                                                    t.title,
                                                                projectId:
                                                                    t.projectId,
                                                                customPomodoroMin:
                                                                    t.customPomodoroMin,
                                                              );
                                                          if (!btnCtx.mounted) {
                                                            return;
                                                          }
                                                          if (!allowed) {
                                                            ScaffoldMessenger
                                                                .of(btnCtx)
                                                              ..clearSnackBars()
                                                              ..showSnackBar(
                                                                SnackBar(
                                                                  content: Text(
                                                                    l10n.timerStopFirstToSwitchTask,
                                                                  ),
                                                                ),
                                                              );
                                                            return;
                                                          }
                                                          Navigator.of(btnCtx)
                                                              .push(
                                                            MaterialPageRoute<
                                                                void>(
                                                              builder: (_) =>
                                                                  const FocusTimerScreen(),
                                                            ),
                                                          );
                                                        },
                                                );
                                              },
                                            ),
                                    ),
                                  ),
                                SizedBox(height: tokens.itemSpacing),
                              ],
                              if (res.inboxItems.isNotEmpty) ...[
                                Text(
                                  l10n.hubSmartInbox,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final item in res.inboxItems)
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      title: Text(item.title),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                      ),
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => const InboxScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                SizedBox(height: tokens.itemSpacing),
                              ],
                              if (res.logs.isNotEmpty) ...[
                                Text(
                                  l10n.todayNotesTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final l in res.logs)
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      title: Text(l.date),
                                      subtitle: Text(
                                        l.notesText,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      onTap: () => _onTapLog(l),
                                    ),
                                  ),
                              ],
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchResults {
  const _SearchResults({
    required this.tasks,
    required this.inboxItems,
    required this.logs,
  });

  final List<TaskItem> tasks;
  final List<TaskItem> inboxItems;
  final List<DailyLog> logs;

  bool get isEmpty => tasks.isEmpty && inboxItems.isEmpty && logs.isEmpty;
}
