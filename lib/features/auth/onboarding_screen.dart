import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/challenges_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../l10n/app_localizations.dart';
import 'auth_dialog.dart';

const String _onboardingPrefKey = 'onboarding_completed';

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_onboardingPrefKey) ?? false;
  }

  Future<void> markCompleted() async {
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_onboardingPrefKey, true);
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  int _weekStartDay = 6; // Saturday default
  int _dayCutoffHour = 4;
  final _recurringController = TextEditingController();
  final _challengeController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _recurringController.dispose();
    _challengeController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);

    final todayRepo = ref.read(todayRepositoryProvider);
    await todayRepo.updateSettings(
      weekStartDay: _weekStartDay,
      dayCutoffHour: _dayCutoffHour,
    );
    final todayDate = await todayRepo.computeLogicalToday();

    final recurringTitle = _recurringController.text.trim();
    if (recurringTitle.isNotEmpty) {
      await todayRepo.createRecurringTemplate(
        title: recurringTitle,
        daysOfWeek: const [1, 2, 3, 4, 5, 6, 7],
        currentTodayDate: todayDate,
      );
    }

    final challengeTitle = _challengeController.text.trim();
    if (challengeTitle.isNotEmpty) {
      await ref.read(challengesRepositoryProvider).createChallenge(
            title: challengeTitle,
            startDate: todayDate,
            endDate: LogicalDate.addDays(todayDate, 29),
          );
    }

    await ref.read(onboardingCompletedProvider.notifier).markCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final auth = ref.watch(authControllerProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          TextButton.icon(
            onPressed: () => ref.read(localeProvider.notifier).toggleLocale(),
            icon: const Icon(Icons.translate_rounded, size: 18),
            label: Text(
              locale.languageCode == 'ar'
                  ? l10n.languageShortEn
                  : l10n.languageShortAr,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(tokens.pagePadding),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding * 1.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(
                      value: (_step + 1) / 3,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 20),
                    if (_step == 0) ...[
                      Icon(
                        Icons.balance_rounded,
                        size: 44,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.onboardingStep1Title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.onboardingStep1Subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      if (auth.isAuthenticated && auth.email != null)
                        Container(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          decoration: BoxDecoration(
                            color: tokens.successColor.withValues(alpha: 0.12),
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                          ),
                          child: Text(
                            l10n.authSignedInAs(auth.email!),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: tokens.successColor,
                            ),
                          ),
                        )
                      else ...[
                        FilledButton.icon(
                          onPressed: () async {
                            final ok = await showAuthDialog(context);
                            if (ok && mounted) {
                              setState(() => _step = 1);
                            }
                          },
                          icon: const Icon(Icons.login_rounded),
                          label: Text(l10n.authSignInToSyncButton),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => setState(() => _step = 1),
                          child: Text(l10n.onboardingContinueOffline),
                        ),
                      ],
                    ] else if (_step == 1) ...[
                      Text(
                        l10n.onboardingStep2Title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.onboardingStep2Subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: Text(l10n.settingsWeekStartLabel)),
                          DropdownButton<int>(
                            value: _weekStartDay,
                            items: [
                              for (final d in [6, 7, 1, 2, 3, 4, 5])
                                DropdownMenuItem<int>(
                                  value: d,
                                  child: Text(_fullWeekdayLabel(l10n, d)),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _weekStartDay = v);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: Text(l10n.settingsDayCutoffLabel)),
                          DropdownButton<int>(
                            value: _dayCutoffHour,
                            items: [
                              for (var h = 0; h < 24; h++)
                                DropdownMenuItem<int>(
                                  value: h,
                                  child:
                                      Text('${h.toString().padLeft(2, '0')}:00'),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _dayCutoffHour = v);
                            },
                          ),
                        ],
                      ),
                    ] else ...[
                      Text(
                        l10n.onboardingStep3Title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.onboardingStep3Subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _recurringController,
                        decoration: InputDecoration(
                          hintText: l10n.onboardingFirstRecurringHint,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _challengeController,
                        decoration: InputDecoration(
                          hintText: l10n.onboardingFirstChallengeHint,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_step > 0)
                          TextButton(
                            onPressed: _saving
                                ? null
                                : () => setState(() => _step -= 1),
                            child: Text(l10n.onboardingBackButton),
                          )
                        else
                          const SizedBox.shrink(),
                        if (_step < 2)
                          FilledButton(
                            onPressed: () => setState(() => _step += 1),
                            child: Text(l10n.onboardingNextButton),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _saving ? null : _finish,
                            icon: const Icon(Icons.check_rounded),
                            label: Text(l10n.onboardingFinishButton),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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
