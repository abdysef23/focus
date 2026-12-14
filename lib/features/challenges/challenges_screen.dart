import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/repositories/challenges_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../shared/keyboard_spacer.dart';
import '../today/today_providers.dart';
import 'challenge_detail_screen.dart';
import 'challenges_providers.dart';

class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final todayAsync = ref.watch(logicalTodayProvider);

    return todayAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (todayDate) {
        final summaryAsync = ref.watch(challengesSummaryProvider(todayDate));
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openCreateDialog(context, ref, todayDate),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.challengesAddButton),
          ),
          body: summaryAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text(err.toString())),
            data: (items) {
              if (items.isEmpty) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: EdgeInsets.all(tokens.pagePadding),
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding * 1.5),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.emoji_events_outlined,
                                size: 48,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.challengesEmptyTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.challengesEmptySubtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      tokens.pagePadding,
                      tokens.pagePadding,
                      tokens.pagePadding,
                      96,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: tokens.itemSpacing),
                    itemBuilder: (context, index) {
                      final entry = items[index];
                      final challenge = entry.challenge;
                      final todayLog = entry.logs
                          .where((l) => l.date == todayDate)
                          .firstOrNull;
                      final avgText = entry.averageScore == null
                          ? '—'
                          : entry.averageScore!.toStringAsFixed(1);

                      return Card(
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(tokens.cardRadius),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ChallengeDetailScreen(
                                challengeId: challenge.id,
                                todayDate: todayDate,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(tokens.cardPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        challenge.title,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: (challenge.isActive
                                                ? tokens.successColor
                                                : theme.colorScheme
                                                    .onSurfaceVariant)
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(
                                          tokens.chipRadius,
                                        ),
                                      ),
                                      child: Text(
                                        challenge.isActive
                                            ? l10n.challengesActiveStatus
                                            : l10n.challengesPausedStatus,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: challenge.isActive
                                              ? tokens.successColor
                                              : theme
                                                  .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      '${challenge.startDate} → ${challenge.endDate}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: tokens.itemSpacing * 0.75),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _Badge(
                                      icon: Icons.local_fire_department_rounded,
                                      color: tokens.streakColor,
                                      text: l10n.todayStreakLabel(
                                        entry.currentStreak,
                                      ),
                                    ),
                                    _Badge(
                                      icon: Icons.analytics_outlined,
                                      color: theme.colorScheme.primary,
                                      text: l10n.challengesAverageLabel(avgText),
                                    ),
                                    if (todayLog != null)
                                      _Badge(
                                        icon: Icons.star_rounded,
                                        color: tokens.successColor,
                                        text: '${todayLog.score} / 10',
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openCreateDialog(
    BuildContext context,
    WidgetRef ref,
    String todayDate,
  ) async {
    final settings = await ref.read(todayRepositoryProvider).ensureSettings();
    if (!context.mounted) return;
    final draft = await showDialog<_ChallengeDraft>(
      context: context,
      builder: (_) => _CreateChallengeDialog(
        defaultThreshold: settings.streakThresholdDefault,
      ),
    );
    if (draft == null || !context.mounted) return;
    await ref.read(challengesRepositoryProvider).createChallenge(
          title: draft.title,
          startDate: todayDate,
          endDate: LogicalDate.addDays(todayDate, draft.durationDays - 1),
          streakThreshold: draft.threshold,
        );
    if (context.mounted) {
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.chipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeDraft {
  const _ChallengeDraft({
    required this.title,
    required this.durationDays,
    required this.threshold,
  });

  final String title;
  final int durationDays;
  final int threshold;
}

class _CreateChallengeDialog extends StatefulWidget {
  const _CreateChallengeDialog({required this.defaultThreshold});

  final int defaultThreshold;

  @override
  State<_CreateChallengeDialog> createState() => _CreateChallengeDialogState();
}

class _CreateChallengeDialogState extends State<_CreateChallengeDialog> {
  final _titleController = TextEditingController();
  int _durationDays = 30;
  late double _threshold;

  @override
  void initState() {
    super.initState();
    _threshold = widget.defaultThreshold.toDouble();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.challengesDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DelayedFocusField(
              delay: const Duration(milliseconds: 220),
              builder: (_, focusNode) => TextField(
                controller: _titleController,
                focusNode: focusNode,
                autofocus: false,
                decoration: InputDecoration(hintText: l10n.challengesTitleHint),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.challengesDurationDaysLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final days in [7, 14, 30, 40, 90])
                  ChoiceChip(
                    selected: _durationDays == days,
                    label: Text('$days'),
                    onSelected: (_) => setState(() => _durationDays = days),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(l10n.challengesThresholdLabel)),
                Text('${_threshold.round()} / 10'),
              ],
            ),
            Slider(
              value: _threshold,
              min: 0,
              max: 10,
              divisions: 10,
              label: '${_threshold.round()}',
              onChanged: (v) => setState(() => _threshold = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () {
            final title = _titleController.text.trim();
            if (title.isEmpty) return;
            Navigator.of(context).pop(
              _ChallengeDraft(
                title: title,
                durationDays: _durationDays,
                threshold: _threshold.round(),
              ),
            );
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}
