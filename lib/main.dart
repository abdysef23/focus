import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/l10n/locale_provider.dart';
import 'core/theme/design_directions.dart';
import 'core/theme/theme_mode_provider.dart';
import 'data/local/database.dart';
import 'data/local/local_backup_service.dart';
import 'data/local/pre_migration_safety.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/shell/app_shell.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final prefs = await SharedPreferences.getInstance();

  AsyncValue<BackupArtifacts?> initialMigrationState;
  try {
    final backupResult = await PreMigrationSafety.ensureBackupBeforeOpen(
      targetSchemaVersion: AppDatabase.currentSchemaVersion,
    );
    initialMigrationState = AsyncData<BackupArtifacts?>(backupResult);
  } catch (err, st) {
    initialMigrationState = AsyncError<BackupArtifacts?>(err, st);
  }

  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
    } catch (e) {
      debugPrint('Supabase initialization failed (offline/guest mode): $e');
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialPreMigrationStateProvider.overrideWithValue(initialMigrationState),
      ],
      child: const MuhasabatApp(),
    ),
  );
}

class MuhasabatApp extends ConsumerWidget {
  const MuhasabatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final directionIndex = ref.watch(designDirectionProvider);
    final onboardingCompleted = ref.watch(onboardingCompletedProvider);
    final spec = kDesignDirections[directionIndex];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: spec.buildTheme(Brightness.light),
      darkTheme: spec.buildTheme(Brightness.dark),
      themeMode: themeMode,
      home: _StartupMigrationGate(
        child: onboardingCompleted ? const AppShell() : const OnboardingScreen(),
      ),
    );
  }
}

/// Ensures pre-upgrade local backup completes cleanly BEFORE Drift opens.
/// On backup failure, halts DB initialization and offers a Retry control.
class _StartupMigrationGate extends ConsumerWidget {
  const _StartupMigrationGate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safetyAsync = ref.watch(preMigrationSafetyProvider);

    return safetyAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) {
        final l10n = AppLocalizations.of(context);
        final theme = Theme.of(context);
        final tokens = theme.extension<AppDesignTokens>()!;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: EdgeInsets.all(tokens.pagePadding),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding * 1.25),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 48,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.migrationBackupFailedTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.migrationBackupFailedBody(err.toString()),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => ref
                                .read(preMigrationSafetyProvider.notifier)
                                .retry(),
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(l10n.retryAction),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      data: (_) => child,
    );
  }
}
