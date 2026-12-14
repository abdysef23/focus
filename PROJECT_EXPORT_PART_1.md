# Project Code Export for AI Review (Part 1 of 3)

## Overview & Context for Reviewer
- **Project:** Muhasabat Al-Nafs (محاسبة النفس) — Flutter cross-platform productivity, focus timer, and self-accountability app.
- **Tech Stack:** Flutter (Material 3 / material_ui), Riverpod, Drift (SQLite local-first), Supabase (cloud sync via batched RPCs), lutter_localizations (AR RTL + EN LTR).
- **Note on Generated Files:** Drift generated files (*.g.dart) are excluded from this export to keep it readable; lib/data/local/database.dart contains the full schema and migrations.
- **Latest Verification:** lutter analyze passed with 0 issues; lutter test passed 86/86 tests.

## Directory Tree (lib/)
`	ext
lib/
├── core/
│   ├── audio/
│   │   └── audio_service.dart
│   ├── config/
│   │   └── supabase_config.dart
│   ├── l10n/
│   │   └── locale_provider.dart
│   ├── theme/
│   │   ├── design_directions.dart
│   │   ├── project_visuals.dart
│   │   └── theme_mode_provider.dart
│   └── utils/
│       ├── daily_capacity_math.dart
│       ├── deterministic_uuid.dart
│       ├── logical_date.dart
│       ├── notes_helper.dart
│       ├── notes_merge_helper.dart
│       ├── pomodoro_math.dart
│       ├── utc_time.dart
│       └── waste_reason_helper.dart
├── data/
│   ├── local/
│   │   ├── database.dart
│   │   ├── database.g.dart
│   │   ├── database_provider.dart
│   │   ├── local_backup_service.dart
│   │   └── pre_migration_safety.dart
│   ├── repositories/
│   │   ├── analytics_repository.dart
│   │   ├── auth_repository.dart
│   │   ├── calendar_events_repository.dart
│   │   ├── challenges_repository.dart
│   │   ├── inbox_repository.dart
│   │   ├── pomodoro_repository.dart
│   │   ├── projects_repository.dart
│   │   └── today_repository.dart
│   └── sync/
│       └── sync_service.dart
├── features/
│   ├── analytics/
│   │   └── analytics_screen.dart
│   ├── auth/
│   │   ├── auth_dialog.dart
│   │   └── onboarding_screen.dart
│   ├── challenges/
│   │   ├── challenge_detail_screen.dart
│   │   ├── challenges_providers.dart
│   │   └── challenges_screen.dart
│   ├── events/
│   │   └── events_screen.dart
│   ├── goals/
│   │   └── goals_screen.dart
│   ├── hub/
│   │   ├── inbox_screen.dart
│   │   └── tasks_hub_screen.dart
│   ├── planning/
│   │   ├── widgets/
│   │   │   └── visual_calendar_grid.dart
│   │   └── planning_screen.dart
│   ├── recurring/
│   │   └── recurring_tasks_screen.dart
│   ├── search/
│   │   └── search_screen.dart
│   ├── settings/
│   │   └── settings_screen.dart
│   ├── shared/
│   │   ├── quick_add_sheet.dart
│   │   └── task_move_helper.dart
│   ├── shell/
│   │   └── app_shell.dart
│   ├── timer/
│   │   ├── focus_timer_screen.dart
│   │   ├── mini_timer_pill.dart
│   │   ├── timer_background_service.dart
│   │   └── timer_controller.dart
│   └── today/
│       ├── widgets/
│       │   ├── evening_closure_wizard.dart
│       │   ├── numbered_notes_card.dart
│       │   ├── today_header_card.dart
│       │   ├── today_sheets.dart
│       │   └── weekly_review_sheet.dart
│       ├── today_providers.dart
│       └── today_screen.dart
├── l10n/
│   ├── app_ar.arb
│   ├── app_en.arb
│   ├── app_localizations.dart
│   ├── app_localizations_ar.dart
│   └── app_localizations_en.dart
└── main.dart
`

---
## pubspec.yaml
- **Path:** pubspec.yaml

`yaml
name: muhasabat_al_nafs
description: "A new Flutter project."
# The following line prevents the package from being accidentally published to
# pub.dev using `flutter pub publish`. This is preferred for private packages.
publish_to: 'none' # Remove this line if you wish to publish to pub.dev

# The following defines the version and build number for your application.
# A version number is three numbers separated by dots, like 1.2.43
# followed by an optional build number separated by a +.
# Both the version and the builder number may be overridden in flutter
# build by specifying --build-name and --build-number, respectively.
# In Android, build-name is used as versionName while build-number used as versionCode.
# Read more about Android versioning at https://developer.android.com/studio/publish/versioning
# In iOS, build-name is used as CFBundleShortVersionString while build-number is used as CFBundleVersion.
# Read more about iOS versioning at
# https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html
# In Windows, build-name is used as the major, minor, and patch parts
# of the product and file versions while build-number is used as the build suffix.
version: 1.0.0+1

environment:
  sdk: ^3.14.0

# Dependencies specify other packages that your package needs in order to work.
# To automatically upgrade your package dependencies to the latest versions
# consider running `flutter pub upgrade --major-versions`. Alternatively,
# dependencies can be manually updated by changing the version numbers below to
# the latest version available on pub.dev. To see which dependencies have newer
# versions available, run `flutter pub outdated`.
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.1.0

  # The following adds the Cupertino Icons font to your application.
  # Use with the CupertinoIcons class for iOS style icons.
  cupertino_icons: ^1.0.8
  flutter_localizations:
    sdk: flutter
  intl: ^0.20.3
  flutter_riverpod: ^3.5.0
  shared_preferences: ^2.5.6
  drift: ^2.36.0
  drift_flutter: ^0.3.1
  sqlite3: ^3.9.3
  sqlite3_flutter_libs: ^0.6.0+eol
  path_provider: ^2.1.6
  path: ^1.9.1
  uuid: ^4.7.0
  supabase_flutter: ^2.18.4
  google_fonts: ^9.0.0
  image_picker: ^1.2.4
  audioplayers: ^6.8.1
  audio_session: ^0.2.4

dev_dependencies:
  flutter_test:
    sdk: flutter

  # The "flutter_lints" package below contains a set of recommended lints to
  # encourage good coding practices. The lint set provided by the package is
  # activated in the `analysis_options.yaml` file located at the root of your
  # package. See that file for information about deactivating specific lint
  # rules and activating additional ones.
  flutter_lints: ^6.0.0
  drift_dev: ^2.36.0
  build_runner: ^2.17.1

# For information on the generic Dart part of this file, see the
# following page: https://dart.dev/tools/pub/pubspec

# The following section is specific to Flutter packages.
flutter:
  generate: true
  uses-material-design: true

  assets:
    - assets/fonts/
    - assets/audio/
    - assets/backgrounds/

  fonts:
    - family: IBM Plex Sans Arabic
      fonts:
        - asset: assets/fonts/IBMPlexSansArabic-Regular.ttf
          weight: 400
        - asset: assets/fonts/IBMPlexSansArabic-Bold.ttf
          weight: 700
    - family: Cairo
      fonts:
        - asset: assets/fonts/Cairo-Regular.ttf
    - family: Tajawal
      fonts:
        - asset: assets/fonts/Tajawal-Regular.ttf
          weight: 400
        - asset: assets/fonts/Tajawal-Bold.ttf
          weight: 700

  # To add assets to your application, add an assets section, like this:
  # assets:
  #   - images/a_dot_burr.jpeg
  #   - images/a_dot_ham.jpeg

  # An image asset can refer to one or more resolution-specific "variants", see
  # https://flutter.dev/to/resolution-aware-images

  # For details regarding adding assets from package dependencies, see
  # https://flutter.dev/to/asset-from-package

  # To add custom fonts to your application, add a fonts section here,
  # in this "flutter" section. Each entry in this list should have a
  # "family" key with the font family name, and a "fonts" key with a
  # list giving the asset and other descriptors for the font. For
  # example:
  # fonts:
  #   - family: Schyler
  #     fonts:
  #       - asset: fonts/Schyler-Regular.ttf
  #       - asset: fonts/Schyler-Italic.ttf
  #         style: italic
  #   - family: Trajan Pro
  #     fonts:
  #       - asset: fonts/TrajanPro.ttf
  #       - asset: fonts/TrajanPro_Bold.ttf
  #         weight: 700
  #
  # For details regarding fonts from package dependencies,
  # see https://flutter.dev/to/font-from-package

`

---

## l10n.yaml
- **Path:** l10n.yaml

`yaml
arb-dir: lib/l10n
template-arb-file: app_ar.arb
output-localization-file: app_localizations.dart
nullable-getter: false

`

---

## analysis_options.yaml
- **Path:** analysis_options.yaml

`yaml
# This file configures the analyzer, which statically analyzes Dart code to
# check for errors, warnings, and lints.
#
# The issues identified by the analyzer are surfaced in the UI of Dart-enabled
# IDEs (https://dart.dev/tools#ides-and-editors). The analyzer can also be
# invoked from the command line by running `flutter analyze`.

# The following line activates a set of recommended lints for Flutter apps,
# packages, and plugins designed to encourage good coding practices.
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - build/**
    - android/**
    - windows/**
    - linux/**
    - lib/l10n/app_localizations*.dart
    - lib/**/*.g.dart
    - web/**

linter:
  # The lint rules applied to this project can be customized in the
  # section below to disable rules from the `package:flutter_lints/flutter.yaml`
  # included above or to enable additional rules. A list of all available lints
  # and their documentation is published at https://dart.dev/lints.
  #
  # Instead of disabling a lint rule for the entire project in the
  # section below, it can also be suppressed for a single line of code
  # or a specific dart file by using the `// ignore: name_of_lint` and
  # `// ignore_for_file: name_of_lint` syntax on the line or in the file
  # producing the lint.
  rules:
    # avoid_print: false  # Uncomment to disable the `avoid_print` rule
    # prefer_single_quotes: true  # Uncomment to enable the `prefer_single_quotes` rule

# Additional information about this file can be found at
# https://dart.dev/guides/language/analysis-options

`

---

## lib/main.dart
- **Path:** lib/main.dart

`dart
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

`

---

## lib/core/audio/audio_service.dart
- **Path:** lib/core/audio/audio_service.dart

`dart
import 'dart:async';
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart' as audio_session;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/locale_provider.dart';

enum WhiteNoiseTrack {
  off,
  rain,
  wind,
  brown,
  cafe;

  String? get assetSubpath => switch (this) {
        WhiteNoiseTrack.off => null,
        WhiteNoiseTrack.rain => 'audio/gentle_rain.wav',
        WhiteNoiseTrack.wind => 'audio/forest_wind.wav',
        WhiteNoiseTrack.brown => 'audio/brown_noise.wav',
        WhiteNoiseTrack.cafe => 'audio/warm_ambience.wav',
      };

  static WhiteNoiseTrack fromKey(String? key) {
    for (final v in values) {
      if (v.name == key) return v;
    }
    return WhiteNoiseTrack.off;
  }
}

/// Swappable audio abstraction for ambient white noise playback.
///
/// Wrapped behind a clean interface so UI and state management remain
/// independent of the underlying audio plugin (or mocked cleanly in tests).
abstract interface class AudioService {
  Future<void> playLoop(WhiteNoiseTrack track, {required double volume});
  Future<void> setVolume(double volume);
  Future<void> stop();
  Future<void> dispose();
}

/// Production implementation powered by `audioplayers` and `audio_session`
/// for seamless 30-60s local looping with Android/iOS Audio Focus ducking.
class AppAudioService implements AudioService {
  AppAudioService({
    AudioPlayer? player,
    this.onInterruptionPause,
    this.onInterruptionResume,
    @visibleForTesting this.onApplyVolume,
  }) : _injectedPlayer = player;

  final AudioPlayer? _injectedPlayer;
  AudioPlayer? _playerInstance;
  final void Function()? onInterruptionPause;
  final void Function()? onInterruptionResume;
  @visibleForTesting
  final Future<void> Function(double volume)? onApplyVolume;

  AudioPlayer get _player => _playerInstance ??= (_injectedPlayer ?? AudioPlayer());

  Future<void> _applyPlayerVolume(double volume) {
    final clamped = volume.clamp(0.0, 1.0);
    if (onApplyVolume != null) {
      return onApplyVolume!(clamped);
    }
    return _player.setVolume(clamped);
  }

  audio_session.AudioSession? _session;
  StreamSubscription<audio_session.AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;
  bool _initialized = false;
  bool _pausedByInterruption = false;
  bool _ducked = false;
  double _userVolume = 0.6;

  @visibleForTesting
  Future<void> handleInterruptionEvent(
    audio_session.AudioInterruptionEvent event,
  ) async {
    if (event.begin) {
      if (event.type == audio_session.AudioInterruptionType.pause ||
          event.type == audio_session.AudioInterruptionType.unknown) {
        _pausedByInterruption = true;
        await _player.pause();
        onInterruptionPause?.call();
      } else if (event.type == audio_session.AudioInterruptionType.duck) {
        _ducked = true;
        await _applyPlayerVolume(math.min(_userVolume, 0.2));
      }
    } else {
      if (_pausedByInterruption &&
          event.type == audio_session.AudioInterruptionType.pause) {
        _pausedByInterruption = false;
        await _player.resume();
        onInterruptionResume?.call();
      } else if (_ducked &&
          event.type == audio_session.AudioInterruptionType.duck) {
        _ducked = false;
        await _applyPlayerVolume(_userVolume);
      }
    }
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    await _player.setReleaseMode(ReleaseMode.loop);

    try {
      final session = await audio_session.AudioSession.instance;
      _session = session;
      await session.configure(
        audio_session.AudioSessionConfiguration(
          avAudioSessionCategory: audio_session.AVAudioSessionCategory.playback,
          avAudioSessionCategoryOptions:
              audio_session.AVAudioSessionCategoryOptions.mixWithOthers,
          avAudioSessionMode: audio_session.AVAudioSessionMode.defaultMode,
          androidAudioAttributes: const audio_session.AndroidAudioAttributes(
            contentType: audio_session.AndroidAudioContentType.music,
            usage: audio_session.AndroidAudioUsage.media,
          ),
          androidAudioFocusGainType:
              audio_session.AndroidAudioFocusGainType.gainTransientMayDuck,
        ),
      );
      _interruptionSub = session.interruptionEventStream.listen((event) {
        unawaited(handleInterruptionEvent(event));
      });
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        unawaited(stop());
      });
    } catch (_) {
      // Desktop platforms without audio_session handlers degrade gracefully.
    }
  }

  @override
  Future<void> playLoop(
    WhiteNoiseTrack track, {
    required double volume,
  }) async {
    final subpath = track.assetSubpath;
    if (subpath == null) {
      await stop();
      return;
    }
    _userVolume = volume.clamp(0.0, 1.0);
    _ducked = false;
    await _ensureInitialized();
    try {
      await _session?.setActive(true);
    } catch (_) {}
    await _player.setReleaseMode(ReleaseMode.loop);
    await _applyPlayerVolume(_userVolume);
    await _player.play(AssetSource(subpath));
  }

  @override
  Future<void> setVolume(double volume) async {
    _userVolume = volume.clamp(0.0, 1.0);
    final effective = _ducked ? math.min(_userVolume, 0.2) : _userVolume;
    await _applyPlayerVolume(effective);
  }

  @override
  Future<void> stop() async {
    _pausedByInterruption = false;
    _ducked = false;
    await _playerInstance?.stop();
    try {
      await _session?.setActive(false);
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    await _interruptionSub?.cancel();
    await _noisySub?.cancel();
    await _playerInstance?.dispose();
  }
}

/// Safe no-op [AudioService] used in unit/widget tests or platforms without audio.
class NoopAudioService implements AudioService {
  WhiteNoiseTrack? lastTrack;
  double lastVolume = 0.0;
  int playCalls = 0;
  int stopCalls = 0;

  @override
  Future<void> playLoop(WhiteNoiseTrack track, {required double volume}) async {
    playCalls++;
    lastTrack = track;
    lastVolume = volume;
  }

  @override
  Future<void> setVolume(double volume) async {
    lastVolume = volume;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    lastTrack = WhiteNoiseTrack.off;
  }

  @override
  Future<void> dispose() async {}
}

class WhiteNoiseState {
  const WhiteNoiseState({
    required this.track,
    required this.volume,
    required this.isPlaying,
  });

  final WhiteNoiseTrack track;
  final double volume;
  final bool isPlaying;

  WhiteNoiseState copyWith({
    WhiteNoiseTrack? track,
    double? volume,
    bool? isPlaying,
  }) {
    return WhiteNoiseState(
      track: track ?? this.track,
      volume: volume ?? this.volume,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}

class WhiteNoiseController extends Notifier<WhiteNoiseState> {
  static const _prefsTrackKey = 'timer_white_noise_track';
  static const _prefsVolumeKey = 'timer_white_noise_volume';

  @override
  WhiteNoiseState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedTrack = WhiteNoiseTrack.fromKey(prefs.getString(_prefsTrackKey));
    final savedVolume =
        (prefs.getDouble(_prefsVolumeKey) ?? 0.6).clamp(0.0, 1.0);
    return WhiteNoiseState(
      track: savedTrack,
      volume: savedVolume,
      isPlaying: false,
    );
  }

  AudioService get _service => ref.read(audioServiceProvider);

  Future<void> selectTrack(WhiteNoiseTrack track) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefsTrackKey, track.name);
    if (track == WhiteNoiseTrack.off) {
      await _service.stop();
      state = state.copyWith(track: track, isPlaying: false);
      return;
    }
    await _service.playLoop(track, volume: state.volume);
    state = state.copyWith(track: track, isPlaying: true);
  }

  Future<void> togglePlayback() async {
    if (state.track == WhiteNoiseTrack.off) return;
    if (state.isPlaying) {
      await _service.stop();
      state = state.copyWith(isPlaying: false);
    } else {
      await _service.playLoop(state.track, volume: state.volume);
      state = state.copyWith(isPlaying: true);
    }
  }

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble(_prefsVolumeKey, clamped);
    await _service.setVolume(clamped);
    state = state.copyWith(volume: clamped);
  }

  Future<void> stopPlayback() async {
    if (!state.isPlaying) return;
    await _service.stop();
    state = state.copyWith(isPlaying: false);
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AppAudioService();
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});

final whiteNoiseControllerProvider =
    NotifierProvider<WhiteNoiseController, WhiteNoiseState>(
  WhiteNoiseController.new,
);

`

---

## lib/core/config/supabase_config.dart
- **Path:** lib/core/config/supabase_config.dart

`dart
/// Supabase project configuration.
///
/// Defaults point to the project provisioned via Supabase MCP, and can be
/// overridden at build time using `--dart-define`.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xlgfudtdmesklnbqkota.supabase.co',
  );
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_BmfnhtTMC2ZUAXSFfCZfNw_C_zjpmF6',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}

`

---

## lib/core/l10n/locale_provider.dart
- **Path:** lib/core/l10n/locale_provider.dart

`dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _localePrefKey = 'app_locale_code';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedCode = prefs.getString(_localePrefKey);
    if (savedCode == 'en') {
      return const Locale('en');
    }
    return const Locale('ar');
  }

  Future<void> setLocale(Locale locale) async {
    if (state.languageCode == locale.languageCode) return;
    state = locale;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_localePrefKey, locale.languageCode);
  }

  Future<void> toggleLocale() async {
    final next = state.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    await setLocale(next);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

`

---

## lib/core/theme/design_directions.dart
- **Path:** lib/core/theme/design_directions.dart

`dart
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

enum AppFontFamily {
  ibmPlexSansArabic('IBM Plex Sans Arabic'),
  cairo('Cairo'),
  tajawal('Tajawal');

  const AppFontFamily(this.displayName);
  final String displayName;
}

enum DesignDensity {
  comfortable,
  balanced,
  compact,
}

@immutable
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens({
    required this.cardRadius,
    required this.chipRadius,
    required this.buttonRadius,
    required this.pagePadding,
    required this.cardPadding,
    required this.itemSpacing,
    required this.useHairlineBorder,
    required this.elevation,
    required this.successColor,
    required this.warningAmberColor,
    required this.streakColor,
    required this.subtleSurface,
    required this.borderColor,
    required this.ringTrackColor,
  });

  final double cardRadius;
  final double chipRadius;
  final double buttonRadius;
  final double pagePadding;
  final double cardPadding;
  final double itemSpacing;
  final bool useHairlineBorder;
  final double elevation;
  final Color successColor;
  final Color warningAmberColor;
  final Color streakColor;
  final Color subtleSurface;
  final Color borderColor;
  final Color ringTrackColor;

  @override
  AppDesignTokens copyWith({
    double? cardRadius,
    double? chipRadius,
    double? buttonRadius,
    double? pagePadding,
    double? cardPadding,
    double? itemSpacing,
    bool? useHairlineBorder,
    double? elevation,
    Color? successColor,
    Color? warningAmberColor,
    Color? streakColor,
    Color? subtleSurface,
    Color? borderColor,
    Color? ringTrackColor,
  }) {
    return AppDesignTokens(
      cardRadius: cardRadius ?? this.cardRadius,
      chipRadius: chipRadius ?? this.chipRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      pagePadding: pagePadding ?? this.pagePadding,
      cardPadding: cardPadding ?? this.cardPadding,
      itemSpacing: itemSpacing ?? this.itemSpacing,
      useHairlineBorder: useHairlineBorder ?? this.useHairlineBorder,
      elevation: elevation ?? this.elevation,
      successColor: successColor ?? this.successColor,
      warningAmberColor: warningAmberColor ?? this.warningAmberColor,
      streakColor: streakColor ?? this.streakColor,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      borderColor: borderColor ?? this.borderColor,
      ringTrackColor: ringTrackColor ?? this.ringTrackColor,
    );
  }

  @override
  AppDesignTokens lerp(covariant AppDesignTokens? other, double t) {
    if (other == null) return this;
    return AppDesignTokens(
      cardRadius: _lerpDouble(cardRadius, other.cardRadius, t),
      chipRadius: _lerpDouble(chipRadius, other.chipRadius, t),
      buttonRadius: _lerpDouble(buttonRadius, other.buttonRadius, t),
      pagePadding: _lerpDouble(pagePadding, other.pagePadding, t),
      cardPadding: _lerpDouble(cardPadding, other.cardPadding, t),
      itemSpacing: _lerpDouble(itemSpacing, other.itemSpacing, t),
      useHairlineBorder: t < 0.5 ? useHairlineBorder : other.useHairlineBorder,
      elevation: _lerpDouble(elevation, other.elevation, t),
      successColor: Color.lerp(successColor, other.successColor, t)!,
      warningAmberColor:
          Color.lerp(warningAmberColor, other.warningAmberColor, t)!,
      streakColor: Color.lerp(streakColor, other.streakColor, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      ringTrackColor: Color.lerp(ringTrackColor, other.ringTrackColor, t)!,
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

class DesignDirectionSpec {
  const DesignDirectionSpec({
    required this.index,
    required this.id,
    required this.fontFamily,
    required this.density,
    required this.cardRadius,
    required this.chipRadius,
    required this.buttonRadius,
    required this.useHairlineBorder,
    required this.elevation,
    required this.lightPrimary,
    required this.lightOnPrimary,
    required this.lightSecondary,
    required this.lightBackground,
    required this.lightSurface,
    required this.lightSubtleSurface,
    required this.lightOnSurface,
    required this.lightBorder,
    required this.lightSuccess,
    required this.lightWarningAmber,
    required this.lightStreak,
    required this.darkPrimary,
    required this.darkOnPrimary,
    required this.darkSecondary,
    required this.darkBackground,
    required this.darkSurface,
    required this.darkSubtleSurface,
    required this.darkOnSurface,
    required this.darkBorder,
    required this.darkSuccess,
    required this.darkWarningAmber,
    required this.darkStreak,
  });

  final int index;
  final String id;
  final AppFontFamily fontFamily;
  final DesignDensity density;
  final double cardRadius;
  final double chipRadius;
  final double buttonRadius;
  final bool useHairlineBorder;
  final double elevation;

  final Color lightPrimary;
  final Color lightOnPrimary;
  final Color lightSecondary;
  final Color lightBackground;
  final Color lightSurface;
  final Color lightSubtleSurface;
  final Color lightOnSurface;
  final Color lightBorder;
  final Color lightSuccess;
  final Color lightWarningAmber;
  final Color lightStreak;

  final Color darkPrimary;
  final Color darkOnPrimary;
  final Color darkSecondary;
  final Color darkBackground;
  final Color darkSurface;
  final Color darkSubtleSurface;
  final Color darkOnSurface;
  final Color darkBorder;
  final Color darkSuccess;
  final Color darkWarningAmber;
  final Color darkStreak;

  String localizedName(AppLocalizations l10n) => switch (index) {
        0 => l10n.dir1Name,
        1 => l10n.dir2Name,
        2 => l10n.dir3Name,
        3 => l10n.dir4Name,
        4 => l10n.dir5Name,
        5 => l10n.dir6Name,
        6 => l10n.dir7Name,
        _ => l10n.dir8Name,
      };

  String localizedTagline(AppLocalizations l10n) => switch (index) {
        0 => l10n.dir1Tagline,
        1 => l10n.dir2Tagline,
        2 => l10n.dir3Tagline,
        3 => l10n.dir4Tagline,
        4 => l10n.dir5Tagline,
        5 => l10n.dir6Tagline,
        6 => l10n.dir7Tagline,
        _ => l10n.dir8Tagline,
      };

  static final Map<(int, Brightness), ThemeData> _themeCache = {};

  ThemeData buildTheme(Brightness brightness) {
    final cached = _themeCache[(index, brightness)];
    if (cached != null) return cached;

    final isDark = brightness == Brightness.dark;
    final primary = isDark ? darkPrimary : lightPrimary;
    final onPrimary = isDark ? darkOnPrimary : lightOnPrimary;
    final secondary = isDark ? darkSecondary : lightSecondary;
    final background = isDark ? darkBackground : lightBackground;
    final surface = isDark ? darkSurface : lightSurface;
    final subtleSurface = isDark ? darkSubtleSurface : lightSubtleSurface;
    final onSurface = isDark ? darkOnSurface : lightOnSurface;
    final border = isDark ? darkBorder : lightBorder;
    final success = isDark ? darkSuccess : lightSuccess;
    final warningAmber = isDark ? darkWarningAmber : lightWarningAmber;
    final streak = isDark ? darkStreak : lightStreak;

    final pagePadding = switch (density) {
      DesignDensity.comfortable => 18.0,
      DesignDensity.balanced => 16.0,
      DesignDensity.compact => 12.0,
    };
    final cardPadding = switch (density) {
      DesignDensity.comfortable => 16.0,
      DesignDensity.balanced => 14.0,
      DesignDensity.compact => 11.0,
    };
    final itemSpacing = switch (density) {
      DesignDensity.comfortable => 12.0,
      DesignDensity.balanced => 10.0,
      DesignDensity.compact => 7.0,
    };

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primary.withValues(alpha: isDark ? 0.22 : 0.12),
      onPrimaryContainer: isDark ? primary : onSurface,
      secondary: secondary,
      onSecondary: onPrimary,
      secondaryContainer: secondary.withValues(alpha: isDark ? 0.22 : 0.14),
      onSecondaryContainer: isDark ? secondary : onSurface,
      error: warningAmber,
      onError: onPrimary,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerLowest: background,
      surfaceContainerLow: subtleSurface,
      surfaceContainer: subtleSurface,
      surfaceContainerHigh: Color.lerp(surface, primary, isDark ? 0.08 : 0.04)!,
      onSurfaceVariant: onSurface.withValues(alpha: 0.72),
      outline: border,
      outlineVariant: border.withValues(alpha: 0.6),
    );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      visualDensity: density == DesignDensity.compact
          ? VisualDensity.compact
          : VisualDensity.standard,
    );

    final textTheme = _buildBilingualTextTheme(
      baseTheme.textTheme,
      onSurface: onSurface,
    );

    final built = baseTheme.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: elevation,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: useHairlineBorder
              ? BorderSide(color: border, width: 1)
              : BorderSide.none,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(chipRadius),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius >= 16 ? 7 : 5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: elevation > 0 ? elevation + 2 : 2,
      ),
      extensions: [
        AppDesignTokens(
          cardRadius: cardRadius,
          chipRadius: chipRadius,
          buttonRadius: buttonRadius,
          pagePadding: pagePadding,
          cardPadding: cardPadding,
          itemSpacing: itemSpacing,
          useHairlineBorder: useHairlineBorder,
          elevation: elevation,
          successColor: success,
          warningAmberColor: warningAmber,
          streakColor: streak,
          subtleSurface: subtleSurface,
          borderColor: border,
          ringTrackColor: border.withValues(alpha: isDark ? 0.5 : 0.7),
        ),
      ],
    );
    _themeCache[(index, brightness)] = built;
    return built;
  }

  TextTheme _buildBilingualTextTheme(
    TextTheme base, {
    required Color onSurface,
  }) {
    return base.apply(
      fontFamily: fontFamily.displayName,
      bodyColor: onSurface,
      displayColor: onSurface,
    );
  }
}

const List<DesignDirectionSpec> kDesignDirections = [
  // 1. Paper Serenity
  DesignDirectionSpec(
    index: 0,
    id: 'paper_serenity',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.comfortable,
    cardRadius: 14,
    chipRadius: 10,
    buttonRadius: 12,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF1F4E43),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFB36B27),
    lightBackground: Color(0xFFF8F5EE),
    lightSurface: Color(0xFFFFFDF9),
    lightSubtleSurface: Color(0xFFF1ECE1),
    lightOnSurface: Color(0xFF1E2421),
    lightBorder: Color(0xFFE1D9C8),
    lightSuccess: Color(0xFF1E7A55),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFC26A1B),
    darkPrimary: Color(0xFF7FD1B9),
    darkOnPrimary: Color(0xFF0E2620),
    darkSecondary: Color(0xFFE7AD6B),
    darkBackground: Color(0xFF141311),
    darkSurface: Color(0xFF1D1B18),
    darkSubtleSurface: Color(0xFF26231E),
    darkOnSurface: Color(0xFFF1ECE2),
    darkBorder: Color(0xFF353029),
    darkSuccess: Color(0xFF5CCB9A),
    darkWarningAmber: Color(0xFFF0A74B),
    darkStreak: Color(0xFFF59E0B),
  ),
  // 2. Focus Oasis
  DesignDirectionSpec(
    index: 1,
    id: 'focus_oasis',
    fontFamily: AppFontFamily.cairo,
    density: DesignDensity.comfortable,
    cardRadius: 16,
    chipRadius: 12,
    buttonRadius: 14,
    useHairlineBorder: false,
    elevation: 1.5,
    lightPrimary: Color(0xFF0E7C66),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFC98A1C),
    lightBackground: Color(0xFFF2F7F5),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFE7F1ED),
    lightOnSurface: Color(0xFF132622),
    lightBorder: Color(0xFFD2E3DC),
    lightSuccess: Color(0xFF0E7C66),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFF4ED1B4),
    darkOnPrimary: Color(0xFF072922),
    darkSecondary: Color(0xFFF0BC5E),
    darkBackground: Color(0xFF0C1614),
    darkSurface: Color(0xFF14221F),
    darkSubtleSurface: Color(0xFF1C2E2A),
    darkOnSurface: Color(0xFFE8F3F0),
    darkBorder: Color(0xFF273F3A),
    darkSuccess: Color(0xFF4ED1B4),
    darkWarningAmber: Color(0xFFF2B04C),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 3. Crisp Horizon
  DesignDirectionSpec(
    index: 2,
    id: 'crisp_horizon',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.balanced,
    cardRadius: 10,
    chipRadius: 8,
    buttonRadius: 10,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF1D4ED8),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFF0284C7),
    lightBackground: Color(0xFFF5F7FB),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFEDF1F9),
    lightOnSurface: Color(0xFF111827),
    lightBorder: Color(0xFFD9E1EE),
    lightSuccess: Color(0xFF15803D),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFF7CA7FF),
    darkOnPrimary: Color(0xFF0A1B44),
    darkSecondary: Color(0xFF56C3F7),
    darkBackground: Color(0xFF0C111C),
    darkSurface: Color(0xFF141B2B),
    darkSubtleSurface: Color(0xFF1C253A),
    darkOnSurface: Color(0xFFEDF2FA),
    darkBorder: Color(0xFF28344E),
    darkSuccess: Color(0xFF4ADE80),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 4. Inked Midnight
  DesignDirectionSpec(
    index: 3,
    id: 'inked_midnight',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.balanced,
    cardRadius: 12,
    chipRadius: 8,
    buttonRadius: 10,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF27303F),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFD97706),
    lightBackground: Color(0xFFF4F5F7),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFE9ECEF),
    lightOnSurface: Color(0xFF161920),
    lightBorder: Color(0xFFD5DAE1),
    lightSuccess: Color(0xFF0F766E),
    lightWarningAmber: Color(0xFFC2410C),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFFE5A93B),
    darkOnPrimary: Color(0xFF1E1605),
    darkSecondary: Color(0xFF94A3B8),
    darkBackground: Color(0xFF0F1116),
    darkSurface: Color(0xFF171A21),
    darkSubtleSurface: Color(0xFF20252F),
    darkOnSurface: Color(0xFFF3F4F6),
    darkBorder: Color(0xFF2D3340),
    darkSuccess: Color(0xFF34D399),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 5. Athletic Pulse
  DesignDirectionSpec(
    index: 4,
    id: 'athletic_pulse',
    fontFamily: AppFontFamily.cairo,
    density: DesignDensity.comfortable,
    cardRadius: 18,
    chipRadius: 14,
    buttonRadius: 16,
    useHairlineBorder: false,
    elevation: 2,
    lightPrimary: Color(0xFF0F766E),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFEA580C),
    lightBackground: Color(0xFFF4F8F9),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFE6F0F0),
    lightOnSurface: Color(0xFF0F172A),
    lightBorder: Color(0xFFCBD9DC),
    lightSuccess: Color(0xFF0D9488),
    lightWarningAmber: Color(0xFFEA580C),
    lightStreak: Color(0xFFEA580C),
    darkPrimary: Color(0xFF2DD4BF),
    darkOnPrimary: Color(0xFF042F2E),
    darkSecondary: Color(0xFFFB923C),
    darkBackground: Color(0xFF0B1114),
    darkSurface: Color(0xFF131D22),
    darkSubtleSurface: Color(0xFF1B282E),
    darkOnSurface: Color(0xFFF1F5F9),
    darkBorder: Color(0xFF273840),
    darkSuccess: Color(0xFF2DD4BF),
    darkWarningAmber: Color(0xFFFB923C),
    darkStreak: Color(0xFFFB923C),
  ),
  // 6. Clay & Stone
  DesignDirectionSpec(
    index: 5,
    id: 'clay_stone',
    fontFamily: AppFontFamily.tajawal,
    density: DesignDensity.comfortable,
    cardRadius: 20,
    chipRadius: 16,
    buttonRadius: 18,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF944C36),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFF4F6B54),
    lightBackground: Color(0xFFF6F2EC),
    lightSurface: Color(0xFFFFFCF8),
    lightSubtleSurface: Color(0xFFEDE6DC),
    lightOnSurface: Color(0xFF261F1B),
    lightBorder: Color(0xFFDFD5C7),
    lightSuccess: Color(0xFF3E6B48),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFB85C38),
    darkPrimary: Color(0xFFE09780),
    darkOnPrimary: Color(0xFF2D140C),
    darkSecondary: Color(0xFF8DB393),
    darkBackground: Color(0xFF171412),
    darkSurface: Color(0xFF211C19),
    darkSubtleSurface: Color(0xFF2B2521),
    darkOnSurface: Color(0xFFF4EDE4),
    darkBorder: Color(0xFF3B332E),
    darkSuccess: Color(0xFF7EC18B),
    darkWarningAmber: Color(0xFFF0A74B),
    darkStreak: Color(0xFFE99A73),
  ),
  // 7. Compact Ledger
  DesignDirectionSpec(
    index: 6,
    id: 'compact_ledger',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.compact,
    cardRadius: 6,
    chipRadius: 4,
    buttonRadius: 6,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF0F766E),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFF475569),
    lightBackground: Color(0xFFF8FAFC),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFF1F5F9),
    lightOnSurface: Color(0xFF0F172A),
    lightBorder: Color(0xFFCBD5E1),
    lightSuccess: Color(0xFF15803D),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFF5EEAD4),
    darkOnPrimary: Color(0xFF042F2E),
    darkSecondary: Color(0xFF94A3B8),
    darkBackground: Color(0xFF0F1216),
    darkSurface: Color(0xFF161B22),
    darkSubtleSurface: Color(0xFF1E242D),
    darkOnSurface: Color(0xFFE2E8F0),
    darkBorder: Color(0xFF2D3542),
    darkSuccess: Color(0xFF4ADE80),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 8. Emerald & Gold
  DesignDirectionSpec(
    index: 7,
    id: 'emerald_gold',
    fontFamily: AppFontFamily.cairo,
    density: DesignDensity.balanced,
    cardRadius: 14,
    chipRadius: 10,
    buttonRadius: 12,
    useHairlineBorder: true,
    elevation: 0.5,
    lightPrimary: Color(0xFF14532D),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFA8781C),
    lightBackground: Color(0xFFFBF9F3),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFF2EFE5),
    lightOnSurface: Color(0xFF15221B),
    lightBorder: Color(0xFFE0DAC9),
    lightSuccess: Color(0xFF15803D),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFB48327),
    darkPrimary: Color(0xFF6EE7B7),
    darkOnPrimary: Color(0xFF052E16),
    darkSecondary: Color(0xFFE5B85C),
    darkBackground: Color(0xFF0C1611),
    darkSurface: Color(0xFF13221B),
    darkSubtleSurface: Color(0xFF1A2E25),
    darkOnSurface: Color(0xFFECF3EE),
    darkBorder: Color(0xFF274034),
    darkSuccess: Color(0xFF6EE7B7),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFE5B85C),
  ),
];

`

---

## lib/core/theme/project_visuals.dart
- **Path:** lib/core/theme/project_visuals.dart

`dart
import 'package:material_ui/material_ui.dart';

abstract final class ProjectVisuals {
  static const List<String> colorHexPalette = [
    '#1F4E43',
    '#B36B27',
    '#1D4ED8',
    '#0E7C66',
    '#944C36',
    '#6D4C9D',
    '#0284C7',
    '#4F6B54',
  ];

  static const List<String> iconKeys = [
    'menu_book',
    'science',
    'code',
    'mosque',
    'edit_note',
    'calculate',
    'language',
    'folder',
  ];

  static Color parseColor(String hex, {Color fallback = const Color(0xFF1F4E43)}) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  static IconData iconForKey(String key) => switch (key) {
        'menu_book' => Icons.menu_book_rounded,
        'science' => Icons.science_outlined,
        'code' => Icons.code_rounded,
        'mosque' => Icons.mosque_outlined,
        'edit_note' => Icons.edit_note_rounded,
        'calculate' => Icons.calculate_outlined,
        'language' => Icons.translate_rounded,
        _ => Icons.folder_outlined,
      };
}

`

---

## lib/core/theme/theme_mode_provider.dart
- **Path:** lib/core/theme/theme_mode_provider.dart

`dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/locale_provider.dart';

const String _themeModePrefKey = 'app_theme_mode';
const String _designDirectionPrefKey = 'design_lab_direction_index';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_themeModePrefKey);
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeModePrefKey, serialized);
  }

  Future<void> toggleLightDark(Brightness currentBrightness) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class DesignDirectionNotifier extends Notifier<int> {
  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getInt(_designDirectionPrefKey) ?? 0;
    if (saved < 0 || saved > 7) return 0;
    return saved;
  }

  Future<void> select(int index) async {
    if (index < 0 || index > 7) return;
    state = index;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_designDirectionPrefKey, index);
  }
}

final designDirectionProvider = NotifierProvider<DesignDirectionNotifier, int>(
  DesignDirectionNotifier.new,
);

`

---

## lib/core/utils/daily_capacity_math.dart
- **Path:** lib/core/utils/daily_capacity_math.dart

`dart
import 'dart:math' as math;

import '../../data/local/database.dart';
import '../../data/repositories/today_repository.dart';
import 'pomodoro_math.dart';

enum CapacityBand { offDay, comfortable, nearLimit, overbooked }

class DailyCapacitySummary {
  const DailyCapacitySummary({
    required this.scheduledMinutes,
    required this.availableMinutes,
    required this.eventUnionMinutes,
    required this.unestimatedTaskCount,
    required this.isOffDay,
    required this.band,
    required this.ratio,
  });

  final int scheduledMinutes;
  final int availableMinutes;
  final int eventUnionMinutes;
  final int unestimatedTaskCount;
  final bool isOffDay;
  final CapacityBand band;
  final double ratio;
}

/// Pure domain calculator for the 5D-3 Daily Capacity Bar.
///
/// Computes:
/// `available = isOffDay ? 0 : min(dailyFocusBudgetMin, max(0, effectiveDayHours * 60 - eventUnionMin))`
/// where overlapping [calendarEvents] are merged via [PomodoroMath.mergeUtcIntervals].
abstract final class DailyCapacityMath {
  static ({int hours, int minutes})? _parseHhMm(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return (hours: h, minutes: m);
  }

  /// Merges overlapping [events] on a single day and returns total union minutes.
  static int mergedEventMinutes(Iterable<CalendarEvent> events) {
    final rawIntervals = <({DateTime start, DateTime end})>[];
    for (final ev in events) {
      if (ev.deletedAt != null) continue;
      final start = _parseHhMm(ev.startTime);
      final end = _parseHhMm(ev.endTime);
      if (start == null || end == null) continue;
      final sDt = DateTime.utc(2000, 1, 1, start.hours, start.minutes);
      final eDt = DateTime.utc(2000, 1, 1, end.hours, end.minutes);
      if (eDt.isAfter(sDt)) {
        rawIntervals.add((start: sDt, end: eDt));
      }
    }
    final merged = PomodoroMath.mergeUtcIntervals(rawIntervals);
    var total = 0;
    for (final range in merged) {
      total += range.end.difference(range.start).inMinutes;
    }
    return total;
  }

  static DailyCapacitySummary compute({
    required List<TaskWithSubtasks> dayTasks,
    required List<CalendarEvent> dayEvents,
    required int dailyFocusBudgetMin,
    required int effectiveDayHours,
    required bool isOffDay,
  }) {
    final eventUnionMin = mergedEventMinutes(dayEvents);
    final rawHoursAvailable =
        math.max(0, (effectiveDayHours.clamp(0, 24) * 60) - eventUnionMin);
    final available = isOffDay
        ? 0
        : math.min(math.max(0, dailyFocusBudgetMin), rawHoursAvailable);

    var scheduled = 0;
    var unestimated = 0;
    for (final item in dayTasks) {
      if (item.effectiveCompleted) continue;
      if (item.hasSubtasks) {
        for (final sub in item.subtasks) {
          if (sub.isCompleted) continue;
          if (sub.estimatedMinutes > 0) {
            scheduled += sub.estimatedMinutes;
          } else {
            unestimated++;
          }
        }
      } else {
        if (item.task.estimatedMinutes > 0) {
          scheduled += item.task.estimatedMinutes;
        } else {
          unestimated++;
        }
      }
    }

    if (isOffDay) {
      return DailyCapacitySummary(
        scheduledMinutes: scheduled,
        availableMinutes: 0,
        eventUnionMinutes: eventUnionMin,
        unestimatedTaskCount: unestimated,
        isOffDay: true,
        band: CapacityBand.offDay,
        ratio: 0.0,
      );
    }

    final double ratio;
    if (available <= 0) {
      ratio = scheduled > 0 ? 1.0 : 0.0;
    } else {
      ratio = (scheduled / available).clamp(0.0, 1.0);
    }

    final CapacityBand band;
    if (scheduled > available) {
      band = CapacityBand.overbooked;
    } else if (available > 0 && scheduled >= (available * 0.8)) {
      band = CapacityBand.nearLimit;
    } else {
      band = CapacityBand.comfortable;
    }

    return DailyCapacitySummary(
      scheduledMinutes: scheduled,
      availableMinutes: available,
      eventUnionMinutes: eventUnionMin,
      unestimatedTaskCount: unestimated,
      isOffDay: false,
      band: band,
      ratio: ratio,
    );
  }
}

`

---

## lib/core/utils/deterministic_uuid.dart
- **Path:** lib/core/utils/deterministic_uuid.dart

`dart
import 'package:uuid/uuid.dart';

/// Deterministic UUIDv5 generator for entities with natural unique keys.
///
/// Prevents duplicate records when two offline devices initialize the same
/// day, recurring instance, challenge log, or weekly review before syncing.
abstract final class DeterministicUuid {
  static const Uuid _uuid = Uuid();

  /// Fixed namespace UUID for Muhasabat Al-Nafs natural keys.
  static const String _appNamespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';

  static String v4() => _uuid.v4();

  static String forDailyLog({required String userId, required String date}) =>
      _uuid.v5(_appNamespace, 'daily_log:$userId:$date');

  static String forRecurringTaskInstance({
    required String recurringTaskId,
    required String date,
  }) =>
      _uuid.v5(_appNamespace, 'recurring_instance:$recurringTaskId:$date');

  static String forCarriedTask({
    required String carriedFromTaskId,
    required String targetDate,
  }) =>
      _uuid.v5(_appNamespace, 'carried_task:$carriedFromTaskId:$targetDate');

  static String forChallengeLog({
    required String challengeId,
    required String date,
  }) =>
      _uuid.v5(_appNamespace, 'challenge_log:$challengeId:$date');

  static String forWeeklyReview({
    required String userId,
    required String weekStartDate,
  }) =>
      _uuid.v5(_appNamespace, 'weekly_review:$userId:$weekStartDate');
}

`

---

## lib/core/utils/logical_date.dart
- **Path:** lib/core/utils/logical_date.dart

`dart
/// Pure calendar/logical-date helpers using `YYYY-MM-DD` strings.
///
/// Dates are computed using the user's `day_cutoff_hour` once at record
/// creation and stored as plain `YYYY-MM-DD` strings without timezone shifts.
abstract final class LogicalDate {
  /// Computes the logical `YYYY-MM-DD` date for [localInstant] given
  /// [dayCutoffHour] (0..23).
  static String computeLogicalDate(
    DateTime localInstant,
    int dayCutoffHour,
  ) {
    final local = localInstant.isUtc ? localInstant.toLocal() : localInstant;
    final effective = local.hour < dayCutoffHour
        ? local.subtract(const Duration(days: 1))
        : local;
    return formatYmd(effective);
  }

  /// Formats [date] as `YYYY-MM-DD` using its calendar components.
  static String formatYmd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses `YYYY-MM-DD` into a UTC midnight [DateTime] for safe day math.
  static DateTime parseYmdUtc(String ymd) {
    final parts = ymd.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid YYYY-MM-DD date: $ymd');
    }
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Adds [days] calendar days to [ymd] and returns `YYYY-MM-DD`.
  static String addDays(String ymd, int days) {
    final dt = parseYmdUtc(ymd).add(Duration(days: days));
    return formatYmd(dt);
  }

  /// Whole calendar days from [fromYmd] to [toYmd] (`toYmd - fromYmd`).
  static int daysBetween(String fromYmd, String toYmd) {
    final from = parseYmdUtc(fromYmd);
    final to = parseYmdUtc(toYmd);
    return to.difference(from).inDays;
  }

  /// ISO weekday `1` (Monday) .. `7` (Sunday) for [ymd].
  static int isoWeekday(String ymd) => parseYmdUtc(ymd).weekday;

  /// Computes the week-start `YYYY-MM-DD` containing [ymd] for ISO [weekStartDay]
  /// (`1` = Monday .. `6` = Saturday .. `7` = Sunday).
  static String weekStartFor(String ymd, {int weekStartDay = 6}) {
    final wd = isoWeekday(ymd);
    final delta = (wd - weekStartDay + 7) % 7;
    return addDays(ymd, -delta);
  }

  /// Returns all 7 ordered `YYYY-MM-DD` dates for the week containing [ymd].
  static List<String> weekDatesFor(String ymd, {int weekStartDay = 6}) {
    final start = weekStartFor(ymd, weekStartDay: weekStartDay);
    return [for (var i = 0; i < 7; i++) addDays(start, i)];
  }

  /// Generates exclusive-end or inclusive list of missed dates strictly between
  /// [fromYmd] and [toYmd], i.e., `(fromYmd, toYmd)`.
  static List<String> datesBetweenExclusive(String fromYmd, String toYmd) {
    final diff = daysBetween(fromYmd, toYmd);
    if (diff <= 1) return const [];
    return [
      for (var i = 1; i < diff; i++) addDays(fromYmd, i),
    ];
  }
}

`

---

## lib/core/utils/notes_helper.dart
- **Path:** lib/core/utils/notes_helper.dart

`dart
import 'package:material_ui/material_ui.dart';

/// Utilities for numbered daily notes, timestamps, and hashtag normalization.
abstract final class NotesHelper {
  static const int maxNotesLength = 20000;

  static final RegExp _tagRegex = RegExp(
    r'#([\p{L}\p{M}\p{N}_]+)',
    unicode: true,
  );

  static final RegExp _diacriticsRegex = RegExp(r'[\u064B-\u065F\u0670]');

  static final RegExp _numberedLineRegex = RegExp(r'^(\d+)\.\s*(.*)$');

  /// Extracts and normalizes `#tags` from [notesText].
  ///
  /// Normalization rules:
  /// - `أ / إ / آ` -> `ا`
  /// - `ة` -> `ه`
  /// - `ى` -> `ي`
  /// - Removes Arabic diacritics (tashkeel)
  /// - Preserves `"ال"` prefix (never stripped automatically).
  static List<String> extractAndNormalizeTags(String notesText) {
    final seen = <String>{};
    final result = <String>[];

    for (final match in _tagRegex.allMatches(notesText)) {
      final rawTag = match.group(1);
      if (rawTag == null || rawTag.isEmpty) continue;
      final normalized = normalizeTag(rawTag);
      if (normalized.isNotEmpty && seen.add(normalized)) {
        result.add(normalized);
      }
    }
    return result;
  }

  static String normalizeTag(String tag) {
    return tag
        .replaceAll(_diacriticsRegex, '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .trim()
        .toLowerCase();
  }

  /// Formats a `[HH:MM AM/PM]` timestamp snippet for insertion into notes.
  static String formatTimeTag(DateTime localTime) {
    final local = localTime.isUtc ? localTime.toLocal() : localTime;
    final hour24 = local.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final h = hour12.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '[$h:$m $period]';
  }

  /// Computes the next sequential line number for [notesText].
  static int nextLineNumber(String notesText) {
    if (notesText.trim().isEmpty) return 1;
    var maxNum = 0;
    final lines = notesText.split('\n');
    for (final line in lines) {
      final match = _numberedLineRegex.firstMatch(line.trimLeft());
      if (match != null) {
        final num = int.tryParse(match.group(1) ?? '');
        if (num != null && num > maxNum) {
          maxNum = num;
        }
      }
    }
    return maxNum > 0 ? maxNum + 1 : lines.length + 1;
  }

  /// Appends a numbered note line at the end of [currentNotes], clamping to
  /// [maxNotesLength].
  static String appendNumberedLine(String currentNotes, String lineContent) {
    final trimmed = lineContent.trim();
    if (trimmed.isEmpty) return currentNotes;
    final nextNum = nextLineNumber(currentNotes);
    final formattedLine = '$nextNum. $trimmed';
    final combined = currentNotes.trim().isEmpty
        ? formattedLine
        : '${currentNotes.trimRight()}\n$formattedLine';
    if (combined.length <= maxNotesLength) return combined;
    return combined.substring(0, maxNotesLength);
  }

  /// Applies automatic numbering when the user presses Enter in a single-line
  /// transition, or removes an empty `N. ` prefix when pressing Enter twice.
  static TextEditingValue handleNumberedNewline({
    required TextEditingValue previous,
    required TextEditingValue next,
  }) {
    // Auto-prefix "1. " when typing the first character into an empty field.
    if (previous.text.isEmpty &&
        next.text.length == 1 &&
        next.text != '\n' &&
        !RegExp(r'\d').hasMatch(next.text)) {
      final prefixed = '1. ${next.text}';
      return TextEditingValue(
        text: prefixed,
        selection: TextSelection.collapsed(offset: prefixed.length),
      );
    }

    if (next.text.length <= previous.text.length) return next;
    final insertedCount = next.text.length - previous.text.length;
    if (insertedCount != 1) return next;

    final cursor = next.selection.baseOffset;
    if (cursor <= 0 || cursor > next.text.length) return next;
    if (next.text[cursor - 1] != '\n') return next;

    final beforeNewline = next.text.substring(0, cursor - 1);
    final lastLineStart = beforeNewline.lastIndexOf('\n') + 1;
    final previousLine = beforeNewline.substring(lastLineStart);

    final match = _numberedLineRegex.firstMatch(previousLine);
    if (match == null) return next;

    final currentNum = int.tryParse(match.group(1) ?? '');
    if (currentNum == null) return next;
    final body = (match.group(2) ?? '').trim();

    // Pressing Enter on an empty numbered line (e.g. "3. ") clears it.
    if (body.isEmpty) {
      final cleanedBefore = beforeNewline.substring(0, lastLineStart);
      final afterNewline = next.text.substring(cursor);
      final updatedText = '$cleanedBefore$afterNewline';
      return TextEditingValue(
        text: updatedText,
        selection: TextSelection.collapsed(offset: cleanedBefore.length),
      );
    }

    final prefix = '${currentNum + 1}. ';
    final updatedText =
        '${next.text.substring(0, cursor)}$prefix${next.text.substring(cursor)}';
    if (updatedText.length > maxNotesLength) return next;

    return TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: cursor + prefix.length),
    );
  }
}

`

---

## lib/core/utils/notes_merge_helper.dart
- **Path:** lib/core/utils/notes_merge_helper.dart

`dart
import 'notes_helper.dart';

/// Line-level merge for `daily_logs.notes_text` across offline devices.
///
/// Rules (Section 11):
/// * Identical lines are never duplicated.
/// * Unique lines from both devices are preserved.
/// * Real conflicts on the same numbered slot include both versions separated
///   by `--- [تعديل من جهاز آخر] ---`.
/// * Line numbers are re-indexed sequentially after merging.
abstract final class NotesMergeHelper {
  static const String conflictSeparator = '--- [تعديل من جهاز آخر] ---';

  static final RegExp _leadingNumberRegex = RegExp(r'^\d+\.\s*');

  static String merge({
    required String localText,
    required String remoteText,
  }) {
    final localNorm = localText.trim();
    final remoteNorm = remoteText.trim();

    if (localNorm.isEmpty) return remoteText;
    if (remoteNorm.isEmpty) return localText;
    if (localNorm == remoteNorm) return localText;

    final localLines = _splitCleanLines(localText);
    final remoteLines = _splitCleanLines(remoteText);

    final localBodies = localLines.map(_stripLeadingNumber).toList();
    final remoteBodies = remoteLines.map(_stripLeadingNumber).toList();

    final seenBodies = <String>{};
    final mergedBodies = <String>[];

    final minLen = localBodies.length < remoteBodies.length
        ? localBodies.length
        : remoteBodies.length;

    // Walk aligned slots first: identical -> keep once; different -> keep both
    // if neither already exists elsewhere, marking true same-slot edits.
    final remoteSet = remoteBodies.toSet();
    final localSet = localBodies.toSet();

    for (var i = 0; i < minLen; i++) {
      final l = localBodies[i];
      final r = remoteBodies[i];

      if (l == r) {
        if (seenBodies.add(l)) mergedBodies.add(l);
      } else if (!localSet.contains(r) && !remoteSet.contains(l)) {
        // Both devices modified this same line slot independently.
        if (seenBodies.add(l)) mergedBodies.add(l);
        mergedBodies.add(conflictSeparator);
        if (seenBodies.add(r)) mergedBodies.add(r);
      } else {
        if (seenBodies.add(l)) mergedBodies.add(l);
        if (seenBodies.add(r)) mergedBodies.add(r);
      }
    }

    for (var i = minLen; i < localBodies.length; i++) {
      final l = localBodies[i];
      if (seenBodies.add(l)) mergedBodies.add(l);
    }
    for (var i = minLen; i < remoteBodies.length; i++) {
      final r = remoteBodies[i];
      if (seenBodies.add(r)) mergedBodies.add(r);
    }

    final renumbered = <String>[];
    var number = 1;
    for (final line in mergedBodies) {
      if (line == conflictSeparator) {
        renumbered.add(conflictSeparator);
      } else {
        renumbered.add('$number. $line');
        number++;
      }
    }

    final joined = renumbered.join('\n');
    if (joined.length <= NotesHelper.maxNotesLength) return joined;
    return joined.substring(0, NotesHelper.maxNotesLength);
  }

  static List<String> _splitCleanLines(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  static String _stripLeadingNumber(String line) {
    if (line == conflictSeparator) return line;
    return line.replaceFirst(_leadingNumberRegex, '').trim();
  }
}

`

---

## lib/core/utils/pomodoro_math.dart
- **Path:** lib/core/utils/pomodoro_math.dart

`dart
import '../../data/local/database.dart';

/// Pure UTC math helpers for Pomodoro sessions and overlap-safe focus totals.
abstract final class PomodoroMath {
  /// Computes elapsed focus seconds from UTC timestamps without 1s DB writes.
  static int elapsedSeconds({
    required DateTime startedAtUtc,
    DateTime? pausedAtUtc,
    required int accumulatedPausedSec,
    required DateTime nowUtc,
  }) {
    final start = startedAtUtc.toUtc();
    final refEnd = (pausedAtUtc ?? nowUtc).toUtc();
    final span = refEnd.difference(start).inSeconds;
    final active = span - accumulatedPausedSec;
    return active < 0 ? 0 : active;
  }

  /// Computes remaining countdown seconds (clamped to >= 0).
  static int remainingSeconds({
    required int plannedDurationSec,
    required int elapsedSec,
  }) {
    final rem = plannedDurationSec - elapsedSec;
    return rem < 0 ? 0 : rem;
  }

  /// Extracts normalized non-overlapping UTC focus intervals from [sessions].
  static List<({DateTime start, DateTime end})> mergeFocusIntervals(
    Iterable<PomodoroSession> sessions,
  ) {
    final intervals = <({DateTime start, DateTime end})>[];

    for (final s in sessions) {
      if (s.deletedAt != null || s.kind != 'focus') continue;
      final dur = s.actualDurationSec > 0 ? s.actualDurationSec : s.durationSec;
      if (dur <= 0) continue;

      final start = s.startedAt.toUtc();
      final rawEnd = s.endedAt?.toUtc();
      final ({DateTime start, DateTime end}) interval;

      if (rawEnd != null && rawEnd.isAfter(start)) {
        final spanSec = rawEnd.difference(start).inSeconds;
        if (spanSec > dur + 2) {
          // Session contained pause gaps: anchor interval at [end - dur, end]
          // so its active duration equals `dur` while preserving end timestamp.
          interval = (
            start: rawEnd.subtract(Duration(seconds: dur)),
            end: rawEnd,
          );
        } else {
          interval = (
            start: start,
            end: start.add(Duration(seconds: dur)),
          );
        }
      } else {
        interval = (
          start: start,
          end: start.add(Duration(seconds: dur)),
        );
      }
      intervals.add(interval);
    }

    return mergeUtcIntervals(intervals);
  }

  /// Merges arbitrary overlapping UTC intervals into disjoint sorted ranges.
  static List<({DateTime start, DateTime end})> mergeUtcIntervals(
    Iterable<({DateTime start, DateTime end})> raw,
  ) {
    final intervals = [
      for (final i in raw)
        if (i.end.isAfter(i.start))
          (start: i.start.toUtc(), end: i.end.toUtc()),
    ];
    if (intervals.isEmpty) return const [];

    intervals.sort((a, b) => a.start.compareTo(b.start));
    final merged = <({DateTime start, DateTime end})>[];
    var currentStart = intervals.first.start;
    var currentEnd = intervals.first.end;

    for (var i = 1; i < intervals.length; i++) {
      final next = intervals[i];
      if (!next.start.isAfter(currentEnd)) {
        if (next.end.isAfter(currentEnd)) {
          currentEnd = next.end;
        }
      } else {
        merged.add((start: currentStart, end: currentEnd));
        currentStart = next.start;
        currentEnd = next.end;
      }
    }
    merged.add((start: currentStart, end: currentEnd));
    return merged;
  }

  /// Sums total seconds across already-arbitrary intervals using union merge.
  static int mergedIntervalsSeconds(
    Iterable<({DateTime start, DateTime end})> intervals,
  ) {
    final merged = mergeUtcIntervals(intervals);
    var totalSeconds = 0;
    for (final span in merged) {
      totalSeconds += span.end.difference(span.start).inSeconds;
    }
    return totalSeconds;
  }

  /// Computes total focus seconds across [sessions] after merging overlapping
  /// time intervals so simultaneous or overlapping sessions never double-count.
  static int mergedFocusSeconds(Iterable<PomodoroSession> sessions) {
    final merged = mergeFocusIntervals(sessions);
    var totalSeconds = 0;
    for (final span in merged) {
      totalSeconds += span.end.difference(span.start).inSeconds;
    }
    return totalSeconds;
  }

  /// Counts only completed (non-interrupted) countdown focus pomodoros (derived for UI).
  static int countCompletedPomodoros(Iterable<PomodoroSession> sessions) {
    var count = 0;
    for (final s in sessions) {
      if (s.deletedAt != null || s.kind != 'focus') continue;
      if (s.mode == 'countdown' && s.completed && !s.wasInterrupted) {
        count++;
      }
    }
    return count;
  }

  /// Derives estimated pomodoro badge count for display only (never stored).
  static int derivedPomodoroCount({
    required int minutes,
    required int unitMinutes,
  }) {
    if (minutes <= 0 || unitMinutes <= 0) return 0;
    return (minutes / unitMinutes).ceil();
  }

  /// Computes net focus ratio: `focus / (focus + waste)`. Returns `1.0` if
  /// `focus > 0 && waste == 0`, or `0.0` when both are zero.
  static double netFocusRatio({
    required int focusMinutes,
    required int wastedMinutes,
  }) {
    final denom = focusMinutes + wastedMinutes;
    if (denom <= 0) return 0.0;
    return focusMinutes / denom;
  }

  /// Formats seconds as `MM:SS` (or `HH:MM:SS` if >= 60 minutes).
  static String formatDurationClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final hours = safe ~/ 3600;
    final mins = (safe % 3600) ~/ 60;
    final secs = safe % 60;
    if (hours > 0) {
      final m = mins.toString().padLeft(2, '0');
      final s = secs.toString().padLeft(2, '0');
      return '${hours.toString().padLeft(2, '0')}:$m:$s';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

`

---

## lib/core/utils/utc_time.dart
- **Path:** lib/core/utils/utc_time.dart

`dart
/// Utilities for enforcing UTC-only timestamps across the application.
abstract final class UtcTime {
  /// Returns the current instant strictly in UTC.
  static DateTime now() => DateTime.now().toUtc();

  /// Normalizes any [DateTime] to UTC.
  static DateTime normalize(DateTime value) =>
      value.isUtc ? value : value.toUtc();

  /// Formats [value] as a UTC ISO-8601 string.
  static String toIso(DateTime value) => normalize(value).toIso8601String();

  /// Parses an ISO-8601 string and guarantees a UTC [DateTime].
  static DateTime fromIso(String raw) => DateTime.parse(raw).toUtc();
}

`

---

## lib/core/utils/waste_reason_helper.dart
- **Path:** lib/core/utils/waste_reason_helper.dart

`dart
import '../../l10n/app_localizations.dart';

abstract final class WasteReasonHelper {
  static const List<String> presetKeys = [
    'telegram',
    'whatsapp',
    'youtube',
    'browsing',
    'daydreaming',
    'other',
  ];

  static const Map<String, String> _aliases = {
    'telegram': 'telegram',
    'تيليجرام': 'telegram',
    'تليجرام': 'telegram',
    'whatsapp': 'whatsapp',
    'واتساب': 'whatsapp',
    'واتس': 'whatsapp',
    'youtube': 'youtube',
    'يوتيوب': 'youtube',
    'browsing': 'browsing',
    'social': 'browsing',
    'social media': 'browsing',
    'تصفح': 'browsing',
    'التصفح': 'browsing',
    'سوشيال': 'browsing',
    'سوشيال ميديا': 'browsing',
    'daydreaming': 'daydreaming',
    'سرحان': 'daydreaming',
    'تشتت': 'daydreaming',
    'other': 'other',
    'أخرى': 'other',
    'اخرى': 'other',
    'غير ذلك': 'other',
  };

  /// Normalizes free-text or localized waste reason strings into a canonical key
  /// so equivalent reasons collapse into a single analytics bucket.
  static String normalizeKey(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
    if (cleaned.isEmpty) return 'other';
    return _aliases[cleaned] ?? cleaned;
  }

  static String localizedLabel(AppLocalizations l10n, String reasonOrKey) {
    final key = normalizeKey(reasonOrKey);
    return switch (key) {
      'telegram' => l10n.wasteReasonTelegram,
      'whatsapp' => l10n.wasteReasonWhatsapp,
      'youtube' => l10n.wasteReasonYoutube,
      'browsing' => l10n.wasteReasonSocial,
      'daydreaming' => l10n.wasteReasonDaydreaming,
      'other' => l10n.wasteReasonOther,
      _ => reasonOrKey.trim().isEmpty ? l10n.wasteReasonOther : reasonOrKey.trim(),
    };
  }
}

`

---

## lib/data/local/database.dart
- **Path:** lib/data/local/database.dart

`dart
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'local_backup_service.dart';

part 'database.g.dart';

/// Stores all DateTime fields strictly as UTC ISO-8601 strings in SQLite.
class UtcDateTimeConverter extends TypeConverter<DateTime, String> {
  const UtcDateTimeConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb).toUtc();

  @override
  String toSql(DateTime value) => value.toUtc().toIso8601String();
}

/// Stores `List<String>` fields (e.g. extracted hashtags) as JSON arrays.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb);
    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList();
    }
    return const [];
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Stores `List<int>` fields (e.g. ISO weekdays 1..7) as JSON arrays.
class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb);
    if (decoded is List) {
      return decoded.map((e) => (e as num).toInt()).toList();
    }
    return const [];
  }

  @override
  String toSql(List<int> value) => jsonEncode(value);
}

@DataClassName('UserSetting')
class Settings extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  IntColumn get weekStartDay => integer().withDefault(const Constant(6))();
  IntColumn get dayCutoffHour => integer().withDefault(const Constant(4))();
  TextColumn get reminderTime => text().withDefault(const Constant('21:30'))();
  TextColumn get morningReminderTime => text().nullable()();
  IntColumn get streakThresholdDefault =>
      integer().withDefault(const Constant(7))();
  IntColumn get pomodoroFocusMin => integer().withDefault(const Constant(25))();
  IntColumn get pomodoroBreakMin => integer().withDefault(const Constant(5))();
  IntColumn get monthlyTargetPercent =>
      integer().withDefault(const Constant(80))();
  // Phase 5A break/alert automation columns
  IntColumn get shortBreakMin => integer().withDefault(const Constant(5))();
  IntColumn get longBreakMin => integer().withDefault(const Constant(15))();
  IntColumn get longBreakInterval => integer().withDefault(const Constant(4))();
  BoolColumn get autoStartPomodoro =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get autoStartBreak =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get disableBreaks =>
      boolean().withDefault(const Constant(false))();
  IntColumn get endingSoonAlertMin =>
      integer().withDefault(const Constant(1))();
  // Phase 5D-1A-i capacity & weekly review columns
  IntColumn get dailyFocusBudgetMin =>
      integer().withDefault(const Constant(300))();
  IntColumn get effectiveDayHours =>
      integer().withDefault(const Constant(10))();
  IntColumn get defaultTaskEstimateMin =>
      integer().withDefault(const Constant(0))();
  IntColumn get weeklyReviewDay => integer().withDefault(const Constant(5))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (daily_focus_budget_min >= 30 AND daily_focus_budget_min <= 960)',
        'CHECK (effective_day_hours >= 1 AND effective_day_hours <= 24)',
        'CHECK (default_task_estimate_min >= 0 AND default_task_estimate_min <= 180)',
        'CHECK (weekly_review_day >= 1 AND weekly_review_day <= 7)',
      ];
}

@DataClassName('Project')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get colorHex => text().withDefault(const Constant('#1F4E43'))();
  TextColumn get icon => text().withDefault(const Constant('folder'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('InboxItem')
class InboxItems extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get projectId => text().nullable()();
  IntColumn get estimatedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DailyLog')
class DailyLogs extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get date => text()();
  IntColumn get productivityScore => integer().nullable()();
  IntColumn get antiWasteScore => integer().nullable()();
  TextColumn get notesText => text().withDefault(const Constant(''))();
  TextColumn get extractedTags =>
      text().withDefault(const Constant('[]')).map(const StringListConverter())();
  TextColumn get highlight => text().nullable()();
  TextColumn get dayType => text().withDefault(const Constant('normal'))();
  RealColumn get sleepHours => real().nullable()();
  IntColumn get energyLevel => integer().nullable()();
  TextColumn get closedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('RecurringTask')
class RecurringTasks extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get daysOfWeek =>
      text().withDefault(const Constant('[]')).map(const IntListConverter())();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get parentRecurringId => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TaskItem')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get date => text().nullable()();
  TextColumn get bucket => text().withDefault(const Constant('scheduled'))();
  TextColumn get plannedWeekStart => text().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get completedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get parentTaskId => text().nullable()();
  TextColumn get recurringTaskId => text().nullable()();
  TextColumn get carriedFromTaskId => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get projectId => text().nullable()();
  IntColumn get estimatedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get customPomodoroMin => integer().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  BoolColumn get isTopPriority =>
      boolean().withDefault(const Constant(false))();
  IntColumn get deferCount => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (defer_count >= 0)',
        "CHECK ((bucket = 'scheduled' AND date IS NOT NULL AND planned_week_start IS NULL) OR (bucket = 'this_week' AND date IS NULL AND planned_week_start IS NOT NULL) OR (bucket IN ('inbox', 'someday') AND date IS NULL AND planned_week_start IS NULL))",
      ];
}

@DataClassName('Challenge')
class Challenges extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get streakThreshold => integer().withDefault(const Constant(7))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ChallengeLog')
class ChallengeLogs extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get challengeId => text()();
  TextColumn get date => text()();
  IntColumn get score => integer()();
  TextColumn get lowScoreReason => text().nullable()();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('WeeklyReview')
class WeeklyReviews extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get weekStartDate => text()();
  TextColumn get nextWeekAdjustment =>
      text().withDefault(const Constant(''))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PomodoroSession')
class PomodoroSessions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get date => text()();
  TextColumn get startedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get endedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();
  TextColumn get kind => text().withDefault(const Constant('focus'))();
  TextColumn get taskId => text().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get projectId => text().nullable()();
  TextColumn get mode => text().withDefault(const Constant('countdown'))();
  IntColumn get plannedDurationSec =>
      integer().withDefault(const Constant(0))();
  IntColumn get actualDurationSec => integer().withDefault(const Constant(0))();
  BoolColumn get wasInterrupted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isManual => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TimeWasteEntry')
class TimeWasteEntries extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get date => text()();
  TextColumn get reason => text()();
  IntColumn get minutes => integer()();
  TextColumn get note => text().nullable()();
  TextColumn get occurredAt => text().map(const UtcDateTimeConverter())();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local-only table (Android app blocking in Phase 2, never synced).
@DataClassName('BlockedApp')
class BlockedApps extends Table {
  TextColumn get packageName => text()();
  TextColumn get appName => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();

  @override
  Set<Column<Object>> get primaryKey => {packageName};
}

/// Local-only daily summary cache for fast analytics queries (never synced).
@DataClassName('DailyStat')
class DailyStats extends Table {
  TextColumn get userId => text()();
  TextColumn get date => text()();
  IntColumn get completedTasks => integer().withDefault(const Constant(0))();
  IntColumn get totalTasks => integer().withDefault(const Constant(0))();
  IntColumn get wastedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get focusMinutes => integer().withDefault(const Constant(0))();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();

  @override
  Set<Column<Object>> get primaryKey => {userId, date};
}

/// Local-only crash-recovery state for an active Pomodoro timer (never synced).
@DataClassName('ActiveTimer')
class ActiveTimers extends Table {
  TextColumn get id => text().withDefault(const Constant('current'))();
  TextColumn get userId => text()();
  TextColumn get sessionId => text()();
  TextColumn get logicalDate => text()();
  TextColumn get taskId => text().nullable()();
  TextColumn get projectId => text().nullable()();
  TextColumn get mode => text().withDefault(const Constant('countdown'))();
  IntColumn get plannedDurationSec =>
      integer().withDefault(const Constant(0))();
  TextColumn get startedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get pausedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  IntColumn get accumulatedPausedSec =>
      integer().withDefault(const Constant(0))();
  TextColumn get phase => text().withDefault(const Constant('focus'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CalendarEvent')
class CalendarEvents extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get startTime => text()();
  TextColumn get endTime => text()();
  TextColumn get daysOfWeek =>
      text().nullable().map(const IntListConverter())();
  TextColumn get note => text().nullable()();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Settings,
    Projects,
    InboxItems,
    DailyLogs,
    RecurringTasks,
    Tasks,
    Challenges,
    ChallengeLogs,
    WeeklyReviews,
    PomodoroSessions,
    TimeWasteEntries,
    BlockedApps,
    DailyStats,
    ActiveTimers,
    CalendarEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : _preMigrationBackupDir = null,
        _sqliteFilePath = null,
        super(executor ?? _openConnection());

  AppDatabase.withBackup(
    QueryExecutor? executor, {
    Directory? preMigrationBackupDir,
    String? sqliteFilePath,
  }) : this._internal(preMigrationBackupDir, sqliteFilePath, executor);

  AppDatabase._internal(
    this._preMigrationBackupDir,
    this._sqliteFilePath, [
    QueryExecutor? executor,
  ]) : super(executor ?? _openConnection());

  final Directory? _preMigrationBackupDir;
  final String? _sqliteFilePath;

  BackupArtifacts? lastPreMigrationBackup;

  static const int currentSchemaVersion = 5;

  @override
  int get schemaVersion => currentSchemaVersion;

  static const int localTableCount = 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexesAndTriggers();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < to &&
              (_preMigrationBackupDir != null || _sqliteFilePath != null)) {
            // When explicitly opened via withBackup, require backup without
            // silently swallowing errors. Production app startup validates and
            // runs backup before Drift ever opens via PreMigrationSafety.
            lastPreMigrationBackup =
                await LocalBackupService(this).createLocalBackup(
              backupDir: _preMigrationBackupDir,
              sqliteFilePath: _sqliteFilePath,
              prefix: 'pre_upgrade_v${from}_to_v$to',
            );
          }

          if (from < 2) {
            await m.createTable(projects);
            await m.createTable(inboxItems);
            await m.createTable(activeTimers);

            await m.addColumn(settings, settings.shortBreakMin);
            await m.addColumn(settings, settings.longBreakMin);
            await m.addColumn(settings, settings.longBreakInterval);
            await m.addColumn(settings, settings.autoStartPomodoro);
            await m.addColumn(settings, settings.autoStartBreak);
            await m.addColumn(settings, settings.disableBreaks);
            await m.addColumn(settings, settings.endingSoonAlertMin);

            await m.addColumn(dailyLogs, dailyLogs.closedAt);

            await m.addColumn(tasks, tasks.projectId);
            await m.addColumn(tasks, tasks.estimatedMinutes);
            await m.addColumn(tasks, tasks.customPomodoroMin);
            await m.addColumn(tasks, tasks.priority);
            await m.addColumn(tasks, tasks.note);

            await m.addColumn(pomodoroSessions, pomodoroSessions.projectId);
            await m.addColumn(pomodoroSessions, pomodoroSessions.mode);
            await m.addColumn(
              pomodoroSessions,
              pomodoroSessions.plannedDurationSec,
            );
            await m.addColumn(
              pomodoroSessions,
              pomodoroSessions.actualDurationSec,
            );
            await m.addColumn(
              pomodoroSessions,
              pomodoroSessions.wasInterrupted,
            );
            await m.addColumn(pomodoroSessions, pomodoroSessions.isManual);
          }

          if (from < 4) {
            await m.createTable(calendarEvents);
          }

          if (from < 5) {
            await m.alterTable(
              TableMigration(
                tasks,
                newColumns: [
                  tasks.bucket,
                  tasks.plannedWeekStart,
                  tasks.isTopPriority,
                  tasks.deferCount,
                ],
              ),
            );
            await m.alterTable(
              TableMigration(
                settings,
                newColumns: [
                  settings.dailyFocusBudgetMin,
                  settings.effectiveDayHours,
                  settings.defaultTaskEstimateMin,
                  settings.weeklyReviewDay,
                ],
              ),
            );
            if (!await _columnExists('active_timers', 'phase')) {
              await m.addColumn(activeTimers, activeTimers.phase);
            }

            await customStatement('DROP INDEX IF EXISTS idx_tasks_user_date;');
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_tasks_single_level_insert;',
            );
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_tasks_single_level_update;',
            );
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_recurring_tasks_single_level_insert;',
            );
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_recurring_tasks_single_level_update;',
            );

            await transaction(() async {
              await customStatement('''
                INSERT INTO tasks (
                  id, user_id, title, date, bucket, planned_week_start,
                  is_completed, completed_at, parent_task_id, recurring_task_id,
                  carried_from_task_id, sort_order, project_id, estimated_minutes,
                  custom_pomodoro_min, priority, note, is_top_priority, defer_count,
                  created_at, updated_at, server_updated_at, deleted_at, is_synced
                )
                SELECT
                  id, user_id, title, NULL, 'inbox', NULL,
                  0, NULL, NULL, NULL,
                  NULL, 0, project_id, estimated_minutes,
                  NULL, priority, note, 0, 0,
                  created_at, updated_at, NULL, NULL, 0
                FROM inbox_items
                WHERE is_archived = 0 AND deleted_at IS NULL
                ON CONFLICT(id) DO NOTHING;
              ''');

              await customStatement('''
                UPDATE inbox_items
                SET is_archived = 1,
                    is_synced = 1
                WHERE is_archived = 0
                  AND deleted_at IS NULL
                  AND EXISTS (SELECT 1 FROM tasks WHERE tasks.id = inbox_items.id);
              ''');
            });
          }

          await _createIndexesAndTriggers();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA busy_timeout = 5000;');
          await customStatement('PRAGMA temp_store = MEMORY;');
          await customStatement('PRAGMA journal_mode = WAL;');
          await customStatement('PRAGMA synchronous = NORMAL;');
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createIndexesAndTriggers() async {
    const statements = <String>[
      // Pull / sync indexes
      'CREATE INDEX IF NOT EXISTS idx_settings_pull ON settings (user_id, server_updated_at);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_settings_user_active ON settings (user_id) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_projects_pull ON projects (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_inbox_items_pull ON inbox_items (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_inbox_items_project_id ON inbox_items (project_id);',
      'CREATE INDEX IF NOT EXISTS idx_daily_logs_pull ON daily_logs (user_id, server_updated_at);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_daily_logs_user_date_unique ON daily_logs (user_id, date) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_recurring_tasks_pull ON recurring_tasks (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_recurring_tasks_parent ON recurring_tasks (parent_recurring_id);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_pull ON tasks (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_user_bucket_date ON tasks (user_id, bucket, date);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_parent ON tasks (parent_task_id);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_project_id ON tasks (project_id);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tasks_recurring_date_unique ON tasks (recurring_task_id, date) WHERE deleted_at IS NULL AND recurring_task_id IS NOT NULL;',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tasks_carried_from_date_unique ON tasks (carried_from_task_id, date) WHERE deleted_at IS NULL AND carried_from_task_id IS NOT NULL;',
      'CREATE INDEX IF NOT EXISTS idx_challenges_pull ON challenges (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_challenge_logs_pull ON challenge_logs (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_challenge_logs_challenge_date ON challenge_logs (challenge_id, date);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_challenge_logs_unique ON challenge_logs (challenge_id, date) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_weekly_reviews_pull ON weekly_reviews (user_id, server_updated_at);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_weekly_reviews_user_week_unique ON weekly_reviews (user_id, week_start_date) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_pull ON pomodoro_sessions (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_user_date ON pomodoro_sessions (user_id, date);',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_user_date_project ON pomodoro_sessions (user_id, date, project_id);',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_project_id ON pomodoro_sessions (project_id);',
      'CREATE INDEX IF NOT EXISTS idx_time_waste_entries_pull ON time_waste_entries (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_time_waste_entries_user_date ON time_waste_entries (user_id, date);',
      'CREATE INDEX IF NOT EXISTS idx_calendar_events_pull ON calendar_events (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_calendar_events_user_dates ON calendar_events (user_id, start_date, end_date);',

      // Partial indexes for fast unsynced row scans & countUnsyncedRows
      'CREATE INDEX IF NOT EXISTS idx_settings_unsynced ON settings (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_projects_unsynced ON projects (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_inbox_items_unsynced ON inbox_items (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_daily_logs_unsynced ON daily_logs (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_recurring_tasks_unsynced ON recurring_tasks (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_tasks_unsynced ON tasks (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_challenges_unsynced ON challenges (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_challenge_logs_unsynced ON challenge_logs (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_weekly_reviews_unsynced ON weekly_reviews (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_unsynced ON pomodoro_sessions (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_time_waste_entries_unsynced ON time_waste_entries (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_calendar_events_unsynced ON calendar_events (user_id) WHERE is_synced = 0;',

      // Enforce 1-level subtasks on tasks (INSERT + UPDATE)
      '''
      CREATE TRIGGER IF NOT EXISTS trg_tasks_single_level_insert
      BEFORE INSERT ON tasks
      WHEN NEW.parent_task_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Subtasks are limited to 1 level only.')
        WHERE NEW.parent_task_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM tasks
             WHERE id = NEW.parent_task_id
               AND parent_task_id IS NOT NULL
               AND deleted_at IS NULL
           );
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_tasks_single_level_update
      BEFORE UPDATE ON tasks
      WHEN NEW.parent_task_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Subtasks are limited to 1 level only.')
        WHERE NEW.parent_task_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM tasks
             WHERE id = NEW.parent_task_id
               AND parent_task_id IS NOT NULL
               AND deleted_at IS NULL
           )
           OR EXISTS (
             SELECT 1 FROM tasks
             WHERE parent_task_id = NEW.id
               AND deleted_at IS NULL
           );
      END;
      ''',

      // Enforce 1-level subtasks on recurring_tasks (INSERT + UPDATE)
      '''
      CREATE TRIGGER IF NOT EXISTS trg_recurring_tasks_single_level_insert
      BEFORE INSERT ON recurring_tasks
      WHEN NEW.parent_recurring_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Recurring subtasks are limited to 1 level only.')
        WHERE NEW.parent_recurring_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM recurring_tasks
             WHERE id = NEW.parent_recurring_id
               AND parent_recurring_id IS NOT NULL
               AND deleted_at IS NULL
           );
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_recurring_tasks_single_level_update
      BEFORE UPDATE ON recurring_tasks
      WHEN NEW.parent_recurring_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Recurring subtasks are limited to 1 level only.')
        WHERE NEW.parent_recurring_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM recurring_tasks
             WHERE id = NEW.parent_recurring_id
               AND parent_recurring_id IS NOT NULL
               AND deleted_at IS NULL
           )
           OR EXISTS (
             SELECT 1 FROM recurring_tasks
             WHERE parent_recurring_id = NEW.id
               AND deleted_at IS NULL
           );
      END;
      ''',
    ];

    for (final sql in statements) {
      await customStatement(sql);
    }
  }

  Future<bool> _columnExists(String tableName, String columnName) async {
    final rows = await customSelect('PRAGMA table_info("$tableName");').get();
    return rows.any((row) => row.data['name'] == columnName);
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'muhasabat_al_nafs');
  }
}

`

---

## lib/data/local/database_provider.dart
- **Path:** lib/data/local/database_provider.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

`

---

## lib/data/local/local_backup_service.dart
- **Path:** lib/data/local/local_backup_service.dart

`dart
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/utc_time.dart';
import 'database.dart';

class BackupArtifacts {
  const BackupArtifacts({
    required this.jsonFilePath,
    this.sqliteCopyPath,
    this.csvFilePath,
    required this.tableCounts,
  });

  final String jsonFilePath;
  final String? sqliteCopyPath;
  final String? csvFilePath;
  final Map<String, int> tableCounts;
}

/// Creates local JSON + SQLite file backups before migrations or on user demand.
class LocalBackupService {
  const LocalBackupService(this._db);

  final AppDatabase _db;

  static const List<String> _knownTables = [
    'settings',
    'daily_logs',
    'recurring_tasks',
    'tasks',
    'challenges',
    'challenge_logs',
    'weekly_reviews',
    'pomodoro_sessions',
    'time_waste_entries',
    'blocked_apps',
    'daily_stats',
    'projects',
    'inbox_items',
    'active_timers',
    'calendar_events',
  ];

  static const String weeklyAutoBackupPrefsKey = 'last_weekly_auto_backup_at';
  static const Duration weeklyAutoBackupInterval = Duration(days: 7);

  /// Runs an automatic weekly JSON + CSV backup when 7+ days elapsed since last
  /// auto-backup, pruning older backup sets beyond the latest 5.
  static Future<BackupArtifacts?> runWeeklyAutoBackupIfDue(
    AppDatabase db,
    SharedPreferences prefs, {
    Directory? backupDir,
    DateTime? nowOverride,
  }) async {
    final now = (nowOverride ?? UtcTime.now()).toUtc();
    final rawLast = prefs.getString(weeklyAutoBackupPrefsKey);
    if (rawLast != null && rawLast.isNotEmpty) {
      final last = DateTime.tryParse(rawLast)?.toUtc();
      if (last != null && now.difference(last) < weeklyAutoBackupInterval) {
        return null;
      }
    }
    final result = await LocalBackupService(db).createLocalBackup(
      backupDir: backupDir,
      includeCsv: true,
      prefix: 'muhasabat_weekly',
    );
    await prefs.setString(weeklyAutoBackupPrefsKey, UtcTime.toIso(now));
    return result;
  }

  /// Exports all existing tables from [_db] into a JSON file and copies the
  /// SQLite database file (when present) into [backupDir]. Optionally writes a
  /// combined human-readable CSV archive alongside it when [includeCsv] is true.
  Future<BackupArtifacts> createLocalBackup({
    Directory? backupDir,
    String? sqliteFilePath,
    String prefix = 'muhasabat_backup',
    bool includeCsv = false,
  }) async {
    final targetDir = backupDir ?? await _defaultBackupDirectory();
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final stamp = UtcTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');

    // Discover which tables currently exist so this works cleanly on v1 or v2.
    final existingRows = await _db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        )
        .get();
    final existingTables = {
      for (final row in existingRows) row.read<String>('name'),
    };

    final payload = <String, dynamic>{
      'exported_at_utc': UtcTime.toIso(UtcTime.now()),
      'schema_version': _db.schemaVersion,
    };
    final counts = <String, int>{};

    for (final table in _knownTables) {
      if (!existingTables.contains(table)) continue;
      final rows = await _db.customSelect('SELECT * FROM $table').get();
      final data = [for (final r in rows) r.data];
      payload[table] = data;
      counts[table] = data.length;
    }

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final gzipBytes = gzip.encode(utf8.encode(jsonString));
    final jsonPath = p.join(targetDir.path, '${prefix}_$stamp.json.gz');
    await File(jsonPath).writeAsBytes(gzipBytes, flush: true);

    String? sqliteCopyPath;
    final resolvedSqlitePath = sqliteFilePath ?? await _findDefaultSqlitePath();
    if (resolvedSqlitePath != null) {
      final src = File(resolvedSqlitePath);
      if (await src.exists()) {
        try {
          await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE);');
        } catch (_) {
          // Ignore on non-WAL or read-only executors.
        }
        sqliteCopyPath = p.join(targetDir.path, '${prefix}_$stamp.sqlite');
        await src.copy(sqliteCopyPath);
      }
    }

    String? csvFilePath;
    if (includeCsv) {
      csvFilePath = p.join(targetDir.path, '${prefix}_$stamp.csv');
      final csvContent = await _buildCsvSummary(existingTables);
      await File(csvFilePath).writeAsString(csvContent, flush: true);
    }

    await _pruneOldBackups(targetDir, prefix: prefix, keepLatest: 5);

    return BackupArtifacts(
      jsonFilePath: jsonPath,
      sqliteCopyPath: sqliteCopyPath,
      csvFilePath: csvFilePath,
      tableCounts: counts,
    );
  }

  static String _csvCell(Object? value) {
    if (value == null) return '';
    final str = value.toString();
    if (str.contains(',') ||
        str.contains('"') ||
        str.contains('\n') ||
        str.contains('\r')) {
      return '"${str.replaceAll('"', '""')}"';
    }
    return str;
  }

  Future<String> _buildCsvSummary(Set<String> existingTables) async {
    final buf = StringBuffer('\uFEFF'); // UTF-8 BOM for Excel Arabic support.
    buf.writeln('table,id,date_or_start,title_or_reason,value_or_score,updated_at,deleted_at');

    Future<void> appendRows(
      String table,
      String sql,
      List<Object?> Function(Map<String, dynamic> r) mapper,
    ) async {
      if (!existingTables.contains(table)) return;
      final rows = await _db.customSelect(sql).get();
      for (final row in rows) {
        final cols = [table, ...mapper(row.data)];
        buf.writeln(cols.map(_csvCell).join(','));
      }
    }

    await appendRows(
      'tasks',
      'SELECT id, date, title, is_completed, updated_at, deleted_at FROM tasks ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['title'],
        r['is_completed'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'daily_logs',
      'SELECT id, date, highlight, productivity_score, updated_at, deleted_at FROM daily_logs ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['highlight'] ?? '',
        r['productivity_score'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'pomodoro_sessions',
      'SELECT id, date, kind, actual_duration_sec, updated_at, deleted_at FROM pomodoro_sessions ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['kind'],
        r['actual_duration_sec'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'time_waste_entries',
      'SELECT id, date, reason, minutes, updated_at, deleted_at FROM time_waste_entries ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['reason'],
        r['minutes'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'calendar_events',
      'SELECT id, start_date, title, start_time, updated_at, deleted_at FROM calendar_events ORDER BY start_date DESC',
      (r) => [
        r['id'],
        r['start_date'],
        r['title'],
        r['start_time'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'challenges',
      'SELECT id, start_date, title, streak_threshold, updated_at, deleted_at FROM challenges ORDER BY start_date DESC',
      (r) => [
        r['id'],
        r['start_date'],
        r['title'],
        r['streak_threshold'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    return buf.toString();
  }

  /// Keeps only the [keepLatest] most recent backup sets for [prefix].
  Future<void> _pruneOldBackups(
    Directory targetDir, {
    required String prefix,
    required int keepLatest,
  }) async {
    try {
      final entries = await targetDir.list().toList();
      final jsonFiles = entries
          .whereType<File>()
          .where((f) {
            final name = p.basename(f.path);
            return name.startsWith('${prefix}_') &&
                (name.endsWith('.json.gz') || name.endsWith('.json'));
          })
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));

      if (jsonFiles.length <= keepLatest) return;

      for (final oldFile in jsonFiles.sublist(keepLatest)) {
        await oldFile.delete();
        final base = oldFile.path
            .replaceFirst(RegExp(r'\.json\.gz$'), '')
            .replaceFirst(RegExp(r'\.json$'), '');
        final pairedSqlite = File('$base.sqlite');
        if (await pairedSqlite.exists()) {
          await pairedSqlite.delete();
        }
        final pairedCsv = File('$base.csv');
        if (await pairedCsv.exists()) {
          await pairedCsv.delete();
        }
      }
    } catch (_) {
      // Non-fatal pruning error.
    }
  }

  static Future<Directory> _defaultBackupDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'muhasabat_backups'));
  }

  static Future<String?> _findDefaultSqlitePath() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final candidate = p.join(docs.path, 'muhasabat_al_nafs.sqlite');
      if (await File(candidate).exists()) return candidate;
      final support = await getApplicationSupportDirectory();
      final supportCandidate = p.join(support.path, 'muhasabat_al_nafs.sqlite');
      if (await File(supportCandidate).exists()) return supportCandidate;
    } catch (_) {
      // Ignore in test environments without platform channels.
    }
    return null;
  }
}

`

---

## lib/data/local/pre_migration_safety.dart
- **Path:** lib/data/local/pre_migration_safety.dart

`dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../core/utils/utc_time.dart';
import 'database.dart';
import 'local_backup_service.dart';

/// Checks `PRAGMA user_version` and creates a verified local backup BEFORE
/// Drift opens or runs `onUpgrade`, failing loudly on any error.
class PreMigrationSafety {
  const PreMigrationSafety._();

  static Future<String?> findDefaultSqlitePath() async {
    final docs = await getApplicationDocumentsDirectory();
    final docsCandidate = p.join(docs.path, 'muhasabat_al_nafs.sqlite');
    if (await File(docsCandidate).exists()) return docsCandidate;
    final support = await getApplicationSupportDirectory();
    final supportCandidate = p.join(support.path, 'muhasabat_al_nafs.sqlite');
    if (await File(supportCandidate).exists()) return supportCandidate;
    return null;
  }

  static Future<Directory> defaultBackupDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'muhasabat_backups'));
  }

  /// Reads SQLite `PRAGMA user_version` directly without opening Drift.
  static int readSqliteUserVersion(String sqlitePath) {
    final db = sqlite.sqlite3.open(sqlitePath, mode: sqlite.OpenMode.readOnly);
    try {
      final result = db.select('PRAGMA user_version;');
      if (result.isEmpty) return 0;
      return (result.first['user_version'] as num?)?.toInt() ?? 0;
    } finally {
      db.close();
    }
  }

  /// Ensures a raw SQLite copy + compressed JSON snapshot exists BEFORE Drift
  /// opens [sqliteFilePath] if `0 < PRAGMA user_version < targetSchemaVersion`.
  ///
  /// Throws on any I/O or SQLite error (never swallows exceptions silently).
  static Future<BackupArtifacts?> ensureBackupBeforeOpen({
    int targetSchemaVersion = AppDatabase.currentSchemaVersion,
    String? sqliteFilePath,
    Directory? backupDir,
  }) async {
    final resolvedPath = sqliteFilePath ?? await findDefaultSqlitePath();
    if (resolvedPath == null) return null;

    final dbFile = File(resolvedPath);
    if (!await dbFile.exists()) return null;

    final currentVersion = readSqliteUserVersion(resolvedPath);
    if (currentVersion <= 0 || currentVersion >= targetSchemaVersion) {
      return null;
    }

    final targetDir = backupDir ?? await defaultBackupDirectory();
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final stamp = UtcTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final prefix = 'pre_upgrade_v${currentVersion}_to_v$targetSchemaVersion';
    final sqliteCopyPath = p.join(targetDir.path, '${prefix}_$stamp.sqlite');
    final jsonPath = p.join(targetDir.path, '${prefix}_$stamp.json.gz');

    // Open raw sqlite3 directly (no Drift) to export JSON and checkpoint/copy.
    final rawDb = sqlite.sqlite3.open(resolvedPath);
    final payload = <String, dynamic>{
      'exported_at_utc': UtcTime.toIso(UtcTime.now()),
      'schema_version': currentVersion,
    };
    final counts = <String, int>{};

    try {
      final walFile = File('$resolvedPath-wal');
      if (await walFile.exists()) {
        rawDb.execute('PRAGMA wal_checkpoint(TRUNCATE);');
      }

      final tableRows = rawDb.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      );
      final existingTables = [
        for (final row in tableRows) row['name'] as String,
      ];

      for (final table in existingTables) {
        final rows = rawDb.select('SELECT * FROM "$table"');
        final list = <Map<String, dynamic>>[
          for (final r in rows)
            {
              for (final col in rows.columnNames) col: r[col],
            },
        ];
        payload[table] = list;
        counts[table] = list.length;
      }
    } finally {
      rawDb.close();
    }

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final gzipBytes = gzip.encode(utf8.encode(jsonString));
    await File(jsonPath).writeAsBytes(gzipBytes, flush: true);
    await dbFile.copy(sqliteCopyPath);

    return BackupArtifacts(
      jsonFilePath: jsonPath,
      sqliteCopyPath: sqliteCopyPath,
      tableCounts: counts,
    );
  }
}

typedef PreMigrationCheckRunner = Future<BackupArtifacts?> Function();

final preMigrationSafetyRunnerProvider =
    Provider<PreMigrationCheckRunner>((ref) {
  return () => PreMigrationSafety.ensureBackupBeforeOpen(
        targetSchemaVersion: AppDatabase.currentSchemaVersion,
      );
});

/// Initial pre-migration gate result computed synchronously before `runApp`
/// inside `main()`. Defaults to `AsyncData(null)` in widget tests unless
/// explicitly overridden to simulate startup failure.
final initialPreMigrationStateProvider =
    Provider<AsyncValue<BackupArtifacts?>>(
  (ref) => const AsyncData<BackupArtifacts?>(null),
);

class PreMigrationGateController
    extends Notifier<AsyncValue<BackupArtifacts?>> {
  @override
  AsyncValue<BackupArtifacts?> build() {
    return ref.watch(initialPreMigrationStateProvider);
  }

  Future<void> retry() async {
    state = const AsyncLoading<BackupArtifacts?>();
    try {
      final result = await ref.read(preMigrationSafetyRunnerProvider)();
      if (!ref.mounted) return;
      state = AsyncData<BackupArtifacts?>(result);
    } catch (err, st) {
      if (!ref.mounted) return;
      state = AsyncError<BackupArtifacts?>(err, st);
    }
  }
}

final preMigrationSafetyProvider = NotifierProvider<PreMigrationGateController,
    AsyncValue<BackupArtifacts?>>(
  PreMigrationGateController.new,
);

`

---

## lib/data/repositories/analytics_repository.dart
- **Path:** lib/data/repositories/analytics_repository.dart

`dart
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/waste_reason_helper.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';

enum AnalyticsPeriodType { today, week, month, custom }

class AnalyticsDayPoint {
  const AnalyticsDayPoint({
    required this.date,
    required this.completedTasks,
    required this.totalTasks,
    required this.wastedMinutes,
    required this.focusMinutes,
    required this.isOffDay,
    this.productivityScore,
    this.antiWasteScore,
  });

  final String date;
  final int completedTasks;
  final int totalTasks;
  final int wastedMinutes;
  final int focusMinutes;
  final bool isOffDay;
  final int? productivityScore;
  final int? antiWasteScore;

  double get completionRatio =>
      totalTasks == 0 ? 0.0 : completedTasks / totalTasks;
}

class ProjectFocusBreakdown {
  const ProjectFocusBreakdown({
    required this.projectId,
    required this.projectName,
    required this.colorHex,
    required this.focusMinutes,
    required this.ratio,
  });

  final String? projectId;
  final String? projectName;
  final String colorHex;
  final int focusMinutes;
  final double ratio;
}

class WasteReasonSummary {
  const WasteReasonSummary({
    required this.reason,
    required this.totalMinutes,
    required this.entryCount,
  });

  final String reason;
  final int totalMinutes;
  final int entryCount;
}

class PeakHourSummary {
  const PeakHourSummary({
    required this.hour,
    required this.totalMinutes,
  });

  final int hour;
  final int totalMinutes;
}

class GanttBlock {
  const GanttBlock({
    required this.isWaste,
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
  });

  final bool isWaste;
  final int startMinuteOfDay;
  final int endMinuteOfDay;
}

class GanttDaySummary {
  const GanttDaySummary({
    required this.date,
    required this.focusBlocks,
    required this.wasteBlocks,
    required this.unionMinutes,
  });

  final String date;
  final List<GanttBlock> focusBlocks;
  final List<GanttBlock> wasteBlocks;
  final int unionMinutes;
}

class ProjectEstimationAccuracy {
  const ProjectEstimationAccuracy({
    required this.projectId,
    required this.projectName,
    required this.colorHex,
    required this.estimatedMinutes,
    required this.actualFocusMinutes,
    required this.accuracyPercent,
  });

  final String? projectId;
  final String? projectName;
  final String colorHex;
  final int estimatedMinutes;
  final int actualFocusMinutes;
  final int accuracyPercent;
}

class PeriodAnalyticsData {
  const PeriodAnalyticsData({
    required this.startDate,
    required this.endDate,
    required this.completedTasks,
    required this.totalTasks,
    required this.avgProductivity,
    required this.avgAntiWaste,
    required this.totalWastedMinutes,
    required this.totalFocusMinutes,
    required this.completedPomodoros,
    required this.netFocusRatio,
    required this.projectBreakdown,
    required this.offDaysCount,
    required this.dayPoints,
    required this.topWasteReasons,
    required this.peakDistractionHour,
    this.yearlyHeatmap = const {},
    this.ganttDays = const [],
    this.estimationAccuracy = const [],
  });

  final String startDate;
  final String endDate;
  final int completedTasks;
  final int totalTasks;
  final double? avgProductivity;
  final double? avgAntiWaste;
  final int totalWastedMinutes;
  final int totalFocusMinutes;
  final int completedPomodoros;
  final double netFocusRatio;
  final List<ProjectFocusBreakdown> projectBreakdown;
  final int offDaysCount;
  final List<AnalyticsDayPoint> dayPoints;
  final List<WasteReasonSummary> topWasteReasons;
  final PeakHourSummary? peakDistractionHour;
  final Map<String, AnalyticsDayPoint> yearlyHeatmap;
  final List<GanttDaySummary> ganttDays;
  final List<ProjectEstimationAccuracy> estimationAccuracy;

  double get cumulativeRatio =>
      totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

  int get cumulativePercent => (cumulativeRatio * 100).round();

  int get netFocusPercent => (netFocusRatio * 100).round();
}

class AnalyticsRepository {
  AnalyticsRepository(this._db, {required this.userId});

  final AppDatabase _db;
  final String userId;

  static (String start, String end) computeWeekBounds({
    required String anchorDate,
    required int weekStartDay,
  }) {
    final anchorIso = LogicalDate.isoWeekday(anchorDate);
    final diffFromStart = (anchorIso - weekStartDay + 7) % 7;
    final start = LogicalDate.addDays(anchorDate, -diffFromStart);
    final end = LogicalDate.addDays(start, 6);
    return (start, end);
  }

  static (String start, String end) computeMonthBounds(String anchorDate) {
    final dt = LogicalDate.parseYmdUtc(anchorDate);
    final start = DateTime.utc(dt.year, dt.month, 1);
    final end = DateTime.utc(dt.year, dt.month + 1, 0);
    return (LogicalDate.formatYmd(start), LogicalDate.formatYmd(end));
  }

  static String shiftMonth(String anchorDate, int deltaMonths) {
    final dt = LogicalDate.parseYmdUtc(anchorDate);
    final shifted = DateTime.utc(dt.year, dt.month + deltaMonths, 1);
    return LogicalDate.formatYmd(shifted);
  }

  Future<PeriodAnalyticsData> loadPeriodAnalytics({
    required String startDate,
    required String endDate,
    required String todayDate,
  }) async {
    // 1. Load daily_logs, daily_stats, tasks, waste, and focus sessions.
    // Note: inbox_items are intentionally excluded from task ratios.
    final logs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();
    final logByDate = {for (final l in logs) l.date: l};

    final stats = await (_db.select(_db.dailyStats)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();
    final statByDate = {for (final s in stats) s.date: s};

    final dayCount = LogicalDate.daysBetween(startDate, endDate) + 1;
    final missingTaskDates = <String>[
      for (var i = 0; i < dayCount; i++)
        if (!statByDate.containsKey(LogicalDate.addDays(startDate, i)))
          LogicalDate.addDays(startDate, i),
    ];

    // Only query tasks for dates within [startDate, endDate] missing from daily_stats.
    final tasksByDate = <String, List<TaskItem>>{};
    if (missingTaskDates.isNotEmpty) {
      final periodTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.bucket.equals('scheduled') &
                t.date.isIn(missingTaskDates)))
          .get();
      for (final t in periodTasks) {
        if (t.date != null) {
          tasksByDate.putIfAbsent(t.date!, () => []).add(t);
        }
      }
    }

    final wasteEntries = await (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();

    final focusSessions = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.kind.equals('focus') &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();

    final focusByDate = <String, List<PomodoroSession>>{};
    final focusByProject = <String?, List<PomodoroSession>>{};
    for (final s in focusSessions) {
      focusByDate.putIfAbsent(s.date, () => []).add(s);
      focusByProject.putIfAbsent(s.projectId, () => []).add(s);
    }

    final projects = await (_db.select(_db.projects)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();
    final projectById = {for (final p in projects) p.id: p};

    final dayPoints = <AnalyticsDayPoint>[];

    var cumulativeDone = 0;
    var cumulativeTotal = 0;
    var offDaysCount = 0;
    var prodSum = 0;
    var prodCount = 0;
    var antiWasteSum = 0;
    var antiWasteCount = 0;

    for (var i = 0; i < dayCount; i++) {
      final date = LogicalDate.addDays(startDate, i);
      final log = logByDate[date];
      final isOff = log?.dayType == 'off';
      final cached = statByDate[date];

      int done;
      int total;
      if (cached != null) {
        done = cached.completedTasks;
        total = cached.totalTasks;
      } else {
        (done, total) = _computeLeafCounts(tasksByDate[date] ?? const []);
      }

      final wastedMin = cached?.wastedMinutes ??
          wasteEntries
              .where((w) => w.date == date)
              .fold<int>(0, (sum, w) => sum + w.minutes);

      final focusMin = cached?.focusMinutes ??
          (PomodoroMath.mergedFocusSeconds(focusByDate[date] ?? const []) ~/
              60);

      dayPoints.add(
        AnalyticsDayPoint(
          date: date,
          completedTasks: done,
          totalTasks: total,
          wastedMinutes: wastedMin,
          focusMinutes: focusMin,
          isOffDay: isOff,
          productivityScore: log?.productivityScore,
          antiWasteScore: log?.antiWasteScore,
        ),
      );

      if (isOff) {
        offDaysCount++;
      } else {
        cumulativeDone += done;
        cumulativeTotal += total;
        if (log?.productivityScore != null) {
          prodSum += log!.productivityScore!;
          prodCount++;
        }
        if (log?.antiWasteScore != null) {
          antiWasteSum += log!.antiWasteScore!;
          antiWasteCount++;
        }
      }
    }

    // 2. Overlap-safe focus totals and project breakdown (for Donut Chart).
    // Compute from exact seconds before rounding minutes so Donut slices sum
    // accurately to Total Focus.
    final totalFocusSec = PomodoroMath.mergedFocusSeconds(focusSessions);
    final totalFocusMinutes = totalFocusSec ~/ 60;
    final completedPomodoros =
        PomodoroMath.countCompletedPomodoros(focusSessions);

    final rawProjectSeconds = <String?, int>{};
    var totalProjectSeconds = 0;
    for (final entry in focusByProject.entries) {
      final secs = PomodoroMath.mergedFocusSeconds(entry.value);
      if (secs > 0) {
        rawProjectSeconds[entry.key] = secs;
        totalProjectSeconds += secs;
      }
    }

    final sortedEntries = rawProjectSeconds.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final projectMinutes = <String?, int>{};
    var assignedMinutes = 0;
    for (final entry in sortedEntries) {
      final m = entry.value ~/ 60;
      projectMinutes[entry.key] = m;
      assignedMinutes += m;
    }
    // Distribute any leftover whole minutes from seconds summation by largest
    // sub-minute remainder so project slice minutes match Total Focus.
    var remainderMinutes = math.max(0, totalFocusMinutes - assignedMinutes);
    if (remainderMinutes > 0 && sortedEntries.isNotEmpty) {
      final byRem = List<MapEntry<String?, int>>.from(sortedEntries)
        ..sort((a, b) => (b.value % 60).compareTo(a.value % 60));
      var idx = 0;
      while (remainderMinutes > 0 && idx < byRem.length) {
        final key = byRem[idx].key;
        projectMinutes[key] = (projectMinutes[key] ?? 0) + 1;
        remainderMinutes--;
        idx++;
      }
    }

    final projectBreakdown = <ProjectFocusBreakdown>[
      for (final entry in sortedEntries)
        if ((projectMinutes[entry.key] ?? 0) > 0 || entry.value > 0)
          ProjectFocusBreakdown(
            projectId: entry.key,
            projectName:
                entry.key == null ? null : projectById[entry.key!]?.name,
            colorHex: entry.key == null
                ? '#7C8581'
                : (projectById[entry.key!]?.colorHex ?? '#1F4E43'),
            focusMinutes: projectMinutes[entry.key] ?? 0,
            ratio: totalProjectSeconds == 0
                ? 0.0
                : entry.value / totalProjectSeconds,
          ),
    ]..sort((a, b) => b.focusMinutes.compareTo(a.focusMinutes));

    // 3. Time waste breakdown & Peak Distraction Hour (local hour from UTC).
    final reasonTotals = <String, ({int minutes, int count})>{};
    final hourTotals = <int, int>{};
    var totalWastedMinutes = 0;

    for (final entry in wasteEntries) {
      totalWastedMinutes += entry.minutes;
      final normalizedKey = WasteReasonHelper.normalizeKey(entry.reason);
      final prev = reasonTotals[normalizedKey];
      reasonTotals[normalizedKey] = (
        minutes: (prev?.minutes ?? 0) + entry.minutes,
        count: (prev?.count ?? 0) + 1,
      );

      final localHour = entry.occurredAt.toLocal().hour;
      hourTotals[localHour] = (hourTotals[localHour] ?? 0) + entry.minutes;
    }

    final netFocusRatio = PomodoroMath.netFocusRatio(
      focusMinutes: totalFocusMinutes,
      wastedMinutes: totalWastedMinutes,
    );

    final topWasteReasons = [
      for (final e in reasonTotals.entries)
        WasteReasonSummary(
          reason: e.key,
          totalMinutes: e.value.minutes,
          entryCount: e.value.count,
        ),
    ]..sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    PeakHourSummary? peakHour;
    for (final e in hourTotals.entries) {
      if (peakHour == null || e.value > peakHour.totalMinutes) {
        peakHour = PeakHourSummary(hour: e.key, totalMinutes: e.value);
      }
    }

    // 3b. Unified Gantt Timeline per day (Focus merged + Time Waste union).
    final wasteByDate = <String, List<TimeWasteEntry>>{};
    for (final w in wasteEntries) {
      wasteByDate.putIfAbsent(w.date, () => []).add(w);
    }

    final ganttDays = <GanttDaySummary>[];
    for (var i = 0; i < dayCount; i++) {
      final date = LogicalDate.addDays(startDate, i);
      final dayFocus = focusByDate[date] ?? const <PomodoroSession>[];
      final dayWaste = wasteByDate[date] ?? const <TimeWasteEntry>[];
      if (dayFocus.isEmpty && dayWaste.isEmpty) continue;

      final mergedFocusUtc = PomodoroMath.mergeFocusIntervals(dayFocus);
      final rawWasteUtc = <({DateTime start, DateTime end})>[
        for (final w in dayWaste)
          if (w.minutes > 0)
            (
              start: w.occurredAt.toUtc(),
              end: w.occurredAt.toUtc().add(Duration(minutes: w.minutes)),
            ),
      ];
      final mergedWasteUtc = PomodoroMath.mergeUtcIntervals(rawWasteUtc);
      final unionSec = PomodoroMath.mergedIntervalsSeconds([
        ...mergedFocusUtc,
        ...mergedWasteUtc,
      ]);

      int toMinuteOfDay(DateTime dtUtc, {bool clampEnd = false}) {
        final local = dtUtc.toLocal();
        final m = local.hour * 60 + local.minute;
        return clampEnd ? m.clamp(1, 1440) : m.clamp(0, 1439);
      }

      final focusBlocks = [
        for (final span in mergedFocusUtc)
          GanttBlock(
            isWaste: false,
            startMinuteOfDay: toMinuteOfDay(span.start),
            endMinuteOfDay: toMinuteOfDay(span.end, clampEnd: true),
          ),
      ];
      final wasteBlocks = [
        for (final span in mergedWasteUtc)
          GanttBlock(
            isWaste: true,
            startMinuteOfDay: toMinuteOfDay(span.start),
            endMinuteOfDay: toMinuteOfDay(span.end, clampEnd: true),
          ),
      ];

      ganttDays.add(
        GanttDaySummary(
          date: date,
          focusBlocks: focusBlocks,
          wasteBlocks: wasteBlocks,
          unionMinutes: (unionSec / 60).round(),
        ),
      );
    }

    // 3c. Estimation Accuracy per Project (SQL SUM/GROUP BY on scheduled leaf tasks).
    final estRows = await _db.customSelect(
      '''
      SELECT t.project_id AS project_id, SUM(t.estimated_minutes) AS total_est
      FROM tasks t
      WHERE t.user_id = ?
        AND t.deleted_at IS NULL
        AND t.bucket = 'scheduled'
        AND t.date >= ?
        AND t.date <= ?
        AND t.estimated_minutes > 0
        AND NOT EXISTS (
          SELECT 1 FROM tasks c
          WHERE c.parent_task_id = t.id
            AND c.deleted_at IS NULL
        )
      GROUP BY t.project_id
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(startDate),
        Variable.withString(endDate),
      ],
    ).get();
    final estimatedByProject = <String?, int>{
      for (final r in estRows)
        r.readNullable<String>('project_id'): r.read<int>('total_est'),
    };

    final estKeys = <String?>{
      ...estimatedByProject.keys,
      ...projectMinutes.keys,
    };
    final estimationAccuracy = <ProjectEstimationAccuracy>[];
    for (final pid in estKeys) {
      final est = estimatedByProject[pid] ?? 0;
      final actual = projectMinutes[pid] ?? 0;
      if (est <= 0 || actual <= 0) continue;
      final denom = math.max(est, actual);
      final accuracy =
          ((1.0 - ((actual - est).abs() / denom)).clamp(0.0, 1.0) * 100)
              .round();
      estimationAccuracy.add(
        ProjectEstimationAccuracy(
          projectId: pid,
          projectName: pid == null ? null : projectById[pid]?.name,
          colorHex: pid == null
              ? '#7C8581'
              : (projectById[pid]?.colorHex ?? '#1F4E43'),
          estimatedMinutes: est,
          actualFocusMinutes: actual,
          accuracyPercent: accuracy,
        ),
      );
    }
    estimationAccuracy.sort(
      (a, b) => b.estimatedMinutes.compareTo(a.estimatedMinutes),
    );

    return PeriodAnalyticsData(
      startDate: startDate,
      endDate: endDate,
      completedTasks: cumulativeDone,
      totalTasks: cumulativeTotal,
      avgProductivity: prodCount == 0 ? null : prodSum / prodCount,
      avgAntiWaste: antiWasteCount == 0 ? null : antiWasteSum / antiWasteCount,
      totalWastedMinutes: totalWastedMinutes,
      totalFocusMinutes: totalFocusMinutes,
      completedPomodoros: completedPomodoros,
      netFocusRatio: netFocusRatio,
      projectBreakdown: projectBreakdown,
      offDaysCount: offDaysCount,
      dayPoints: dayPoints,
      topWasteReasons: topWasteReasons,
      peakDistractionHour: peakHour,
      ganttDays: ganttDays,
      estimationAccuracy: estimationAccuracy,
    );
  }

  /// Loads the 182-day (26-week) heatmap independently so switching between
  /// Today/Week/Month never reloads 182 days of stats and logs.
  Future<Map<String, AnalyticsDayPoint>> loadYearlyHeatmap(
    String todayDate,
  ) async {
    final yearStart = LogicalDate.addDays(todayDate, -181);
    final yearStats = await (_db.select(_db.dailyStats)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.isBiggerOrEqualValue(yearStart) &
              t.date.isSmallerOrEqualValue(todayDate)))
        .get();
    final yearLogs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(yearStart) &
              t.date.isSmallerOrEqualValue(todayDate)))
        .get();

    final yearStatMap = {for (final s in yearStats) s.date: s};
    final yearLogMap = {for (final l in yearLogs) l.date: l};
    final heatmap = <String, AnalyticsDayPoint>{};

    for (var i = 0; i < 182; i++) {
      final date = LogicalDate.addDays(yearStart, i);
      final s = yearStatMap[date];
      final l = yearLogMap[date];
      if (s != null || l != null) {
        heatmap[date] = AnalyticsDayPoint(
          date: date,
          completedTasks: s?.completedTasks ?? 0,
          totalTasks: s?.totalTasks ?? 0,
          wastedMinutes: s?.wastedMinutes ?? 0,
          focusMinutes: s?.focusMinutes ?? 0,
          isOffDay: l?.dayType == 'off',
          productivityScore: l?.productivityScore,
          antiWasteScore: l?.antiWasteScore,
        );
      }
    }
    return heatmap;
  }

  static (int done, int total) _computeLeafCounts(List<TaskItem> tasks) {
    final childrenByParent = <String, List<TaskItem>>{};
    for (final t in tasks) {
      if (t.parentTaskId != null) {
        childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
      }
    }
    var done = 0;
    var total = 0;
    for (final parent in tasks.where((t) => t.parentTaskId == null)) {
      final subs = childrenByParent[parent.id] ?? const [];
      if (subs.isEmpty) {
        total++;
        if (parent.isCompleted) done++;
      } else {
        total += subs.length;
        done += subs.where((s) => s.isCompleted).length;
      }
    }
    return (done, total);
  }
}

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return AnalyticsRepository(db, userId: userId);
});

final analyticsDataVersionProvider = StreamProvider<String>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return db
      .customSelect(
        '''
    SELECT
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM daily_stats WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(SUM(COALESCE(productivity_score, -1)), 0) || ':' || COALESCE(SUM(COALESCE(anti_waste_score, -1)), 0) || ':' || COALESCE(SUM(CASE WHEN day_type = 'off' THEN 1 ELSE 0 END), 0) || ':' || COALESCE(SUM(CASE WHEN deleted_at IS NULL THEN 1 ELSE 0 END), 0) || ':' || COALESCE(MAX(server_updated_at), '') FROM daily_logs WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM tasks WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM pomodoro_sessions WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM time_waste_entries WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM projects WHERE user_id = ?), '') AS sig
    ''',
        variables: [
          for (var i = 0; i < 6; i++) Variable.withString(userId),
        ],
        readsFrom: {
          db.dailyStats,
          db.dailyLogs,
          db.tasks,
          db.pomodoroSessions,
          db.timeWasteEntries,
          db.projects,
        },
      )
      .watchSingle()
      .map((r) => r.read<String>('sig'))
      .distinct();
});

typedef PeriodAnalyticsArgs = ({
  String startDate,
  String endDate,
  String todayDate,
});

final periodAnalyticsProvider =
    FutureProvider.autoDispose.family<PeriodAnalyticsData, PeriodAnalyticsArgs>(
  (ref, args) async {
    await ref.watch(analyticsDataVersionProvider.future);
    return ref.watch(analyticsRepositoryProvider).loadPeriodAnalytics(
          startDate: args.startDate,
          endDate: args.endDate,
          todayDate: args.todayDate,
        );
  },
);

final yearlyHeatmapProvider =
    FutureProvider.family<Map<String, AnalyticsDayPoint>, String>(
  (ref, todayDate) async {
    await ref.watch(analyticsDataVersionProvider.future);
    return ref.watch(analyticsRepositoryProvider).loadYearlyHeatmap(todayDate);
  },
);

`

---

## lib/data/repositories/auth_repository.dart
- **Path:** lib/data/repositories/auth_repository.dart

`dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import '../../data/repositories/today_repository.dart';
import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/notes_helper.dart';
import '../../core/utils/notes_merge_helper.dart';
import '../../core/utils/utc_time.dart';

SupabaseClient? _tryGetSupabaseClient() {
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
}

class AuthStateSnapshot {
  const AuthStateSnapshot({
    required this.userId,
    required this.email,
    required this.isAuthenticated,
  });

  final String userId;
  final String? email;
  final bool isAuthenticated;

  static const guest = AuthStateSnapshot(
    userId: kDefaultLocalUserId,
    email: null,
    isAuthenticated: false,
  );
}

class AuthController extends Notifier<AuthStateSnapshot> {
  @override
  AuthStateSnapshot build() {
    final client = _tryGetSupabaseClient();
    if (client == null) return AuthStateSnapshot.guest;

    final sub = client.auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      if (user == null) {
        state = AuthStateSnapshot.guest;
      } else {
        state = AuthStateSnapshot(
          userId: user.id,
          email: user.email,
          isAuthenticated: true,
        );
      }
    });
    ref.onDispose(sub.cancel);

    final currentUser = client.auth.currentUser;
    if (currentUser == null) return AuthStateSnapshot.guest;
    return AuthStateSnapshot(
      userId: currentUser.id,
      email: currentUser.email,
      isAuthenticated: true,
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _tryGetSupabaseClient();
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    final res = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user != null) {
      await _migrateGuestDataToUser(user.id);
      state = AuthStateSnapshot(
        userId: user.id,
        email: user.email,
        isAuthenticated: true,
      );
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _tryGetSupabaseClient();
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    final res = await client.auth.signUp(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user != null && res.session != null) {
      await _migrateGuestDataToUser(user.id);
      state = AuthStateSnapshot(
        userId: user.id,
        email: user.email,
        isAuthenticated: true,
      );
      return true;
    }
    return false; // Email confirmation required if enabled in Supabase
  }

  Future<void> signOut() async {
    final client = _tryGetSupabaseClient();
    if (client != null) {
      await client.auth.signOut();
    }
    state = AuthStateSnapshot.guest;
  }

  /// Reassigns and merges any offline guest rows created under
  /// [kDefaultLocalUserId] into [newUserId] safely without UNIQUE collisions.
  Future<void> _migrateGuestDataToUser(String newUserId) async {
    final db = ref.read(appDatabaseProvider);
    await migrateGuestDataToUser(db, newUserId);
  }

  /// Exposed helper for safe guest-to-user migration on login and re-login.
  static Future<void> migrateGuestDataToUser(
    AppDatabase db,
    String newUserId,
  ) async {
    if (newUserId == kDefaultLocalUserId) return;
    final now = UtcTime.now();

    await db.transaction(() async {
      // Settings: id must equal userId on Supabase.
      final guestSettings = await (db.select(db.settings)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .getSingleOrNull();
      final existingUserSettings = await (db.select(db.settings)
            ..where((t) => t.id.equals(newUserId)))
          .getSingleOrNull();
      if (guestSettings != null && existingUserSettings == null) {
        await db.into(db.settings).insert(
              SettingsCompanion.insert(
                id: newUserId,
                userId: newUserId,
                weekStartDay: Value(guestSettings.weekStartDay),
                dayCutoffHour: Value(guestSettings.dayCutoffHour),
                reminderTime: Value(guestSettings.reminderTime),
                morningReminderTime: Value(guestSettings.morningReminderTime),
                streakThresholdDefault:
                    Value(guestSettings.streakThresholdDefault),
                pomodoroFocusMin: Value(guestSettings.pomodoroFocusMin),
                pomodoroBreakMin: Value(guestSettings.pomodoroBreakMin),
                monthlyTargetPercent: Value(guestSettings.monthlyTargetPercent),
                shortBreakMin: Value(guestSettings.shortBreakMin),
                longBreakMin: Value(guestSettings.longBreakMin),
                longBreakInterval: Value(guestSettings.longBreakInterval),
                autoStartPomodoro: Value(guestSettings.autoStartPomodoro),
                autoStartBreak: Value(guestSettings.autoStartBreak),
                disableBreaks: Value(guestSettings.disableBreaks),
                endingSoonAlertMin: Value(guestSettings.endingSoonAlertMin),
                dailyFocusBudgetMin: Value(guestSettings.dailyFocusBudgetMin),
                effectiveDayHours: Value(guestSettings.effectiveDayHours),
                defaultTaskEstimateMin:
                    Value(guestSettings.defaultTaskEstimateMin),
                weeklyReviewDay: Value(guestSettings.weeklyReviewDay),
                createdAt: guestSettings.createdAt,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await (db.delete(db.settings)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .go();

      // 1) Detect & merge colliding (newUserId, date) rows in daily_logs BEFORE
      // updating user_id to avoid UNIQUE(user_id, date) constraint crashes.
      final guestLogs = await (db.select(db.dailyLogs)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .get();
      for (final gLog in guestLogs) {
        final existingUserLog = await (db.select(db.dailyLogs)
              ..where((t) =>
                  t.userId.equals(newUserId) & t.date.equals(gLog.date)))
            .getSingleOrNull();
        if (existingUserLog != null) {
          final mergedNotes = NotesMergeHelper.merge(
            localText: gLog.notesText,
            remoteText: existingUserLog.notesText,
          );
          final mergedTags = NotesHelper.extractAndNormalizeTags(mergedNotes);
          await (db.update(db.dailyLogs)
                ..where((t) => t.id.equals(existingUserLog.id)))
              .write(
            DailyLogsCompanion(
              notesText: Value(mergedNotes),
              extractedTags: Value(mergedTags),
              productivityScore: Value(
                existingUserLog.productivityScore ?? gLog.productivityScore,
              ),
              antiWasteScore: Value(
                existingUserLog.antiWasteScore ?? gLog.antiWasteScore,
              ),
              highlight: Value(
                (existingUserLog.highlight?.isNotEmpty ?? false)
                    ? existingUserLog.highlight
                    : gLog.highlight,
              ),
              dayType: Value(
                existingUserLog.dayType != 'normal'
                    ? existingUserLog.dayType
                    : gLog.dayType,
              ),
              sleepHours: Value(existingUserLog.sleepHours ?? gLog.sleepHours),
              energyLevel:
                  Value(existingUserLog.energyLevel ?? gLog.energyLevel),
              closedAt: Value(existingUserLog.closedAt ?? gLog.closedAt),
              deletedAt: existingUserLog.deletedAt != null &&
                      gLog.deletedAt == null
                  ? const Value(null)
                  : Value(existingUserLog.deletedAt),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
          await (db.delete(db.dailyLogs)..where((t) => t.id.equals(gLog.id)))
              .go();
        }
      }

      // 2) Delete colliding guest daily_stats rows (recomputed lazily/on sync).
      await db.customStatement(
        'DELETE FROM daily_stats WHERE user_id = ? AND date IN (SELECT date FROM daily_stats WHERE user_id = ?)',
        [kDefaultLocalUserId, newUserId],
      );

      // 3) Resolve colliding (newUserId, week_start_date) rows in weekly_reviews.
      final guestReviews = await (db.select(db.weeklyReviews)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .get();
      for (final gRev in guestReviews) {
        final existingRev = await (db.select(db.weeklyReviews)
              ..where((t) =>
                  t.userId.equals(newUserId) &
                  t.weekStartDate.equals(gRev.weekStartDate)))
            .getSingleOrNull();
        if (existingRev != null) {
          final mergedAdj = NotesMergeHelper.merge(
            localText: gRev.nextWeekAdjustment,
            remoteText: existingRev.nextWeekAdjustment,
          );
          await (db.update(db.weeklyReviews)
                ..where((t) => t.id.equals(existingRev.id)))
              .write(
            WeeklyReviewsCompanion(
              nextWeekAdjustment: Value(mergedAdj),
              deletedAt: existingRev.deletedAt != null && gRev.deletedAt == null
                  ? const Value(null)
                  : Value(existingRev.deletedAt),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
          await (db.delete(db.weeklyReviews)
                ..where((t) => t.id.equals(gRev.id)))
              .go();
        }
      }

      // Reassign user_id on user-owned tables and mark unsynced.
      for (final tableSql in [
        'projects',
        'inbox_items',
        'daily_logs',
        'recurring_tasks',
        'tasks',
        'challenges',
        'challenge_logs',
        'weekly_reviews',
        'pomodoro_sessions',
        'time_waste_entries',
        'calendar_events',
      ]) {
        await db.customStatement(
          'UPDATE $tableSql SET user_id = ?, is_synced = 0 WHERE user_id = ?',
          [newUserId, kDefaultLocalUserId],
        );
      }
      await db.customStatement(
        'UPDATE daily_stats SET user_id = ? WHERE user_id = ?',
        [newUserId, kDefaultLocalUserId],
      );
      await db.customStatement(
        'UPDATE active_timers SET user_id = ? WHERE user_id = ?',
        [newUserId, kDefaultLocalUserId],
      );
      // Ensure deterministic IDs for daily_logs match the new userId where safe.
      final logs = await (db.select(db.dailyLogs)
            ..where((t) => t.userId.equals(newUserId)))
          .get();
      for (final log in logs) {
        final expectedId = DeterministicUuid.forDailyLog(
          userId: newUserId,
          date: log.date,
        );
        if (log.id != expectedId) {
          final conflict = await (db.select(db.dailyLogs)
                ..where((t) => t.id.equals(expectedId)))
              .getSingleOrNull();
          if (conflict == null) {
            await db.customStatement(
              'UPDATE daily_logs SET id = ? WHERE id = ?',
              [expectedId, log.id],
            );
          }
        }
      }

      // Ensure deterministic IDs for weekly_reviews match the new userId where safe.
      final reviews = await (db.select(db.weeklyReviews)
            ..where((t) => t.userId.equals(newUserId)))
          .get();
      for (final review in reviews) {
        final expectedId = DeterministicUuid.forWeeklyReview(
          userId: newUserId,
          weekStartDate: review.weekStartDate,
        );
        if (review.id != expectedId) {
          final conflict = await (db.select(db.weeklyReviews)
                ..where((t) => t.id.equals(expectedId)))
              .getSingleOrNull();
          if (conflict == null) {
            await db.customStatement(
              'UPDATE weekly_reviews SET id = ? WHERE id = ?',
              [expectedId, review.id],
            );
          }
        }
      }
    });
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthStateSnapshot>(AuthController.new);

final activeUserIdProvider = Provider<String>((ref) {
  return ref.watch(authControllerProvider).userId;
});

`

---

## lib/data/repositories/calendar_events_repository.dart
- **Path:** lib/data/repositories/calendar_events_repository.dart

`dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/logical_date.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';

/// Offline-first repository for calendar events (`calendar_events`).
///
/// Events represent fixed appointments, lectures, and time blocks. They are
/// expanded virtually on read via [occursOnDate] (zero generated child rows)
/// and are strictly excluded from daily task completion percentages.
class CalendarEventsRepository {
  CalendarEventsRepository(this._db, {required this.userId});

  final AppDatabase _db;
  final String userId;

  static const Uuid _uuid = Uuid();

  /// Returns whether [event] occurs on calendar date [ymd] (`YYYY-MM-DD`).
  ///
  /// - Single-day events have `endDate == null && (daysOfWeek == null || empty)`
  ///   and match only `ymd == startDate`.
  /// - Date-range / repeating events match `startDate <= ymd <= (endDate ?? ∞)`
  ///   and, when `daysOfWeek` is non-empty, `LogicalDate.isoWeekday(ymd)` must
  ///   be contained in `daysOfWeek` (ISO 1=Mon .. 7=Sun).
  static bool occursOnDate(CalendarEvent event, String ymd) {
    if (event.deletedAt != null) return false;
    if (ymd.compareTo(event.startDate) < 0) return false;

    final days = event.daysOfWeek;
    final hasDays = days != null && days.isNotEmpty;
    if (event.endDate != null) {
      if (ymd.compareTo(event.endDate!) > 0) return false;
    } else if (!hasDays) {
      // Single-day non-repeating event.
      return ymd == event.startDate;
    }

    if (hasDays) {
      final weekday = LogicalDate.isoWeekday(ymd);
      if (!days.contains(weekday)) return false;
    }
    return true;
  }

  /// Watches all active (non-deleted) calendar events ordered by `startDate`,
  /// then `startTime`.
  Stream<List<CalendarEvent>> watchAllEvents() {
    return (_db.select(_db.calendarEvents)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.startDate),
            (t) => OrderingTerm.asc(t.startTime),
          ]))
        .watch();
  }

  /// Virtually expands all active events matching [ymd], sorted by `startTime`.
  Stream<List<CalendarEvent>> watchEventsForDate(String ymd) {
    return watchAllEvents().map((all) {
      final matched = [
        for (final ev in all)
          if (occursOnDate(ev, ymd)) ev,
      ]..sort((a, b) => a.startTime.compareTo(b.startTime));
      return matched;
    });
  }

  /// Creates a new calendar event marked dirty (`isSynced = false`).
  Future<CalendarEvent> createEvent({
    required String title,
    required String startDate,
    String? endDate,
    required String startTime,
    required String endTime,
    List<int>? daysOfWeek,
    String? note,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title must not be empty');
    }
    final now = UtcTime.now();
    final id = _uuid.v4();
    final normalizedDays = (daysOfWeek == null || daysOfWeek.isEmpty)
        ? null
        : (daysOfWeek.toSet().toList()..sort());
    final normalizedNote = note?.trim();

    await _db.into(_db.calendarEvents).insert(
          CalendarEventsCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            startDate: startDate,
            endDate: Value(endDate),
            startTime: startTime,
            endTime: endTime,
            daysOfWeek: Value(normalizedDays),
            note: Value(
              normalizedNote == null || normalizedNote.isEmpty
                  ? null
                  : normalizedNote,
            ),
            createdAt: now,
            updatedAt: now,
            isSynced: const Value(false),
          ),
        );

    return (_db.select(_db.calendarEvents)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  /// Updates an existing calendar event and marks it dirty (`isSynced = false`).
  Future<void> updateEvent({
    required String id,
    required String title,
    required String startDate,
    String? endDate,
    required String startTime,
    required String endTime,
    List<int>? daysOfWeek,
    String? note,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title must not be empty');
    }
    final now = UtcTime.now();
    final normalizedDays = (daysOfWeek == null || daysOfWeek.isEmpty)
        ? null
        : (daysOfWeek.toSet().toList()..sort());
    final normalizedNote = note?.trim();

    await (_db.update(_db.calendarEvents)..where((t) => t.id.equals(id))).write(
      CalendarEventsCompanion(
        title: Value(trimmed),
        startDate: Value(startDate),
        endDate: Value(endDate),
        startTime: Value(startTime),
        endTime: Value(endTime),
        daysOfWeek: Value(normalizedDays),
        note: Value(
          normalizedNote == null || normalizedNote.isEmpty
              ? null
              : normalizedNote,
        ),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  /// Soft-deletes a calendar event so tombstone sync propagates.
  Future<void> deleteEvent(String id) async {
    final now = UtcTime.now();
    await (_db.update(_db.calendarEvents)..where((t) => t.id.equals(id))).write(
      CalendarEventsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }
}

final calendarEventsRepositoryProvider =
    Provider<CalendarEventsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return CalendarEventsRepository(db, userId: userId);
});

final allCalendarEventsStreamProvider =
    StreamProvider<List<CalendarEvent>>((ref) {
  return ref.watch(calendarEventsRepositoryProvider).watchAllEvents();
});

final calendarEventsForDateProvider =
    StreamProvider.family<List<CalendarEvent>, String>((ref, ymd) {
  return ref.watch(calendarEventsRepositoryProvider).watchEventsForDate(ymd);
});

`

---

## lib/data/repositories/challenges_repository.dart
- **Path:** lib/data/repositories/challenges_repository.dart

`dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';

class ChallengeWithLogs {
  const ChallengeWithLogs({
    required this.challenge,
    required this.logs,
    required this.currentStreak,
    required this.averageScore,
  });

  final Challenge challenge;
  final List<ChallengeLog> logs;
  final int currentStreak;
  final double? averageScore;
}

class ChallengesRepository {
  ChallengesRepository(this._db, {required this.userId});

  final AppDatabase _db;
  final String userId;

  Stream<List<Challenge>> watchChallenges() {
    return (_db.select(_db.challenges)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.isActive),
            (t) => OrderingTerm.desc(t.startDate),
          ]))
        .watch();
  }

  Stream<ChallengeWithLogs?> watchChallengeDetail({
    required String challengeId,
    required String todayDate,
  }) {
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: {_db.challenges, _db.challengeLogs, _db.dailyLogs},
    );

    return trigger.watch().asyncMap((_) async {
      final challenge = await (_db.select(_db.challenges)
            ..where((t) => t.id.equals(challengeId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (challenge == null) return null;
      return _buildChallengeWithLogs(challenge, todayDate);
    });
  }

  Stream<List<ChallengeWithLogs>> watchChallengesWithSummary(String todayDate) {
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: {_db.challenges, _db.challengeLogs, _db.dailyLogs},
    );

    return trigger.watch().asyncMap((_) async {
      final list = await (_db.select(_db.challenges)
            ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.isActive),
              (t) => OrderingTerm.desc(t.startDate),
            ]))
          .get();
      if (list.isEmpty) return const <ChallengeWithLogs>[];

      final challengeIds = [for (final c in list) c.id];
      final minStartDate = list
          .map((c) => c.startDate)
          .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);

      // Batch-fetch all challenge logs and all off-days once (no N+1 loop).
      final allLogs = await (_db.select(_db.challengeLogs)
            ..where((t) =>
                t.challengeId.isIn(challengeIds) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .get();
      final logsByChallenge = <String, List<ChallengeLog>>{};
      for (final log in allLogs) {
        logsByChallenge.putIfAbsent(log.challengeId, () => []).add(log);
      }

      final offLogs = await (_db.select(_db.dailyLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.dayType.equals('off') &
                t.deletedAt.isNull() &
                t.date.isBiggerOrEqualValue(minStartDate) &
                t.date.isSmallerOrEqualValue(todayDate)))
          .get();
      final offDates = {for (final l in offLogs) l.date};

      final results = <ChallengeWithLogs>[];
      for (final challenge in list) {
        final logs = logsByChallenge[challenge.id] ?? const <ChallengeLog>[];
        final filteredOffDates = {
          for (final d in offDates)
            if (d.compareTo(challenge.startDate) >= 0) d,
        };
        final streak = computeStreak(
          challenge: challenge,
          logs: logs,
          offDates: filteredOffDates,
          todayDate: todayDate,
        );
        final avg = logs.isEmpty
            ? null
            : logs.fold<int>(0, (sum, l) => sum + l.score) / logs.length;

        results.add(
          ChallengeWithLogs(
            challenge: challenge,
            logs: logs,
            currentStreak: streak,
            averageScore: avg,
          ),
        );
      }
      return results;
    });
  }

  Future<ChallengeWithLogs> _buildChallengeWithLogs(
    Challenge challenge,
    String todayDate,
  ) async {
    final logs = await (_db.select(_db.challengeLogs)
          ..where((t) =>
              t.challengeId.equals(challenge.id) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();

    final offLogs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.dayType.equals('off') &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(challenge.startDate) &
              t.date.isSmallerOrEqualValue(todayDate)))
        .get();
    final offDates = offLogs.map((l) => l.date).toSet();

    final streak = computeStreak(
      challenge: challenge,
      logs: logs,
      offDates: offDates,
      todayDate: todayDate,
    );

    final avg = logs.isEmpty
        ? null
        : logs.fold<int>(0, (sum, l) => sum + l.score) / logs.length;

    return ChallengeWithLogs(
      challenge: challenge,
      logs: logs,
      currentStreak: streak,
      averageScore: avg,
    );
  }

  /// Computes consecutive days meeting `challenge.streakThreshold` up to
  /// `min(todayDate, challenge.endDate)`. Off days never break the streak.
  static int computeStreak({
    required Challenge challenge,
    required List<ChallengeLog> logs,
    required Set<String> offDates,
    required String todayDate,
  }) {
    if (todayDate.compareTo(challenge.startDate) < 0) return 0;

    final endBound = todayDate.compareTo(challenge.endDate) <= 0
        ? todayDate
        : challenge.endDate;
    final logByDate = {for (final l in logs) l.date: l};

    var streak = 0;
    var cursor = endBound;
    while (cursor.compareTo(challenge.startDate) >= 0) {
      final log = logByDate[cursor];
      if (log != null && log.score >= challenge.streakThreshold) {
        streak++;
        cursor = LogicalDate.addDays(cursor, -1);
      } else if (offDates.contains(cursor)) {
        cursor = LogicalDate.addDays(cursor, -1);
      } else if (cursor == todayDate && log == null) {
        // Today hasn't been logged yet; keep yesterday's streak alive.
        cursor = LogicalDate.addDays(cursor, -1);
      } else {
        break;
      }
    }
    return streak;
  }

  /// Computes a balanced 0..10 initial score suggestion from day discipline.
  static int computeSuggestedInitialScore({
    required int completedTasks,
    required int totalTasks,
    required int focusMinutes,
    required int wastedMinutes,
  }) {
    if (totalTasks == 0 && focusMinutes == 0 && wastedMinutes == 0) {
      return 7;
    }
    final taskRatio =
        totalTasks == 0 ? 0.65 : (completedTasks / totalTasks).clamp(0.0, 1.0);
    final netFocusRatio = PomodoroMath.netFocusRatio(
      focusMinutes: focusMinutes,
      wastedMinutes: wastedMinutes,
    );
    final focusVolume = (focusMinutes / 120.0).clamp(0.0, 1.0);
    return ((taskRatio * 4.5) + (netFocusRatio * 3.5) + (focusVolume * 2.0))
        .round()
        .clamp(0, 10);
  }

  /// Reads today's `daily_stats` / live rows to suggest an initial score `0..10`.
  Future<int> computeSuggestedScoreForDate(String ymd) async {
    final stat = await (_db.select(_db.dailyStats)
          ..where((t) => t.userId.equals(userId) & t.date.equals(ymd)))
        .getSingleOrNull();
    if (stat != null) {
      return computeSuggestedInitialScore(
        completedTasks: stat.completedTasks,
        totalTasks: stat.totalTasks,
        focusMinutes: stat.focusMinutes,
        wastedMinutes: stat.wastedMinutes,
      );
    }

    final tasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.bucket.equals('scheduled') &
              t.date.equals(ymd) &
              t.deletedAt.isNull()))
        .get();
    final waste = await (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(ymd) &
              t.deletedAt.isNull()))
        .get();
    final focus = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(ymd) &
              t.kind.equals('focus') &
              t.deletedAt.isNull()))
        .get();

    final leafTasks = [
      for (final t in tasks)
        if (!tasks.any((c) => c.parentTaskId == t.id)) t,
    ];
    final done = leafTasks.where((t) => t.isCompleted).length;
    final wastedMin = waste.fold<int>(0, (s, w) => s + w.minutes);
    final focusMin = PomodoroMath.mergedFocusSeconds(focus) ~/ 60;

    return computeSuggestedInitialScore(
      completedTasks: done,
      totalTasks: leafTasks.length,
      focusMinutes: focusMin,
      wastedMinutes: wastedMin,
    );
  }

  Future<String> createChallenge({
    required String title,
    required String startDate,
    required String endDate,
    int? streakThreshold,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Challenge title cannot be empty.');
    }
    if (endDate.compareTo(startDate) < 0) {
      throw ArgumentError('End date must be on or after start date.');
    }

    var threshold = streakThreshold;
    if (threshold == null) {
      final setting = await (_db.select(_db.settings)
            ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      threshold = setting?.streakThresholdDefault ?? 7;
    }

    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.challenges).insert(
          ChallengesCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            startDate: startDate,
            endDate: endDate,
            streakThreshold: Value(threshold.clamp(0, 10)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> extendChallenge({
    required String challengeId,
    required String newEndDate,
  }) async {
    final existing = await (_db.select(_db.challenges)
          ..where((t) => t.id.equals(challengeId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (existing == null) return;
    if (newEndDate.compareTo(existing.startDate) < 0) {
      throw ArgumentError('New end date cannot precede start date.');
    }

    await (_db.update(_db.challenges)..where((t) => t.id.equals(challengeId)))
        .write(
      ChallengesCompanion(
        endDate: Value(newEndDate),
        isActive: const Value(true),
        updatedAt: Value(UtcTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> toggleChallengeActive(String challengeId, bool isActive) async {
    await (_db.update(_db.challenges)..where((t) => t.id.equals(challengeId)))
        .write(
      ChallengesCompanion(
        isActive: Value(isActive),
        updatedAt: Value(UtcTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> softDeleteChallenge(String challengeId) async {
    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.challengeLogs)
            ..where((t) =>
                t.challengeId.equals(challengeId) & t.deletedAt.isNull()))
          .write(
        ChallengeLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      await (_db.update(_db.challenges)..where((t) => t.id.equals(challengeId)))
          .write(
        ChallengesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
  }

  Future<void> logChallengeDay({
    required String challengeId,
    required String date,
    required int score,
    String? lowScoreReason,
  }) async {
    final clampedScore = score.clamp(0, 10);
    final now = UtcTime.now();
    final existing = await (_db.select(_db.challengeLogs)
          ..where((t) =>
              t.challengeId.equals(challengeId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();

    final reasonText =
        lowScoreReason != null && lowScoreReason.trim().isNotEmpty
            ? lowScoreReason.trim()
            : null;

    if (existing != null) {
      await (_db.update(_db.challengeLogs)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        ChallengeLogsCompanion(
          score: Value(clampedScore),
          lowScoreReason: Value(reasonText),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return;
    }

    final id = DeterministicUuid.forChallengeLog(
      challengeId: challengeId,
      date: date,
    );
    await _db.into(_db.challengeLogs).insertOnConflictUpdate(
          ChallengeLogsCompanion.insert(
            id: id,
            userId: userId,
            challengeId: challengeId,
            date: date,
            score: clampedScore,
            lowScoreReason: Value(reasonText),
            createdAt: now,
            updatedAt: now,
            deletedAt: const Value(null),
            isSynced: const Value(false),
          ),
        );
  }
}

final challengesRepositoryProvider = Provider<ChallengesRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return ChallengesRepository(db, userId: userId);
});

`

---

## lib/data/repositories/inbox_repository.dart
- **Path:** lib/data/repositories/inbox_repository.dart

`dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';
import 'today_repository.dart';

/// Bridges Inbox operations directly onto `tasks WHERE bucket = 'inbox'`.
class InboxRepository {
  InboxRepository(
    this._db, {
    required this._todayRepository,
    this.userId = kDefaultLocalUserId,
  });

  final AppDatabase _db;
  final TodayRepository _todayRepository;
  final String userId;

  static const int maxNoteLength = 2000;

  /// Watches active Inbox tasks (`bucket = 'inbox'`, uncompleted, non-deleted).
  Stream<List<TaskItem>> watchInboxItems({bool includeArchived = false}) {
    return (_db.select(_db.tasks)
          ..where((t) {
            final base = t.userId.equals(userId) &
                t.bucket.equals('inbox') &
                t.parentTaskId.isNull() &
                t.deletedAt.isNull();
            return includeArchived ? base : (base & t.isCompleted.equals(false));
          })
          ..orderBy([
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  Future<String> addInboxItem({
    required String title,
    String? projectId,
    int estimatedMinutes = 0,
    int priority = 0,
    String? note,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Inbox item title cannot be empty.');
    }
    final cleanNote = _clampNote(note);
    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            date: const Value(null),
            bucket: const Value('inbox'),
            plannedWeekStart: const Value(null),
            projectId: Value(projectId),
            estimatedMinutes: Value(estimatedMinutes.clamp(0, 1440)),
            priority: Value(priority.clamp(0, 3)),
            note: Value(cleanNote),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> updateInboxItem({
    required String id,
    String? title,
    String? projectId,
    bool clearProjectId = false,
    int? estimatedMinutes,
    int? priority,
    String? note,
    bool clearNote = false,
  }) async {
    final now = UtcTime.now();
    await (_db.update(_db.tasks)
          ..where((t) =>
              t.id.equals(id) &
              t.bucket.equals('inbox') &
              t.deletedAt.isNull()))
        .write(
      TasksCompanion(
        title: title != null && title.trim().isNotEmpty
            ? Value(title.trim())
            : const Value.absent(),
        projectId: clearProjectId
            ? const Value(null)
            : (projectId != null ? Value(projectId) : const Value.absent()),
        estimatedMinutes: estimatedMinutes != null
            ? Value(estimatedMinutes.clamp(0, 1440))
            : const Value.absent(),
        priority: priority != null
            ? Value(priority.clamp(0, 3))
            : const Value.absent(),
        note: clearNote
            ? const Value(null)
            : (note != null ? Value(_clampNote(note)) : const Value.absent()),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> softDeleteInboxItem(String id) async {
    final now = UtcTime.now();
    await (_db.update(_db.tasks)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .write(
      TasksCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  /// Schedules an active Inbox task (`bucket = 'inbox'`) to [targetDate] by
  /// converting it atomically into a `'scheduled'` task in `tasks`.
  /// Rejects archived, completed, or already-scheduled items.
  Future<String> scheduleToDate({
    required String inboxItemId,
    required String targetDate,
  }) async {
    final item = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(inboxItemId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (item == null || item.bucket != 'inbox' || item.isCompleted) {
      throw StateError('Inbox item does not exist or is already scheduled.');
    }

    await _todayRepository.ensureDailyLog(targetDate);
    await _todayRepository.assertDayNotFrozen(targetDate);

    final now = UtcTime.now();

    await _db.transaction(() async {
      final orderRow = await _db.customSelect(
        'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND date = ? AND deleted_at IS NULL',
        variables: [
          Variable.withString(userId),
          Variable.withString(targetDate),
        ],
      ).getSingle();
      final nextOrder = orderRow.read<int>('next_order');

      await (_db.update(_db.tasks)
            ..where((t) =>
                t.id.equals(inboxItemId) &
                t.bucket.equals('inbox') &
                t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          bucket: const Value('scheduled'),
          date: Value(targetDate),
          plannedWeekStart: const Value(null),
          sortOrder: Value(nextOrder),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });

    await _todayRepository.recomputeDailyStat(targetDate);
    return inboxItemId;
  }

  static String? _clampNote(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length > maxNoteLength
        ? trimmed.substring(0, maxNoteLength)
        : trimmed;
  }
}

final inboxRepositoryProvider = Provider<InboxRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  final todayRepo = ref.watch(todayRepositoryProvider);
  return InboxRepository(
    db,
    todayRepository: todayRepo,
    userId: userId,
  );
});

final inboxItemsStreamProvider = StreamProvider<List<TaskItem>>((ref) {
  return ref.watch(inboxRepositoryProvider).watchInboxItems();
});

`

---

## lib/data/repositories/pomodoro_repository.dart
- **Path:** lib/data/repositories/pomodoro_repository.dart

`dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';
import 'today_repository.dart';

class PomodoroRepository {
  PomodoroRepository(
    this._db, {
    required this._todayRepository,
    this.userId = kDefaultLocalUserId,
  });

  final AppDatabase _db;
  final TodayRepository _todayRepository;
  final String userId;

  static const String activeTimerRowId = 'current';

  Future<ActiveTimer?> loadActiveTimer() {
    return (_db.select(_db.activeTimers)
          ..where((t) =>
              t.id.equals(activeTimerRowId) & t.userId.equals(userId)))
        .getSingleOrNull();
  }

  Future<void> upsertActiveTimer({
    required String sessionId,
    required String logicalDate,
    String? taskId,
    String? projectId,
    required String mode,
    String phase = 'focus',
    required int plannedDurationSec,
    required DateTime startedAtUtc,
    DateTime? pausedAtUtc,
    required int accumulatedPausedSec,
  }) async {
    await _db.into(_db.activeTimers).insertOnConflictUpdate(
          ActiveTimersCompanion.insert(
            id: const Value(activeTimerRowId),
            userId: userId,
            sessionId: sessionId,
            logicalDate: logicalDate,
            taskId: Value(taskId),
            projectId: Value(projectId),
            mode: Value(mode),
            phase: Value(phase),
            plannedDurationSec: Value(plannedDurationSec),
            startedAt: startedAtUtc.toUtc(),
            pausedAt: Value(pausedAtUtc?.toUtc()),
            accumulatedPausedSec: Value(accumulatedPausedSec),
          ),
        );
  }

  Future<void> clearActiveTimer() async {
    await (_db.delete(_db.activeTimers)
          ..where((t) => t.id.equals(activeTimerRowId)))
        .go();
  }

  Stream<List<PomodoroSession>> watchDayFocusSessions(String date) {
    return (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.kind.equals('focus') &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .watch();
  }

  Future<String> saveFocusSession({
    String? sessionId,
    required String logicalDate,
    required DateTime startedAtUtc,
    required DateTime endedAtUtc,
    required String mode,
    required int plannedDurationSec,
    required int actualDurationSec,
    required bool completed,
    required bool wasInterrupted,
    required bool isManual,
    String kind = 'focus',
    String? taskId,
    String? projectId,
  }) async {
    await _todayRepository.ensureDailyLog(logicalDate);

    // Resolve project_id from task if not explicitly provided and promote
    // unscheduled tasks (`inbox` / `someday` / `this_week`) on focus sessions.
    var resolvedProjectId = projectId;
    if (taskId != null) {
      final task = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (task != null) {
        resolvedProjectId ??= task.projectId;
        if (kind == 'focus' &&
            (task.bucket != 'scheduled' || task.date == null)) {
          await _todayRepository.promoteUnscheduledTaskToToday(
            taskId: taskId,
            todayDate: logicalDate,
          );
        }
      }
    }

    final id = sessionId ?? DeterministicUuid.v4();
    final now = UtcTime.now();
    final safeActual = actualDurationSec < 0 ? 0 : actualDurationSec;
    final safePlanned = plannedDurationSec < 0 ? 0 : plannedDurationSec;

    await _db.into(_db.pomodoroSessions).insertOnConflictUpdate(
          PomodoroSessionsCompanion.insert(
            id: id,
            userId: userId,
            date: logicalDate,
            startedAt: startedAtUtc.toUtc(),
            endedAt: Value(endedAtUtc.toUtc()),
            durationSec: Value(safeActual),
            kind: Value(kind),
            taskId: Value(taskId),
            completed: Value(completed && !wasInterrupted),
            projectId: Value(resolvedProjectId),
            mode: Value(mode),
            plannedDurationSec: Value(safePlanned),
            actualDurationSec: Value(safeActual),
            wasInterrupted: Value(wasInterrupted),
            isManual: Value(isManual),
            createdAt: now,
            updatedAt: now,
          ),
        );

    if (kind == 'focus') {
      await _todayRepository.recomputeDailyStat(logicalDate);
    }
    return id;
  }

  /// Adds a manual focus session (`is_manual = true`) for users who forgot to
  /// run the timer.
  Future<String> addManualSession({
    required int durationMinutes,
    required DateTime startedAtLocal,
    String? taskId,
    String? projectId,
    int? dayCutoffHour,
  }) async {
    if (durationMinutes <= 0) {
      throw ArgumentError('Duration must be greater than 0 minutes.');
    }
    final cutoff =
        dayCutoffHour ?? (await _todayRepository.ensureSettings()).dayCutoffHour;
    final logicalDate = LogicalDate.computeLogicalDate(startedAtLocal, cutoff);
    final startedUtc = startedAtLocal.toUtc();
    final durationSec = durationMinutes * 60;
    final endedUtc = startedUtc.add(Duration(seconds: durationSec));

    return saveFocusSession(
      logicalDate: logicalDate,
      startedAtUtc: startedUtc,
      endedAtUtc: endedUtc,
      mode: 'countdown',
      plannedDurationSec: durationSec,
      actualDurationSec: durationSec,
      completed: true,
      wasInterrupted: false,
      isManual: true,
      taskId: taskId,
      projectId: projectId,
    );
  }

  /// Soft-deletes a pomodoro session and updates `daily_stats`.
  Future<void> softDeleteSession(String sessionId) async {
    final existing = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.id.equals(sessionId)))
        .getSingleOrNull();
    if (existing == null) return;
    final now = UtcTime.now();
    await (_db.update(_db.pomodoroSessions)
          ..where((t) => t.id.equals(sessionId)))
        .write(
      PomodoroSessionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await _todayRepository.recomputeDailyStat(existing.date);
  }

  /// Computes focus summary for [date] using overlap-safe interval union.
  Future<({int focusMinutes, int completedPomodoros})> getDayFocusSummary(
    String date,
  ) async {
    final rows = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.kind.equals('focus') &
              t.deletedAt.isNull()))
        .get();

    final focusMinutes = PomodoroMath.mergedFocusSeconds(rows) ~/ 60;
    final completed = PomodoroMath.countCompletedPomodoros(rows);
    return (focusMinutes: focusMinutes, completedPomodoros: completed);
  }
}

final pomodoroRepositoryProvider = Provider<PomodoroRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  final todayRepo = ref.watch(todayRepositoryProvider);
  return PomodoroRepository(
    db,
    todayRepository: todayRepo,
    userId: userId,
  );
});

final dayFocusSessionsStreamProvider =
    StreamProvider.family<List<PomodoroSession>, String>((ref, date) {
  return ref.watch(pomodoroRepositoryProvider).watchDayFocusSessions(date);
});

`

---

## lib/data/repositories/projects_repository.dart
- **Path:** lib/data/repositories/projects_repository.dart

`dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';
import 'today_repository.dart';

class ProjectWithStats {
  const ProjectWithStats({
    required this.project,
    required this.incompleteTasks,
    required this.completedTasks,
    required this.totalEstimatedMinutes,
    required this.totalFocusedMinutes,
  });

  final Project project;
  final int incompleteTasks;
  final int completedTasks;
  final int totalEstimatedMinutes;
  final int totalFocusedMinutes;
}

class ProjectsRepository {
  ProjectsRepository(this._db, {this.userId = kDefaultLocalUserId});

  final AppDatabase _db;
  final String userId;

  Stream<List<Project>> watchProjects({bool includeArchived = false}) {
    return (_db.select(_db.projects)
          ..where((t) {
            final base = t.userId.equals(userId) & t.deletedAt.isNull();
            return includeArchived ? base : (base & t.isArchived.equals(false));
          })
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  Stream<List<ProjectWithStats>> watchProjectsWithStats({
    bool includeArchived = false,
  }) {
    final archivedFilter = includeArchived ? '' : 'AND p.is_archived = 0';
    final query = _db.customSelect(
      '''
      SELECT
        p.id,
        p.user_id,
        p.name,
        p.color_hex,
        p.icon,
        p.sort_order,
        p.is_archived,
        p.created_at,
        p.updated_at,
        p.server_updated_at,
        p.deleted_at,
        p.is_synced,
        COALESCE((
          SELECT COUNT(*)
          FROM tasks t
          WHERE t.user_id = p.user_id
            AND t.project_id = p.id
            AND t.deleted_at IS NULL
            AND t.is_completed = 0
            AND NOT EXISTS (
              SELECT 1 FROM tasks sub
              WHERE sub.parent_task_id = t.id AND sub.deleted_at IS NULL
            )
        ), 0) AS incomplete_tasks,
        COALESCE((
          SELECT COUNT(*)
          FROM tasks t
          WHERE t.user_id = p.user_id
            AND t.project_id = p.id
            AND t.deleted_at IS NULL
            AND t.is_completed = 1
            AND NOT EXISTS (
              SELECT 1 FROM tasks sub
              WHERE sub.parent_task_id = t.id AND sub.deleted_at IS NULL
            )
        ), 0) AS completed_tasks,
        COALESCE((
          SELECT SUM(
            CASE
              WHEN NOT EXISTS (
                SELECT 1 FROM tasks sub
                WHERE sub.parent_task_id = t.id AND sub.deleted_at IS NULL
              ) THEN t.estimated_minutes
              WHEN COALESCE((
                SELECT SUM(sub.estimated_minutes)
                FROM tasks sub
                WHERE sub.parent_task_id = t.id
                  AND sub.deleted_at IS NULL
                  AND sub.is_completed = 0
              ), 0) = 0 THEN t.estimated_minutes
              ELSE 0
            END
          )
          FROM tasks t
          WHERE t.user_id = p.user_id
            AND t.project_id = p.id
            AND t.deleted_at IS NULL
            AND t.is_completed = 0
        ), 0) AS total_estimated_minutes,
        COALESCE((
          SELECT SUM(
            CASE
              WHEN ps.actual_duration_sec > 0 THEN ps.actual_duration_sec
              ELSE ps.duration_sec
            END
          ) / 60
          FROM pomodoro_sessions ps
          WHERE ps.user_id = p.user_id
            AND ps.project_id = p.id
            AND ps.kind = 'focus'
            AND ps.deleted_at IS NULL
        ), 0) AS total_focused_minutes
      FROM projects p
      WHERE p.user_id = ?
        AND p.deleted_at IS NULL
        $archivedFilter
      ORDER BY p.sort_order ASC, p.created_at ASC
      ''',
      variables: [Variable.withString(userId)],
      readsFrom: {_db.projects, _db.tasks, _db.pomodoroSessions},
    );

    return query.watch().map((rows) {
      return [
        for (final r in rows)
          ProjectWithStats(
            project: Project(
              id: r.read<String>('id'),
              userId: r.read<String>('user_id'),
              name: r.read<String>('name'),
              colorHex: r.read<String>('color_hex'),
              icon: r.read<String>('icon'),
              sortOrder: r.read<int>('sort_order'),
              isArchived: r.read<int>('is_archived') != 0,
              createdAt: DateTime.parse(r.read<String>('created_at')).toUtc(),
              updatedAt: DateTime.parse(r.read<String>('updated_at')).toUtc(),
              serverUpdatedAt: r.readNullable<String>('server_updated_at') != null
                  ? DateTime.parse(r.read<String>('server_updated_at')).toUtc()
                  : null,
              deletedAt: r.readNullable<String>('deleted_at') != null
                  ? DateTime.parse(r.read<String>('deleted_at')).toUtc()
                  : null,
              isSynced: r.read<int>('is_synced') != 0,
            ),
            incompleteTasks: r.read<int>('incomplete_tasks'),
            completedTasks: r.read<int>('completed_tasks'),
            totalEstimatedMinutes: r.read<int>('total_estimated_minutes'),
            totalFocusedMinutes: r.read<int>('total_focused_minutes'),
          ),
      ];
    });
  }

  Future<String> createProject({
    required String name,
    String colorHex = '#1F4E43',
    String icon = 'menu_book',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Project name cannot be empty.');
    }
    final existing = await (_db.select(_db.projects)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();
    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.projects).insert(
          ProjectsCompanion.insert(
            id: id,
            userId: userId,
            name: trimmed,
            colorHex: Value(colorHex),
            icon: Value(icon),
            sortOrder: Value(existing.length),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> updateProject({
    required String id,
    String? name,
    String? colorHex,
    String? icon,
  }) async {
    final now = UtcTime.now();
    await (_db.update(_db.projects)..where((t) => t.id.equals(id))).write(
      ProjectsCompanion(
        name: name != null && name.trim().isNotEmpty
            ? Value(name.trim())
            : const Value.absent(),
        colorHex: colorHex != null ? Value(colorHex) : const Value.absent(),
        icon: icon != null ? Value(icon) : const Value.absent(),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> setProjectArchived(String id, bool archived) async {
    final now = UtcTime.now();
    await (_db.update(_db.projects)..where((t) => t.id.equals(id))).write(
      ProjectsCompanion(
        isArchived: Value(archived),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }
}

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return ProjectsRepository(db, userId: userId);
});

final projectsWithStatsStreamProvider =
    StreamProvider.family<List<ProjectWithStats>, bool>((ref, includeArchived) {
  return ref
      .watch(projectsRepositoryProvider)
      .watchProjectsWithStats(includeArchived: includeArchived);
});

`

---

## lib/data/repositories/today_repository.dart
- **Path:** lib/data/repositories/today_repository.dart

`dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/notes_helper.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import 'auth_repository.dart';

const String kDefaultLocalUserId = '00000000-0000-0000-0000-000000000001';

class FrozenDayException implements Exception {
  const FrozenDayException(this.date);

  final String date;

  @override
  String toString() =>
      'Day $date is frozen; reopen within 48h or use Carry Over.';
}

class TaskWithSubtasks {
  const TaskWithSubtasks({
    required this.task,
    required this.subtasks,
  });

  final TaskItem task;
  final List<TaskItem> subtasks;

  bool get hasSubtasks => subtasks.isNotEmpty;

  bool get effectiveCompleted =>
      hasSubtasks ? subtasks.every((s) => s.isCompleted) : task.isCompleted;

  int get completedLeafCount => hasSubtasks
      ? subtasks.where((s) => s.isCompleted).length
      : (task.isCompleted ? 1 : 0);

  int get totalLeafCount => hasSubtasks ? subtasks.length : 1;

  int get effectiveEstimatedMinutes {
    if (!hasSubtasks) {
      return task.isCompleted ? 0 : task.estimatedMinutes;
    }
    final subSum = subtasks
        .where((s) => !s.isCompleted)
        .fold<int>(0, (sum, s) => sum + s.estimatedMinutes);
    if (subSum > 0) return subSum;
    return effectiveCompleted ? 0 : task.estimatedMinutes;
  }
}

class RecurringTemplateWithSubtasks {
  const RecurringTemplateWithSubtasks({
    required this.template,
    required this.subtasks,
  });

  final RecurringTask template;
  final List<RecurringTask> subtasks;
}

class DayInitResult {
  const DayInitResult({
    required this.todayDate,
    required this.missedDatesNeedingChoice,
  });

  final String todayDate;
  final List<String> missedDatesNeedingChoice;

  bool get needsAbsencePrompt => missedDatesNeedingChoice.length > 3;
}

class CarryoverCandidateSummary {
  const CarryoverCandidateSummary({
    required this.sourceDate,
    required this.unfinishedLeafCount,
  });

  final String sourceDate;
  final int unfinishedLeafCount;
}

class TaskMoveUndoSnapshot {
  const TaskMoveUndoSnapshot({
    required this.originalRootId,
    required this.previousBucket,
    required this.previousDate,
    required this.previousPlannedWeekStart,
    required this.previousIsTopPriority,
    required this.previousDeferCount,
    required this.childSnapshots,
    this.createdCloneId,
  });

  final String originalRootId;
  final String previousBucket;
  final String? previousDate;
  final String? previousPlannedWeekStart;
  final bool previousIsTopPriority;
  final int previousDeferCount;
  final Map<String, ({bool isTopPriority, int deferCount})> childSnapshots;
  final String? createdCloneId;
}

class TodayRepository {
  TodayRepository(this._db, {this.userId = kDefaultLocalUserId});

  final AppDatabase _db;
  final String userId;

  Future<UserSetting> ensureSettings() async {
    final existing = await (_db.select(_db.settings)
          ..where((t) => t.id.equals(userId)))
        .getSingleOrNull();
    final now = UtcTime.now();
    if (existing != null) {
      if (existing.deletedAt == null) return existing;
      // Revive soft-deleted deterministic settings row rather than ignoring.
      await (_db.update(_db.settings)..where((t) => t.id.equals(existing.id)))
          .write(
        SettingsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return (_db.select(_db.settings)..where((t) => t.id.equals(existing.id)))
          .getSingle();
    }

    final companion = SettingsCompanion.insert(
      id: userId,
      userId: userId,
      createdAt: now,
      updatedAt: now,
    );
    await _db.into(_db.settings).insert(
          companion,
          mode: InsertMode.insertOrIgnore,
        );
    return (_db.select(_db.settings)..where((t) => t.id.equals(userId)))
        .getSingle();
  }

  Stream<UserSetting> watchSettings() {
    return (_db.select(_db.settings)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .watchSingleOrNull()
        .asyncMap((row) async => row ?? await ensureSettings());
  }

  Future<void> updateSettings({
    int? weekStartDay,
    int? dayCutoffHour,
    String? reminderTime,
    String? morningReminderTime,
    bool clearMorningReminder = false,
    int? streakThresholdDefault,
    int? pomodoroFocusMin,
    int? shortBreakMin,
    int? longBreakMin,
    int? longBreakInterval,
    bool? autoStartPomodoro,
    bool? autoStartBreak,
    bool? disableBreaks,
    int? endingSoonAlertMin,
    int? dailyFocusBudgetMin,
    int? effectiveDayHours,
    int? defaultTaskEstimateMin,
    int? weeklyReviewDay,
  }) async {
    await ensureSettings();
    final now = UtcTime.now();
    await (_db.update(_db.settings)..where((t) => t.id.equals(userId))).write(
      SettingsCompanion(
        weekStartDay:
            weekStartDay != null ? Value(weekStartDay) : const Value.absent(),
        dayCutoffHour:
            dayCutoffHour != null ? Value(dayCutoffHour) : const Value.absent(),
        reminderTime:
            reminderTime != null ? Value(reminderTime) : const Value.absent(),
        morningReminderTime: clearMorningReminder
            ? const Value(null)
            : (morningReminderTime != null
                ? Value(morningReminderTime)
                : const Value.absent()),
        streakThresholdDefault: streakThresholdDefault != null
            ? Value(streakThresholdDefault)
            : const Value.absent(),
        pomodoroFocusMin: pomodoroFocusMin != null
            ? Value(pomodoroFocusMin.clamp(1, 180))
            : const Value.absent(),
        shortBreakMin: shortBreakMin != null
            ? Value(shortBreakMin.clamp(1, 60))
            : const Value.absent(),
        longBreakMin: longBreakMin != null
            ? Value(longBreakMin.clamp(1, 120))
            : const Value.absent(),
        longBreakInterval: longBreakInterval != null
            ? Value(longBreakInterval.clamp(1, 12))
            : const Value.absent(),
        autoStartPomodoro: autoStartPomodoro != null
            ? Value(autoStartPomodoro)
            : const Value.absent(),
        autoStartBreak: autoStartBreak != null
            ? Value(autoStartBreak)
            : const Value.absent(),
        disableBreaks:
            disableBreaks != null ? Value(disableBreaks) : const Value.absent(),
        endingSoonAlertMin: endingSoonAlertMin != null
            ? Value(endingSoonAlertMin.clamp(0, 15))
            : const Value.absent(),
        dailyFocusBudgetMin: dailyFocusBudgetMin != null
            ? Value(dailyFocusBudgetMin.clamp(30, 960))
            : const Value.absent(),
        effectiveDayHours: effectiveDayHours != null
            ? Value(effectiveDayHours.clamp(1, 20))
            : const Value.absent(),
        defaultTaskEstimateMin: defaultTaskEstimateMin != null
            ? Value(defaultTaskEstimateMin.clamp(5, 240))
            : const Value.absent(),
        weeklyReviewDay: weeklyReviewDay != null
            ? Value(weeklyReviewDay.clamp(1, 7))
            : const Value.absent(),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<String> computeLogicalToday([DateTime? nowOverride]) async {
    final settings = await ensureSettings();
    return LogicalDate.computeLogicalDate(
      nowOverride ?? DateTime.now(),
      settings.dayCutoffHour,
    );
  }

  static const Duration reopenWindow = Duration(hours: 48);
  static const int maxTaskNoteLength = 2000;

  static bool isDayFrozen(DailyLog? log) => log?.closedAt != null;

  static bool canReopenFrozenDay(DailyLog? log, {DateTime? nowUtc}) {
    if (log == null || log.closedAt == null) return false;
    final now = (nowUtc ?? UtcTime.now()).toUtc();
    return now.difference(log.closedAt!.toUtc()) <= reopenWindow;
  }

  Future<void> assertDayNotFrozen(String date) async {
    final log = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    if (log != null && log.closedAt != null) {
      throw FrozenDayException(date);
    }
  }

  /// Automatically freezes any previous open days (`date < todayDate`) that
  /// have not yet been closed.
  Future<void> freezePastOpenDays(String todayDate) async {
    final openPastLogs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isSmallerThanValue(todayDate) &
              t.closedAt.isNull()))
        .get();
    if (openPastLogs.isEmpty) return;
    final now = UtcTime.now();
    await (_db.update(_db.dailyLogs)
          ..where((t) => t.id.isIn([for (final l in openPastLogs) l.id])))
        .write(
      DailyLogsCompanion(
        closedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  /// Reopens a frozen day within 48 hours of `closedAt` and immediately
  /// recomputes its `daily_stats` row.
  Future<void> reopenDay(String date, {DateTime? nowUtc}) async {
    final log = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    if (log == null || log.closedAt == null) return;
    if (!canReopenFrozenDay(log, nowUtc: nowUtc)) {
      throw StateError(
        'Cannot reopen a day more than 48 hours after it was closed.',
      );
    }
    final now = (nowUtc ?? UtcTime.now()).toUtc();
    await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(log.id))).write(
      DailyLogsCompanion(
        closedAt: const Value(null),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await recomputeDailyStat(date);
  }

  /// Initializes [todayDate] and applies bounded backfill (up to 3 missed
  /// days). When more than 3 days were missed, returns them in
  /// [DayInitResult.missedDatesNeedingChoice] without creating records yet.
  Future<DayInitResult> checkAndInitializeDay(String todayDate) async {
    final settings = await ensureSettings();
    await freezePastOpenDays(todayDate);
    final lastLog = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isSmallerThanValue(todayDate))
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();

    List<String> missedForPrompt = const [];

    if (lastLog != null) {
      final missedDates =
          LogicalDate.datesBetweenExclusive(lastLog.date, todayDate);
      if (missedDates.isNotEmpty && missedDates.length <= 3) {
        for (final date in missedDates) {
          await ensureDailyLog(date);
          await generateRecurringTasksForDate(
            date,
            dayCutoffHour: settings.dayCutoffHour,
          );
        }
        // Freeze auto-backfilled past days consistently.
        await freezePastOpenDays(todayDate);
      } else if (missedDates.length > 3) {
        missedForPrompt = missedDates;
      }
    }

    await ensureDailyLog(todayDate);
    await generateRecurringTasksForDate(
      todayDate,
      dayCutoffHour: settings.dayCutoffHour,
    );

    return DayInitResult(
      todayDate: todayDate,
      missedDatesNeedingChoice: missedForPrompt,
    );
  }

  /// Resolves an absence > 3 days according to user choice:
  /// - [markAsOffDays] == true: creates `off` daily logs (no tasks generated).
  /// - [markAsOffDays] == false: creates `normal` logs + recurring tasks.
  Future<void> resolveAbsence({
    required List<String> missedDates,
    required bool markAsOffDays,
  }) async {
    final settings = await ensureSettings();
    await _db.transaction(() async {
      for (final date in missedDates) {
        await ensureDailyLog(
          date,
          defaultDayType: markAsOffDays ? 'off' : 'normal',
        );
        if (!markAsOffDays) {
          await generateRecurringTasksForDate(
            date,
            dayCutoffHour: settings.dayCutoffHour,
          );
        }
      }
    });
  }

  Future<DailyLog> ensureDailyLog(
    String date, {
    String defaultDayType = 'normal',
  }) async {
    final existing = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    if (existing != null) return existing;

    final id = DeterministicUuid.forDailyLog(userId: userId, date: date);
    final now = UtcTime.now();
    final softDeleted = await (_db.select(_db.dailyLogs)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (softDeleted != null) {
      // Revive soft-deleted deterministic daily_log row cleanly.
      await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(id))).write(
        DailyLogsCompanion(
          dayType: Value(defaultDayType),
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return (_db.select(_db.dailyLogs)..where((t) => t.id.equals(id)))
          .getSingle();
    }

    await _db.into(_db.dailyLogs).insert(
          DailyLogsCompanion.insert(
            id: id,
            userId: userId,
            date: date,
            dayType: Value(defaultDayType),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return (_db.select(_db.dailyLogs)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  Stream<DailyLog?> watchDailyLog(String date) {
    return (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  Future<void> updateNotes({
    required String date,
    required String notesText,
  }) async {
    await ensureDailyLog(date);
    final clamped = notesText.length > NotesHelper.maxNotesLength
        ? notesText.substring(0, NotesHelper.maxNotesLength)
        : notesText;
    final tags = NotesHelper.extractAndNormalizeTags(clamped);
    final now = UtcTime.now();

    await (_db.update(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .write(
      DailyLogsCompanion(
        notesText: Value(clamped),
        extractedTags: Value(tags),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> appendQuickNote({
    required String date,
    required String lineContent,
  }) async {
    final log = await ensureDailyLog(date);
    final updated = NotesHelper.appendNumberedLine(log.notesText, lineContent);
    await updateNotes(date: date, notesText: updated);
  }

  Future<void> saveDailyCheckIn({
    required String date,
    int? productivityScore,
    int? antiWasteScore,
    String? highlight,
    String? dayType,
    bool freezeDay = true,
  }) async {
    await ensureDailyLog(date);
    final now = UtcTime.now();
    await (_db.update(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .write(
      DailyLogsCompanion(
        productivityScore: productivityScore != null
            ? Value(productivityScore.clamp(0, 10))
            : const Value.absent(),
        antiWasteScore: antiWasteScore != null
            ? Value(antiWasteScore.clamp(0, 10))
            : const Value.absent(),
        highlight: highlight != null
            ? Value(highlight.trim().isEmpty ? null : highlight.trim())
            : const Value.absent(),
        dayType: dayType != null ? Value(dayType) : const Value.absent(),
        closedAt: freezeDay ? Value(now) : const Value.absent(),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await recomputeDailyStat(date);
  }

  /// Atomically closes [todayDate] (freezing [daily_stats] FIRST so historical
  /// completion % stays locked) and optionally creates Carry-Over Copies for
  /// remaining incomplete tasks on [tomorrowDate].
  Future<void> closeDayWithCarryover({
    required String todayDate,
    required String tomorrowDate,
    int? productivityScore,
    int? antiWasteScore,
    String? highlight,
    String? dayType,
    bool carryOverToTomorrow = true,
  }) async {
    await saveDailyCheckIn(
      date: todayDate,
      productivityScore: productivityScore,
      antiWasteScore: antiWasteScore,
      highlight: highlight,
      dayType: dayType,
      freezeDay: true,
    );
    if (carryOverToTomorrow) {
      await carryOverUnfinishedTasks(
        fromDate: todayDate,
        toDate: tomorrowDate,
      );
    }
  }

  Future<void> setDayType({
    required String date,
    required String dayType,
  }) async {
    await ensureDailyLog(date);
    final now = UtcTime.now();
    await (_db.update(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .write(
      DailyLogsCompanion(
        dayType: Value(dayType),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await recomputeDailyStat(date);
  }

  Stream<List<TaskWithSubtasks>> watchDayTasks(String date) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.bucket.equals('scheduled') &
              t.date.equals(date) &
              t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.isTopPriority),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches top-level tasks & subtasks inside a non-date bucket (`this_week` or `someday`).
  Stream<List<TaskWithSubtasks>> watchBucketTasks(
    String bucket, {
    String? plannedWeekStart,
  }) {
    return (_db.select(_db.tasks)
          ..where((t) {
            var pred = t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.bucket.equals(bucket);
            if (plannedWeekStart != null) {
              pred = pred & t.plannedWeekStart.equals(plannedWeekStart);
            }
            return pred;
          })
          ..orderBy([
            (t) => OrderingTerm.asc(t.isCompleted),
            (t) => OrderingTerm.desc(t.isTopPriority),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches scheduled tasks across [startDate..endDate] grouped by `YYYY-MM-DD`.
  Stream<Map<String, List<TaskWithSubtasks>>> watchWeekScheduledTasks(
    String startDate,
    String endDate,
  ) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.bucket.equals('scheduled') &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate))
          ..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.asc(t.isCompleted),
            (t) => OrderingTerm.desc(t.isTopPriority),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
          ]))
        .watch()
        .map((rows) {
      final grouped = _groupTasksWithSubtasks(rows);
      final map = <String, List<TaskWithSubtasks>>{};
      for (final item in grouped) {
        final d = item.task.date;
        if (d != null) {
          map.putIfAbsent(d, () => []).add(item);
        }
      }
      return map;
    });
  }

  static const String _overdueParentsPredicateSql = '''
    user_id = ?
      AND deleted_at IS NULL
      AND parent_task_id IS NULL
      AND bucket = 'scheduled'
      AND date IS NOT NULL
      AND date < ?
      AND is_completed = 0
      AND id NOT IN (
        SELECT carried_from_task_id
        FROM tasks
        WHERE user_id = ?
          AND deleted_at IS NULL
          AND carried_from_task_id IS NOT NULL
      )
      AND (
        NOT EXISTS (
          SELECT 1 FROM tasks c
          WHERE c.parent_task_id = tasks.id
            AND c.deleted_at IS NULL
        )
        OR EXISTS (
          SELECT 1 FROM tasks c
          WHERE c.parent_task_id = tasks.id
            AND c.deleted_at IS NULL
            AND c.is_completed = 0
        )
      )
  ''';

  /// Watches incomplete parent tasks (or parents with incomplete subtasks)
  /// from scheduled dates strictly earlier than [todayDate] that haven't been
  /// carried over to any live bucket yet (bounded in SQL).
  Stream<List<TaskWithSubtasks>> watchOverdueTasks(
    String todayDate, {
    int limit = 200,
  }) {
    final query = _db.customSelect(
      '''
      WITH overdue_parents AS (
        SELECT id
        FROM tasks
        WHERE $_overdueParentsPredicateSql
        ORDER BY date DESC, priority DESC, sort_order ASC
        LIMIT ?
      )
      SELECT *
      FROM tasks
      WHERE id IN (SELECT id FROM overdue_parents)
         OR (parent_task_id IN (SELECT id FROM overdue_parents) AND deleted_at IS NULL)
      ORDER BY date DESC, priority DESC, sort_order ASC
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withInt(limit),
      ],
      readsFrom: {_db.tasks},
    );

    return query.watch().map((rows) {
      final mapped = [for (final r in rows) _db.tasks.map(r.data)];
      final grouped = _groupTasksWithSubtasks(mapped);
      return [for (final item in grouped) if (!item.effectiveCompleted) item];
    });
  }

  /// Watches `this_week` tasks left over from weeks strictly before
  /// [currentWeekStart].
  Stream<List<TaskWithSubtasks>> watchPreviousWeekLeftovers(
    String currentWeekStart,
  ) {
    final query = _db.customSelect(
      '''
      WITH leftover_parents AS (
        SELECT id
        FROM tasks
        WHERE user_id = ?
          AND deleted_at IS NULL
          AND parent_task_id IS NULL
          AND bucket = 'this_week'
          AND planned_week_start IS NOT NULL
          AND planned_week_start < ?
          AND is_completed = 0
        ORDER BY planned_week_start ASC, is_top_priority DESC, priority DESC, sort_order ASC
        LIMIT 200
      )
      SELECT *
      FROM tasks
      WHERE id IN (SELECT id FROM leftover_parents)
         OR (parent_task_id IN (SELECT id FROM leftover_parents) AND deleted_at IS NULL)
      ORDER BY planned_week_start ASC, is_top_priority DESC, priority DESC, sort_order ASC
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(currentWeekStart),
      ],
      readsFrom: {_db.tasks},
    );

    return query.watch().map((rows) {
      final mapped = [for (final r in rows) _db.tasks.map(r.data)];
      final grouped = _groupTasksWithSubtasks(mapped);
      return [for (final item in grouped) if (!item.effectiveCompleted) item];
    });
  }

  /// Watches upcoming tasks (`date > todayDate`).
  Stream<List<TaskWithSubtasks>> watchUpcomingTasks(String todayDate) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerThanValue(todayDate))
          ..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
          ])
          ..limit(200))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches completed tasks across dates (most recent first, bounded in SQL).
  Stream<List<TaskWithSubtasks>> watchCompletedTasks({int limit = 100}) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.isCompleted.equals(true))
          ..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.completedAt),
            (t) => OrderingTerm.asc(t.sortOrder),
          ])
          ..limit(limit))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches tasks belonging to a specific [projectId] with bounded parent
  /// pagination while keeping all subtasks of included parents intact.
  Stream<List<TaskWithSubtasks>> watchProjectTasks(
    String projectId, {
    int limit = 100,
  }) {
    final query = _db.customSelect(
      '''
      WITH paged_parents AS (
        SELECT id
        FROM tasks
        WHERE user_id = ?
          AND deleted_at IS NULL
          AND parent_task_id IS NULL
          AND project_id = ?
        ORDER BY is_completed ASC, COALESCE(date, planned_week_start, '') DESC, priority DESC, sort_order ASC
        LIMIT ?
      )
      SELECT *
      FROM tasks
      WHERE id IN (SELECT id FROM paged_parents)
         OR (parent_task_id IN (SELECT id FROM paged_parents) AND deleted_at IS NULL)
      ORDER BY is_completed ASC, COALESCE(date, planned_week_start, '') DESC, priority DESC, sort_order ASC
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(projectId),
        Variable.withInt(limit),
      ],
      readsFrom: {_db.tasks},
    );
    return query
        .watch()
        .map((rows) => _groupTasksWithSubtasks([for (final r in rows) _db.tasks.map(r.data)]));
  }

  Future<TaskItem?> getTaskById(String taskId) {
    return (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  /// Watches incomplete tasks for the Pomodoro timer task picker.
  Stream<List<TaskItem>> watchIncompleteTasksForPicker({
    String? todayDate,
    String? projectId,
  }) {
    return (_db.select(_db.tasks)
          ..where((t) {
            var pred = t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.isCompleted.equals(false);
            if (todayDate != null) {
              pred = pred & t.date.equals(todayDate);
            }
            if (projectId != null) {
              pred = pred & t.projectId.equals(projectId);
            }
            return pred;
          })
          ..orderBy([
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  static List<TaskWithSubtasks> _groupTasksWithSubtasks(List<TaskItem> rows) {
    final parents = <TaskItem>[];
    final byParent = <String, List<TaskItem>>{};

    for (final row in rows) {
      if (row.parentTaskId == null) {
        parents.add(row);
      } else {
        byParent.putIfAbsent(row.parentTaskId!, () => []).add(row);
      }
    }

    return [
      for (final parent in parents)
        TaskWithSubtasks(
          task: parent,
          subtasks: byParent[parent.id] ?? const [],
        ),
    ];
  }

  /// Watches lightweight SQL COUNT(*) totals for the 4 Tasks Hub smart lists.
  Stream<({int today, int upcoming, int inbox, int completed})> watchHubCounts(
    String todayDate,
  ) {
    return _db.customSelect(
      '''
      SELECT
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND date = ?) AS today_cnt,
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND date > ? AND is_completed = 0) AS upcoming_cnt,
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND bucket = 'inbox' AND is_completed = 0) AS inbox_cnt,
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND is_completed = 1) AS completed_cnt
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withString(userId),
      ],
      readsFrom: {_db.tasks},
    ).watchSingle().map((r) => (
          today: r.read<int>('today_cnt'),
          upcoming: r.read<int>('upcoming_cnt'),
          inbox: r.read<int>('inbox_cnt'),
          completed: r.read<int>('completed_cnt'),
        ));
  }

  /// Watches the overdue incomplete task count derived from the exact same
  /// exclusion rule as [watchOverdueTasks].
  Stream<int> watchOverdueCount(String todayDate) {
    return _db.customSelect(
      '''
      SELECT COUNT(*) AS cnt
      FROM tasks
      WHERE $_overdueParentsPredicateSql
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
      ],
      readsFrom: {_db.tasks},
    ).watchSingle().map((r) => r.read<int>('cnt'));
  }

  /// Moves incomplete top-level tasks older than [olderThanDays] into Inbox
  /// while respecting frozen days (Carry-Over Copy instead of mutating frozen
  /// history) and preserving subtasks inside one transaction.
  Future<int> moveOldOverdueToInbox(
    String todayDate, {
    int olderThanDays = 7,
  }) async {
    final cutoffDate = LogicalDate.addDays(todayDate, -olderThanDays);
    final oldTasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.parentTaskId.isNull() &
              t.bucket.equals('scheduled') &
              t.date.isNotNull() &
              t.isCompleted.equals(false) &
              t.date.isSmallerThanValue(cutoffDate)))
        .get();
    if (oldTasks.isEmpty) return 0;

    final now = UtcTime.now();
    final affectedDates = <String>{};
    var movedOrCopied = 0;

    final sourceDates = {
      for (final t in oldTasks)
        if (t.date != null) t.date!,
    };
    final logs = await (_db.select(_db.dailyLogs)
          ..where((l) =>
              l.userId.equals(userId) &
              l.date.isIn(sourceDates.toList()) &
              l.deletedAt.isNull()))
        .get();
    final frozenDates = {
      for (final l in logs)
        if (l.closedAt != null) l.date,
    };

    final existingCarried = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.carriedFromTaskId.isNotNull()))
        .get();
    final alreadyCarriedIds = {
      for (final t in existingCarried) t.carriedFromTaskId!,
    };

    await _db.transaction(() async {
      for (final task in oldTasks) {
        final subs = await (_db.select(_db.tasks)
              ..where((t) =>
                  t.parentTaskId.equals(task.id) & t.deletedAt.isNull()))
            .get();
        if (subs.isNotEmpty && subs.every((s) => s.isCompleted)) {
          continue;
        }

        final isFrozen = task.date != null && frozenDates.contains(task.date);
        if (isFrozen) {
          if (alreadyCarriedIds.contains(task.id)) continue;
          final copyParentId = DeterministicUuid.v4();
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: copyParentId,
                  userId: userId,
                  title: task.title,
                  date: const Value(null),
                  bucket: const Value('inbox'),
                  plannedWeekStart: const Value(null),
                  projectId: Value(task.projectId),
                  estimatedMinutes: Value(task.estimatedMinutes),
                  customPomodoroMin: Value(task.customPomodoroMin),
                  priority: Value(task.priority),
                  note: Value(task.note),
                  carriedFromTaskId: Value(task.id),
                  deferCount: Value(task.deferCount + 1),
                  sortOrder: Value(task.sortOrder),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
          for (final sub in subs.where((s) => !s.isCompleted)) {
            await _db.into(_db.tasks).insert(
                  TasksCompanion.insert(
                    id: DeterministicUuid.v4(),
                    userId: userId,
                    title: sub.title,
                    date: const Value(null),
                    bucket: const Value('inbox'),
                    plannedWeekStart: const Value(null),
                    parentTaskId: Value(copyParentId),
                    projectId: Value(sub.projectId),
                    estimatedMinutes: Value(sub.estimatedMinutes),
                    customPomodoroMin: Value(sub.customPomodoroMin),
                    priority: Value(sub.priority),
                    note: Value(sub.note),
                    carriedFromTaskId: Value(sub.id),
                    deferCount: Value(sub.deferCount + 1),
                    sortOrder: Value(sub.sortOrder),
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
          }
          alreadyCarriedIds.add(task.id);
          movedOrCopied++;
        } else {
          if (task.date != null) {
            affectedDates.add(task.date!);
          }
          await (_db.update(_db.tasks)
                ..where((t) =>
                    (t.id.equals(task.id) | t.parentTaskId.equals(task.id)) &
                    t.deletedAt.isNull()))
              .write(
            TasksCompanion(
              bucket: const Value('inbox'),
              date: const Value(null),
              plannedWeekStart: const Value(null),
              isTopPriority: const Value(false),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
          movedOrCopied++;
        }
      }
    });

    for (final d in affectedDates) {
      await recomputeDailyStat(d);
    }
    return movedOrCopied;
  }

  static String? _clampTaskNote(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length > maxTaskNoteLength
        ? trimmed.substring(0, maxTaskNoteLength)
        : trimmed;
  }

  Future<String> addTaskInBucket({
    required String title,
    required String bucket,
    String? date,
    String? plannedWeekStart,
    String? parentTaskId,
    String? projectId,
    int estimatedMinutes = 0,
    int? customPomodoroMin,
    int priority = 0,
    String? note,
    bool isTopPriority = false,
  }) async {
    final valid = switch (bucket) {
      'scheduled' => date != null && plannedWeekStart == null,
      'this_week' => date == null && plannedWeekStart != null,
      'inbox' || 'someday' => date == null && plannedWeekStart == null,
      _ => false,
    };
    if (!valid) {
      throw ArgumentError(
        'Invalid bucket destination matrix: bucket=$bucket, date=$date, week=$plannedWeekStart',
      );
    }
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Task title cannot be empty.');
    }

    if (bucket == 'scheduled' && date != null) {
      await ensureDailyLog(date);
      await assertDayNotFrozen(date);
    }

    var resolvedProjectId = projectId;
    if (parentTaskId != null) {
      final parent = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(parentTaskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (parent == null) {
        throw StateError('Parent task does not exist.');
      }
      if (parent.parentTaskId != null) {
        throw StateError('Subtasks are limited to 1 level only.');
      }
      resolvedProjectId ??= parent.projectId;
    }

    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            bucket: Value(bucket),
            date: Value(date),
            plannedWeekStart: Value(plannedWeekStart),
            parentTaskId: Value(parentTaskId),
            projectId: Value(resolvedProjectId),
            estimatedMinutes: Value(estimatedMinutes.clamp(0, 1440)),
            customPomodoroMin: Value(customPomodoroMin?.clamp(1, 180)),
            priority: Value(priority.clamp(0, 3)),
            note: Value(_clampTaskNote(note)),
            isTopPriority: Value(isTopPriority),
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (bucket == 'scheduled' && date != null) {
      await recomputeDailyStat(date);
    }
    return id;
  }

  /// Toggles `is_top_priority` for a top-level task, enforcing at most 3
  /// pinned top priorities per scheduled day.
  Future<bool> setTaskTopPriority({
    required String taskId,
    required bool isTopPriority,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return false;
    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }

    if (isTopPriority && !target.isTopPriority) {
      if (target.bucket == 'scheduled' && target.date != null) {
        final existingPinned = await (_db.select(_db.tasks)
              ..where((t) =>
                  t.userId.equals(userId) &
                  t.deletedAt.isNull() &
                  t.parentTaskId.isNull() &
                  t.bucket.equals('scheduled') &
                  t.date.equals(target.date!) &
                  t.isCompleted.equals(false) &
                  t.isTopPriority.equals(true)))
            .get();
        if (existingPinned.length >= 3) {
          return false;
        }
      }
    }

    await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
      TasksCompanion(
        isTopPriority: Value(isTopPriority),
        updatedAt: Value(UtcTime.now()),
        isSynced: const Value(false),
      ),
    );
    return true;
  }

  Future<String> addTask({
    required String date,
    required String title,
    String? parentTaskId,
    String? projectId,
    int estimatedMinutes = 0,
    int? customPomodoroMin,
    int priority = 0,
    String? note,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Task title cannot be empty.');
    }

    await ensureDailyLog(date);
    await assertDayNotFrozen(date);

    var resolvedProjectId = projectId;
    if (parentTaskId != null) {
      final parent = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(parentTaskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (parent == null) {
        throw StateError('Parent task does not exist.');
      }
      if (parent.parentTaskId != null) {
        throw StateError('Subtasks are limited to 1 level only.');
      }
      resolvedProjectId ??= parent.projectId;
    }

    final orderRow = await _db.customSelect(
      'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND date = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(userId),
        Variable.withString(date),
      ],
    ).getSingle();
    final nextOrder = orderRow.read<int>('next_order');

    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            date: Value(date),
            parentTaskId: Value(parentTaskId),
            projectId: Value(resolvedProjectId),
            estimatedMinutes: Value(estimatedMinutes.clamp(0, 1440)),
            customPomodoroMin: Value(customPomodoroMin?.clamp(1, 180)),
            priority: Value(priority.clamp(0, 3)),
            note: Value(_clampTaskNote(note)),
            sortOrder: Value(nextOrder),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await recomputeDailyStat(date);
    return id;
  }

  Future<void> updateTask({
    required String taskId,
    String? title,
    String? projectId,
    bool clearProjectId = false,
    int? estimatedMinutes,
    int? customPomodoroMin,
    bool clearCustomPomodoroMin = false,
    int? priority,
    String? note,
    bool clearNote = false,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return;
    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }

    final now = UtcTime.now();
    await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
      TasksCompanion(
        title: title != null && title.trim().isNotEmpty
            ? Value(title.trim())
            : const Value.absent(),
        projectId: clearProjectId
            ? const Value(null)
            : (projectId != null ? Value(projectId) : const Value.absent()),
        estimatedMinutes: estimatedMinutes != null
            ? Value(estimatedMinutes.clamp(0, 1440))
            : const Value.absent(),
        customPomodoroMin: clearCustomPomodoroMin
            ? const Value(null)
            : (customPomodoroMin != null
                ? Value(customPomodoroMin.clamp(1, 180))
                : const Value.absent()),
        priority: priority != null
            ? Value(priority.clamp(0, 3))
            : const Value.absent(),
        note: clearNote
            ? const Value(null)
            : (note != null ? Value(_clampTaskNote(note)) : const Value.absent()),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  /// Promotes a task (and its whole parent/subtask family) from an unscheduled
  /// bucket (`inbox` / `someday` / `this_week`) into `scheduled` on [todayDate].
  Future<String?> promoteUnscheduledTaskToToday({
    required String taskId,
    required String todayDate,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return null;

    final root = target.parentTaskId == null
        ? target
        : await (_db.select(_db.tasks)
              ..where(
                  (t) => t.id.equals(target.parentTaskId!) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (root == null) return null;

    if (root.bucket == 'scheduled' && root.date != null) {
      return root.date;
    }

    await ensureDailyLog(todayDate);
    await assertDayNotFrozen(todayDate);

    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.tasks)
            ..where((t) =>
                (t.id.equals(root.id) | t.parentTaskId.equals(root.id)) &
                t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          bucket: const Value('scheduled'),
          date: Value(todayDate),
          plannedWeekStart: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
    await recomputeDailyStat(todayDate);
    return todayDate;
  }

  /// Moves a task tree (parent + all subtasks) to [targetBucket].
  ///
  /// - Preserves frozen source days by creating a Carry-Over Copy (parent +
  ///   incomplete subtasks) with `deferCount + 1` instead of mutating history.
  /// - On open days or unscheduled buckets, updates parent + all children in one
  ///   transaction, resets `isTopPriority`, and increments `deferCount` only when
  ///   deferring from `scheduled` to a later date or to `this_week` (or from
  ///   `this_week` to a later week).
  Future<void> moveTaskBucket({
    required String taskId,
    required String targetBucket,
    String? targetDate,
    String? targetPlannedWeekStart,
  }) async {
    await moveTaskBucketWithUndo(
      taskId: taskId,
      targetBucket: targetBucket,
      targetDate: targetDate,
      targetPlannedWeekStart: targetPlannedWeekStart,
    );
  }

  /// Moves a task tree and returns a [TaskMoveUndoSnapshot] enabling lossless
  /// Undo (both for open-day direct moves and frozen-day Carry-Over Copies).
  Future<TaskMoveUndoSnapshot?> moveTaskBucketWithUndo({
    required String taskId,
    required String targetBucket,
    String? targetDate,
    String? targetPlannedWeekStart,
  }) async {
    final valid = switch (targetBucket) {
      'scheduled' => targetDate != null && targetPlannedWeekStart == null,
      'this_week' => targetDate == null && targetPlannedWeekStart != null,
      'inbox' || 'someday' => targetDate == null && targetPlannedWeekStart == null,
      _ => false,
    };
    if (!valid) {
      throw ArgumentError(
        'Invalid bucket destination matrix: bucket=$targetBucket, date=$targetDate, week=$targetPlannedWeekStart',
      );
    }

    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return null;

    final root = target.parentTaskId == null
        ? target
        : await (_db.select(_db.tasks)
              ..where(
                  (t) => t.id.equals(target.parentTaskId!) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (root == null) return null;

    if (root.bucket == targetBucket &&
        root.date == targetDate &&
        root.plannedWeekStart == targetPlannedWeekStart) {
      return null;
    }

    if (targetBucket == 'scheduled' && targetDate != null) {
      await ensureDailyLog(targetDate);
      await assertDayNotFrozen(targetDate);
    }

    var sourceFrozen = false;
    if (root.bucket == 'scheduled' && root.date != null) {
      final log = await (_db.select(_db.dailyLogs)
            ..where((l) =>
                l.userId.equals(userId) &
                l.date.equals(root.date!) &
                l.deletedAt.isNull()))
          .getSingleOrNull();
      sourceFrozen = isDayFrozen(log);
    }

    final now = UtcTime.now();

    if (sourceFrozen) {
      final subs = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(root.id) & t.deletedAt.isNull()))
          .get();
      if ((subs.isEmpty && root.isCompleted) ||
          (subs.isNotEmpty && subs.every((s) => s.isCompleted))) {
        return null;
      }

      // Avoid duplicating if already carried into the same target destination.
      final existingClones = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.carriedFromTaskId.equals(root.id) &
                t.bucket.equals(targetBucket)))
          .get();
      final alreadyAtTarget = existingClones.any(
        (c) =>
            c.date == targetDate &&
            c.plannedWeekStart == targetPlannedWeekStart,
      );
      if (alreadyAtTarget) return null;

      late final String createdCloneId;
      await _db.transaction(() async {
        createdCloneId = targetBucket == 'scheduled' && targetDate != null
            ? DeterministicUuid.forCarriedTask(
                carriedFromTaskId: root.id,
                targetDate: targetDate,
              )
            : DeterministicUuid.v4();

        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: createdCloneId,
                userId: userId,
                title: root.title,
                bucket: Value(targetBucket),
                date: Value(targetDate),
                plannedWeekStart: Value(targetPlannedWeekStart),
                projectId: Value(root.projectId),
                estimatedMinutes: Value(root.estimatedMinutes),
                customPomodoroMin: Value(root.customPomodoroMin),
                priority: Value(root.priority),
                note: Value(root.note),
                carriedFromTaskId: Value(root.id),
                isTopPriority: const Value(false),
                deferCount: Value(root.deferCount + 1),
                sortOrder: Value(root.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );

        for (final sub in subs.where((s) => !s.isCompleted)) {
          final copySubId = targetBucket == 'scheduled' && targetDate != null
              ? DeterministicUuid.forCarriedTask(
                  carriedFromTaskId: sub.id,
                  targetDate: targetDate,
                )
              : DeterministicUuid.v4();
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: copySubId,
                  userId: userId,
                  title: sub.title,
                  bucket: Value(targetBucket),
                  date: Value(targetDate),
                  plannedWeekStart: Value(targetPlannedWeekStart),
                  parentTaskId: Value(createdCloneId),
                  projectId: Value(sub.projectId),
                  estimatedMinutes: Value(sub.estimatedMinutes),
                  customPomodoroMin: Value(sub.customPomodoroMin),
                  priority: Value(sub.priority),
                  note: Value(sub.note),
                  carriedFromTaskId: Value(sub.id),
                  isTopPriority: const Value(false),
                  deferCount: Value(sub.deferCount + 1),
                  sortOrder: Value(sub.sortOrder),
                  createdAt: now,
                  updatedAt: now,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      });
      if (targetBucket == 'scheduled' && targetDate != null) {
        await recomputeDailyStat(targetDate);
      }
      return TaskMoveUndoSnapshot(
        originalRootId: root.id,
        previousBucket: root.bucket,
        previousDate: root.date,
        previousPlannedWeekStart: root.plannedWeekStart,
        previousIsTopPriority: root.isTopPriority,
        previousDeferCount: root.deferCount,
        childSnapshots: const {},
        createdCloneId: createdCloneId,
      );
    }

    final shouldIncrementDefer = (root.bucket == 'scheduled' &&
            targetBucket == 'scheduled' &&
            root.date != null &&
            targetDate != null &&
            targetDate.compareTo(root.date!) > 0) ||
        (root.bucket == 'scheduled' && targetBucket == 'this_week') ||
        (root.bucket == 'this_week' &&
            targetBucket == 'this_week' &&
            root.plannedWeekStart != null &&
            targetPlannedWeekStart != null &&
            targetPlannedWeekStart.compareTo(root.plannedWeekStart!) > 0);

    final children = await (_db.select(_db.tasks)
          ..where((t) =>
              t.parentTaskId.equals(root.id) & t.deletedAt.isNull()))
        .get();
    final childSnapshots = {
      for (final c in children)
        c.id: (isTopPriority: c.isTopPriority, deferCount: c.deferCount),
    };

    final sourceDate = root.bucket == 'scheduled' ? root.date : null;
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(root.id))).write(
        TasksCompanion(
          bucket: Value(targetBucket),
          date: Value(targetDate),
          plannedWeekStart: Value(targetPlannedWeekStart),
          isTopPriority: const Value(false),
          deferCount: shouldIncrementDefer
              ? Value(root.deferCount + 1)
              : const Value.absent(),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      for (final child in children) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(child.id)))
            .write(
          TasksCompanion(
            bucket: Value(targetBucket),
            date: Value(targetDate),
            plannedWeekStart: Value(targetPlannedWeekStart),
            isTopPriority: const Value(false),
            deferCount: shouldIncrementDefer
                ? Value(child.deferCount + 1)
                : const Value.absent(),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
    if (sourceDate != null) {
      await recomputeDailyStat(sourceDate);
    }
    if (targetBucket == 'scheduled' && targetDate != null) {
      await recomputeDailyStat(targetDate);
    }
    return TaskMoveUndoSnapshot(
      originalRootId: root.id,
      previousBucket: root.bucket,
      previousDate: root.date,
      previousPlannedWeekStart: root.plannedWeekStart,
      previousIsTopPriority: root.isTopPriority,
      previousDeferCount: root.deferCount,
      childSnapshots: childSnapshots,
    );
  }

  /// Undoes a previous [moveTaskBucketWithUndo] using [snapshot], blocking
  /// restoration onto or deletion from a frozen day via [FrozenDayException].
  Future<void> undoTaskMove(TaskMoveUndoSnapshot snapshot) async {
    final now = UtcTime.now();

    if (snapshot.createdCloneId != null) {
      final clone = await getTaskById(snapshot.createdCloneId!);
      if (clone == null) return;
      if (clone.bucket == 'scheduled' && clone.date != null) {
        await assertDayNotFrozen(clone.date!);
      }
      await _db.transaction(() async {
        await (_db.update(_db.tasks)
              ..where((t) =>
                  (t.id.equals(clone.id) | t.parentTaskId.equals(clone.id)) &
                  t.deletedAt.isNull()))
            .write(
          TasksCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      });
      if (clone.bucket == 'scheduled' && clone.date != null) {
        await recomputeDailyStat(clone.date!);
      }
      return;
    }

    final current = await getTaskById(snapshot.originalRootId);
    if (current == null) return;
    if (current.bucket == 'scheduled' && current.date != null) {
      await assertDayNotFrozen(current.date!);
    }
    if (snapshot.previousBucket == 'scheduled' &&
        snapshot.previousDate != null) {
      await ensureDailyLog(snapshot.previousDate!);
      await assertDayNotFrozen(snapshot.previousDate!);
    }

    final currentDate = current.bucket == 'scheduled' ? current.date : null;
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(current.id)))
          .write(
        TasksCompanion(
          bucket: Value(snapshot.previousBucket),
          date: Value(snapshot.previousDate),
          plannedWeekStart: Value(snapshot.previousPlannedWeekStart),
          isTopPriority: Value(snapshot.previousIsTopPriority),
          deferCount: Value(snapshot.previousDeferCount),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      final children = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(current.id) & t.deletedAt.isNull()))
          .get();
      for (final child in children) {
        final childSnap = snapshot.childSnapshots[child.id];
        await (_db.update(_db.tasks)..where((t) => t.id.equals(child.id)))
            .write(
          TasksCompanion(
            bucket: Value(snapshot.previousBucket),
            date: Value(snapshot.previousDate),
            plannedWeekStart: Value(snapshot.previousPlannedWeekStart),
            isTopPriority: Value(childSnap?.isTopPriority ?? false),
            deferCount: Value(childSnap?.deferCount ?? child.deferCount),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
    if (currentDate != null) {
      await recomputeDailyStat(currentDate);
    }
    if (snapshot.previousBucket == 'scheduled' &&
        snapshot.previousDate != null) {
      await recomputeDailyStat(snapshot.previousDate!);
    }
  }

  /// Reschedules a task (and its subtasks if parent) to [targetDate].
  /// Rejected if either the source date or target date is frozen.
  Future<void> rescheduleTaskDate({
    required String taskId,
    required String targetDate,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null || target.date == targetDate) return;

    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }
    await moveTaskBucket(
      taskId: taskId,
      targetBucket: 'scheduled',
      targetDate: targetDate,
    );
  }

  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
    String? logicalTodayDate,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return;

    final root = target.parentTaskId == null
        ? target
        : await (_db.select(_db.tasks)
              ..where((t) =>
                  t.id.equals(target.parentTaskId!) & t.deletedAt.isNull()))
            .getSingleOrNull();

    final needsPromote = isCompleted &&
        root != null &&
        (root.bucket != 'scheduled' || root.date == null);
    final promotedDate =
        needsPromote ? (logicalTodayDate ?? await computeLogicalToday()) : null;

    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }
    if (promotedDate != null) {
      await ensureDailyLog(promotedDate);
      await assertDayNotFrozen(promotedDate);
    }

    final affectedDate = promotedDate ?? target.date;
    await _db.transaction(() async {
      final now = UtcTime.now();
      final completedAt = isCompleted ? now : null;

      if (needsPromote && promotedDate != null) {
        await (_db.update(_db.tasks)
              ..where((t) =>
                  (t.id.equals(root.id) | t.parentTaskId.equals(root.id)) &
                  t.deletedAt.isNull()))
            .write(
          TasksCompanion(
            bucket: const Value('scheduled'),
            date: Value(promotedDate),
            plannedWeekStart: const Value(null),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }

      final children = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(taskId) & t.deletedAt.isNull()))
          .get();

      if (children.isNotEmpty) {
        for (final child in children) {
          await (_db.update(_db.tasks)..where((t) => t.id.equals(child.id)))
              .write(
            TasksCompanion(
              isCompleted: Value(isCompleted),
              completedAt: Value(completedAt),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
        }
      }

      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          isCompleted: Value(isCompleted),
          completedAt: Value(completedAt),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      // If this was a subtask, automatically sync parent completion state.
      if (target.parentTaskId != null) {
        final siblings = await (_db.select(_db.tasks)
              ..where((t) =>
                  t.parentTaskId.equals(target.parentTaskId!) &
                  t.deletedAt.isNull()))
            .get();
        final allDone = siblings.isNotEmpty && siblings.every((s) => s.isCompleted);
        await (_db.update(_db.tasks)
              ..where((t) => t.id.equals(target.parentTaskId!)))
            .write(
          TasksCompanion(
            isCompleted: Value(allDone),
            completedAt: Value(allDone ? now : null),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
    if (affectedDate != null) {
      await recomputeDailyStat(affectedDate);
    }
  }

  Future<void> softDeleteTask(String taskId) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (existing != null && existing.date != null) {
      await assertDayNotFrozen(existing.date!);
    }
    await _db.transaction(() async {
      await (_db.update(_db.tasks)
            ..where((t) => t.parentTaskId.equals(taskId) & t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
    if (existing != null && existing.date != null) {
      await recomputeDailyStat(existing.date!);
    }
  }

  Future<void> restoreTask(String taskId) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (existing == null) return;
    if (existing.date != null) {
      await assertDayNotFrozen(existing.date!);
    }
    final parentDeletedAt = existing.deletedAt;

    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      if (parentDeletedAt != null) {
        await (_db.update(_db.tasks)
              ..where((t) =>
                  t.parentTaskId.equals(taskId) &
                  t.deletedAt.equalsValue(parentDeletedAt)))
            .write(
          TasksCompanion(
            deletedAt: const Value(null),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
    if (existing.date != null) {
      await recomputeDailyStat(existing.date!);
    }
  }

  /// Generates idempotent task instances for [targetDate] from active recurring
  /// templates whose `days_of_week` include [targetDate]'s ISO weekday and
  /// whose `created_at` logical date is `<= targetDate`.
  Future<void> generateRecurringTasksForDate(
    String targetDate, {
    int? dayCutoffHour,
  }) async {
    final cutoff = dayCutoffHour ?? (await ensureSettings()).dayCutoffHour;
    final weekday = LogicalDate.isoWeekday(targetDate);

    final templates = await (_db.select(_db.recurringTasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.isActive.equals(true) &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();

    final parents =
        templates.where((t) => t.parentRecurringId == null).toList();
    final childrenByParent = <String, List<RecurringTask>>{};
    for (final t in templates) {
      if (t.parentRecurringId != null) {
        childrenByParent.putIfAbsent(t.parentRecurringId!, () => []).add(t);
      }
    }

    await _db.transaction(() async {
      final now = UtcTime.now();
      for (final parent in parents) {
        final templateCreatedDate = LogicalDate.computeLogicalDate(
          parent.createdAt.toLocal(),
          cutoff,
        );
        if (targetDate.compareTo(templateCreatedDate) < 0) continue;
        if (!parent.daysOfWeek.contains(weekday)) continue;

        final parentInstanceId = DeterministicUuid.forRecurringTaskInstance(
          recurringTaskId: parent.id,
          date: targetDate,
        );

        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: parentInstanceId,
                userId: userId,
                title: parent.title,
                date: Value(targetDate),
                recurringTaskId: Value(parent.id),
                sortOrder: Value(parent.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );

        final subs = childrenByParent[parent.id] ?? const [];
        for (final sub in subs) {
          final subCreatedDate = LogicalDate.computeLogicalDate(
            sub.createdAt.toLocal(),
            cutoff,
          );
          if (targetDate.compareTo(subCreatedDate) < 0) continue;

          final subInstanceId = DeterministicUuid.forRecurringTaskInstance(
            recurringTaskId: sub.id,
            date: targetDate,
          );
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: subInstanceId,
                  userId: userId,
                  title: sub.title,
                  date: Value(targetDate),
                  parentTaskId: Value(parentInstanceId),
                  recurringTaskId: Value(sub.id),
                  sortOrder: Value(sub.sortOrder),
                  createdAt: now,
                  updatedAt: now,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
    });
    await recomputeDailyStat(targetDate);
  }

  Stream<List<RecurringTemplateWithSubtasks>> watchRecurringTemplates() {
    return (_db.select(_db.recurringTasks)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch()
        .map((rows) {
      final parents = <RecurringTask>[];
      final byParent = <String, List<RecurringTask>>{};
      for (final row in rows) {
        if (row.parentRecurringId == null) {
          parents.add(row);
        } else {
          byParent.putIfAbsent(row.parentRecurringId!, () => []).add(row);
        }
      }
      return [
        for (final p in parents)
          RecurringTemplateWithSubtasks(
            template: p,
            subtasks: byParent[p.id] ?? const [],
          ),
      ];
    });
  }

  Future<void> createRecurringTemplate({
    required String title,
    required List<int> daysOfWeek,
    List<String> subtaskTitles = const [],
    String? currentTodayDate,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Recurring task title cannot be empty.');
    }
    final validDays = daysOfWeek.where((d) => d >= 1 && d <= 7).toSet().toList()
      ..sort();
    if (validDays.isEmpty) {
      throw ArgumentError('At least one weekday must be selected.');
    }

    final parentId = DeterministicUuid.v4();
    final now = UtcTime.now();

    await _db.transaction(() async {
      await _db.into(_db.recurringTasks).insert(
            RecurringTasksCompanion.insert(
              id: parentId,
              userId: userId,
              title: trimmed,
              daysOfWeek: Value(validDays),
              createdAt: now,
              updatedAt: now,
            ),
          );

      for (var i = 0; i < subtaskTitles.length; i++) {
        final subTitle = subtaskTitles[i].trim();
        if (subTitle.isEmpty) continue;
        await _db.into(_db.recurringTasks).insert(
              RecurringTasksCompanion.insert(
                id: DeterministicUuid.v4(),
                userId: userId,
                title: subTitle,
                daysOfWeek: Value(validDays),
                parentRecurringId: Value(parentId),
                sortOrder: Value(i),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
    });

    if (currentTodayDate != null) {
      await generateRecurringTasksForDate(currentTodayDate);
    }
  }

  Future<void> toggleRecurringTemplateActive(String id, bool isActive) async {
    final now = UtcTime.now();
    await (_db.update(_db.recurringTasks)..where((t) => t.id.equals(id))).write(
      RecurringTasksCompanion(
        isActive: Value(isActive),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> softDeleteRecurringTemplate(String id) async {
    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.recurringTasks)
            ..where(
                (t) => t.parentRecurringId.equals(id) & t.deletedAt.isNull()))
          .write(
        RecurringTasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      await (_db.update(_db.recurringTasks)..where((t) => t.id.equals(id)))
          .write(
        RecurringTasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
  }

  /// Finds the most recent day before [todayDate] that still has unfinished
  /// leaf tasks not yet carried over to [todayDate].
  Future<CarryoverCandidateSummary?> findCarryoverCandidates(
    String todayDate,
  ) async {
    final previousDay = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.bucket.equals('scheduled') &
              t.date.isNotNull() &
              t.date.isSmallerThanValue(todayDate) &
              t.isCompleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();

    final prevDate = previousDay?.date;
    if (prevDate == null) return null;

    final count = await _countUnfinishedNotCarried(
      fromDate: prevDate,
      toDate: todayDate,
    );
    if (count == 0) return null;
    return CarryoverCandidateSummary(
      sourceDate: prevDate,
      unfinishedLeafCount: count,
    );
  }

  Future<int> _countUnfinishedNotCarried({
    required String fromDate,
    required String toDate,
  }) async {
    final sourceTasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(fromDate) &
              t.deletedAt.isNull()))
        .get();
    final targetCarried = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(toDate) &
              t.deletedAt.isNull() &
              t.carriedFromTaskId.isNotNull()))
        .get();
    final alreadyCarriedIds =
        targetCarried.map((t) => t.carriedFromTaskId!).toSet();

    final childrenByParent = <String, List<TaskItem>>{};
    for (final t in sourceTasks) {
      if (t.parentTaskId != null) {
        childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
      }
    }

    var count = 0;
    for (final t in sourceTasks.where((t) => t.parentTaskId == null)) {
      final subs = childrenByParent[t.id] ?? const [];
      if (subs.isEmpty) {
        if (!t.isCompleted && !alreadyCarriedIds.contains(t.id)) {
          count++;
        }
      } else {
        for (final sub in subs) {
          if (!sub.isCompleted && !alreadyCarriedIds.contains(sub.id)) {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// Carries over unfinished leaf tasks from [fromDate] to [toDate].
  ///
  /// - Standalone incomplete tasks are copied with `carried_from_task_id`.
  /// - Parent tasks with subtasks copy the parent + ONLY incomplete subtasks.
  /// - Never modifies [fromDate] tasks or completion percentage.
  /// - Prevents duplicate carryover of the same task to [toDate].
  Future<int> carryOverUnfinishedTasks({
    required String fromDate,
    required String toDate,
  }) async {
    if (fromDate == toDate) return 0;
    await ensureDailyLog(toDate);
    await assertDayNotFrozen(toDate);

    final carried = await _db.transaction(() async {
      final sourceTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.date.equals(fromDate) &
                t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();

      final targetCarried = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.date.equals(toDate) &
                t.deletedAt.isNull() &
                t.carriedFromTaskId.isNotNull()))
          .get();

      final existingByCarriedId = <String, TaskItem>{
        for (final t in targetCarried) t.carriedFromTaskId!: t,
      };

      final childrenByParent = <String, List<TaskItem>>{};
      for (final t in sourceTasks) {
        if (t.parentTaskId != null) {
          childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
        }
      }

      var carriedLeaves = 0;
      final now = UtcTime.now();

      for (final parent in sourceTasks.where((t) => t.parentTaskId == null)) {
        final subs = childrenByParent[parent.id] ?? const [];
        if (subs.isEmpty) {
          if (parent.isCompleted ||
              existingByCarriedId.containsKey(parent.id)) {
            continue;
          }
          final newId = DeterministicUuid.forCarriedTask(
            carriedFromTaskId: parent.id,
            targetDate: toDate,
          );
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: newId,
                  userId: userId,
                  title: parent.title,
                  date: Value(toDate),
                  projectId: Value(parent.projectId),
                  estimatedMinutes: Value(parent.estimatedMinutes),
                  customPomodoroMin: Value(parent.customPomodoroMin),
                  priority: Value(parent.priority),
                  note: Value(parent.note),
                  carriedFromTaskId: Value(parent.id),
                  deferCount: Value(parent.deferCount + 1),
                  sortOrder: Value(parent.sortOrder),
                  createdAt: now,
                  updatedAt: now,
                ),
                mode: InsertMode.insertOrIgnore,
              );
          carriedLeaves++;
        } else {
          final incompleteSubs = subs
              .where(
                (s) => !s.isCompleted && !existingByCarriedId.containsKey(s.id),
              )
              .toList();
          if (incompleteSubs.isEmpty) continue;

          final carriedParentId = existingByCarriedId[parent.id]?.id ??
              DeterministicUuid.forCarriedTask(
                carriedFromTaskId: parent.id,
                targetDate: toDate,
              );

          if (!existingByCarriedId.containsKey(parent.id)) {
            await _db.into(_db.tasks).insert(
                  TasksCompanion.insert(
                    id: carriedParentId,
                    userId: userId,
                    title: parent.title,
                    date: Value(toDate),
                    projectId: Value(parent.projectId),
                    estimatedMinutes: Value(parent.estimatedMinutes),
                    customPomodoroMin: Value(parent.customPomodoroMin),
                    priority: Value(parent.priority),
                    note: Value(parent.note),
                    carriedFromTaskId: Value(parent.id),
                    deferCount: Value(parent.deferCount + 1),
                    sortOrder: Value(parent.sortOrder),
                    createdAt: now,
                    updatedAt: now,
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }

          for (final sub in incompleteSubs) {
            final carriedSubId = DeterministicUuid.forCarriedTask(
              carriedFromTaskId: sub.id,
              targetDate: toDate,
            );
            await _db.into(_db.tasks).insert(
                  TasksCompanion.insert(
                    id: carriedSubId,
                    userId: userId,
                    title: sub.title,
                    date: Value(toDate),
                    parentTaskId: Value(carriedParentId),
                    projectId: Value(sub.projectId),
                    estimatedMinutes: Value(sub.estimatedMinutes),
                    customPomodoroMin: Value(sub.customPomodoroMin),
                    priority: Value(sub.priority),
                    note: Value(sub.note),
                    carriedFromTaskId: Value(sub.id),
                    deferCount: Value(sub.deferCount + 1),
                    sortOrder: Value(sub.sortOrder),
                    createdAt: now,
                    updatedAt: now,
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
            carriedLeaves++;
          }
        }
      }

      return carriedLeaves;
    });
    if (carried > 0) {
      await recomputeDailyStat(toDate);
    }
    return carried;
  }

  /// Carries over a single top-level task (and only its incomplete subtasks if
  /// any) to [toDate], preventing duplicates via `carried_from_task_id`.
  Future<bool> carryOverSingleTask({
    required String taskId,
    required String toDate,
  }) async {
    await ensureDailyLog(toDate);
    await assertDayNotFrozen(toDate);

    final carried = await _db.transaction(() async {
      final task = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (task == null || task.date == toDate) return false;

      final rootTask = task.parentTaskId == null
          ? task
          : await (_db.select(_db.tasks)
                ..where((t) =>
                    t.id.equals(task.parentTaskId!) & t.deletedAt.isNull()))
              .getSingle();

      final targetCarried = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.date.equals(toDate) &
                t.deletedAt.isNull() &
                t.carriedFromTaskId.isNotNull()))
          .get();
      final existingByCarriedId = <String, TaskItem>{
        for (final t in targetCarried) t.carriedFromTaskId!: t,
      };

      final now = UtcTime.now();
      final subs = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(rootTask.id) & t.deletedAt.isNull()))
          .get();

      if (subs.isEmpty) {
        if (rootTask.isCompleted ||
            existingByCarriedId.containsKey(rootTask.id)) {
          return false;
        }
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: DeterministicUuid.forCarriedTask(
                  carriedFromTaskId: rootTask.id,
                  targetDate: toDate,
                ),
                userId: userId,
                title: rootTask.title,
                date: Value(toDate),
                projectId: Value(rootTask.projectId),
                estimatedMinutes: Value(rootTask.estimatedMinutes),
                customPomodoroMin: Value(rootTask.customPomodoroMin),
                priority: Value(rootTask.priority),
                note: Value(rootTask.note),
                carriedFromTaskId: Value(rootTask.id),
                deferCount: Value(rootTask.deferCount + 1),
                sortOrder: Value(rootTask.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        return true;
      }

      final incompleteSubs = subs
          .where((s) =>
              !s.isCompleted &&
              !existingByCarriedId.containsKey(s.id) &&
              (task.parentTaskId == null || s.id == task.id))
          .toList();
      if (incompleteSubs.isEmpty) return false;

      final carriedParentId = existingByCarriedId[rootTask.id]?.id ??
          DeterministicUuid.forCarriedTask(
            carriedFromTaskId: rootTask.id,
            targetDate: toDate,
          );
      if (!existingByCarriedId.containsKey(rootTask.id)) {
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: carriedParentId,
                userId: userId,
                title: rootTask.title,
                date: Value(toDate),
                projectId: Value(rootTask.projectId),
                estimatedMinutes: Value(rootTask.estimatedMinutes),
                customPomodoroMin: Value(rootTask.customPomodoroMin),
                priority: Value(rootTask.priority),
                note: Value(rootTask.note),
                carriedFromTaskId: Value(rootTask.id),
                deferCount: Value(rootTask.deferCount + 1),
                sortOrder: Value(rootTask.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      for (final sub in incompleteSubs) {
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: DeterministicUuid.forCarriedTask(
                  carriedFromTaskId: sub.id,
                  targetDate: toDate,
                ),
                userId: userId,
                title: sub.title,
                date: Value(toDate),
                parentTaskId: Value(carriedParentId),
                projectId: Value(sub.projectId),
                estimatedMinutes: Value(sub.estimatedMinutes),
                customPomodoroMin: Value(sub.customPomodoroMin),
                priority: Value(sub.priority),
                note: Value(sub.note),
                carriedFromTaskId: Value(sub.id),
                deferCount: Value(sub.deferCount + 1),
                sortOrder: Value(sub.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      return true;
    });
    if (carried) {
      await recomputeDailyStat(toDate);
    }
    return carried;
  }

  Stream<List<TimeWasteEntry>> watchDayTimeWaste(String date) {
    return (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
        .watch();
  }

  Future<String> addTimeWaste({
    required String date,
    required String reason,
    required int minutes,
    String? note,
  }) async {
    await ensureDailyLog(date);
    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.timeWasteEntries).insert(
          TimeWasteEntriesCompanion.insert(
            id: id,
            userId: userId,
            date: date,
            reason: reason.trim(),
            minutes: minutes,
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await recomputeDailyStat(date);
    return id;
  }

  Future<void> softDeleteTimeWaste(String id) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (_db.update(_db.timeWasteEntries)..where((t) => t.id.equals(id)))
        .write(
      TimeWasteEntriesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    if (existing != null) {
      await recomputeDailyStat(existing.date);
    }
  }

  Future<void> restoreTimeWaste(String id) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (_db.update(_db.timeWasteEntries)..where((t) => t.id.equals(id)))
        .write(
      TimeWasteEntriesCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    if (existing != null) {
      await recomputeDailyStat(existing.date);
    }
  }

  /// Recomputes and caches leaf task counts, wasted minutes, and focus minutes
  /// for [date] in the local-only `daily_stats` table (Section 11.12).
  Future<void> recomputeDailyStat(String date) async {
    final tasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.bucket.equals('scheduled') &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .get();

    final childrenByParent = <String, List<TaskItem>>{};
    for (final t in tasks) {
      if (t.parentTaskId != null) {
        childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
      }
    }

    var completedLeaves = 0;
    var totalLeaves = 0;
    for (final parent in tasks.where((t) => t.parentTaskId == null)) {
      final subs = childrenByParent[parent.id] ?? const [];
      if (subs.isEmpty) {
        totalLeaves++;
        if (parent.isCompleted) completedLeaves++;
      } else {
        totalLeaves += subs.length;
        completedLeaves += subs.where((s) => s.isCompleted).length;
      }
    }

    final wasteRows = await (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .get();
    final wastedMin = wasteRows.fold<int>(0, (sum, e) => sum + e.minutes);

    final pomodoroRows = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.kind.equals('focus') &
              t.deletedAt.isNull()))
        .get();
    final focusMin = PomodoroMath.mergedFocusSeconds(pomodoroRows) ~/ 60;

    await _db.into(_db.dailyStats).insertOnConflictUpdate(
          DailyStatsCompanion.insert(
            userId: userId,
            date: date,
            completedTasks: Value(completedLeaves),
            totalTasks: Value(totalLeaves),
            wastedMinutes: Value(wastedMin),
            focusMinutes: Value(focusMin),
            updatedAt: UtcTime.now(),
          ),
        );
  }

  /// Computes the active accountability streak ending at or before [todayDate].
  /// Off days (`day_type = 'off'`) never break the streak.
  /// Narrowly reactive to score/day_type/completed-task changes (ignores
  /// `notes_text`-only edits via `.distinct()`).
  Stream<int> watchCurrentStreak(String todayDate) {
    final lowerBoundDate = LogicalDate.addDays(todayDate, -90);
    final trigger = _db.customSelect(
      '''
      SELECT
        COALESCE((
          SELECT COUNT(*) || ':' ||
                 COALESCE(SUM(CASE WHEN day_type = 'off' THEN 1 ELSE 0 END), 0) || ':' ||
                 COALESCE(SUM(CASE WHEN productivity_score IS NOT NULL OR anti_waste_score IS NOT NULL THEN 1 ELSE 0 END), 0) || ':' ||
                 COALESCE(SUM(CASE WHEN deleted_at IS NULL THEN 1 ELSE 0 END), 0) || ':' ||
                 COALESCE(MAX(server_updated_at), '')
          FROM daily_logs
          WHERE user_id = ? AND date >= ? AND date <= ?
        ), '') || '|' ||
        COALESCE((
          SELECT COUNT(*) || ':' || COUNT(DISTINCT date)
          FROM tasks
          WHERE user_id = ? AND deleted_at IS NULL AND is_completed = 1 AND date >= ? AND date <= ?
        ), '') AS sig
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(lowerBoundDate),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withString(lowerBoundDate),
        Variable.withString(todayDate),
      ],
      readsFrom: {_db.dailyLogs, _db.tasks},
    );

    return trigger
        .watchSingle()
        .map((r) => r.read<String>('sig'))
        .distinct()
        .asyncMap((_) async {
      final logs = await (_db.select(_db.dailyLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.date.isBiggerOrEqualValue(lowerBoundDate) &
                t.date.isSmallerOrEqualValue(todayDate))
            ..orderBy([(t) => OrderingTerm.desc(t.date)])
            ..limit(92))
          .get();

      final completedTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.isCompleted.equals(true) &
                t.date.isBiggerOrEqualValue(lowerBoundDate) &
                t.date.isSmallerOrEqualValue(todayDate)))
          .get();
      final datesWithCompletedTask = <String>{
        for (final t in completedTasks)
          if (t.date != null) t.date!,
      };

      final logByDate = {for (final l in logs) l.date: l};

      var streak = 0;
      var cursorDate = todayDate;
      for (var i = 0; i < 90; i++) {
        final log = logByDate[cursorDate];
        if (log == null) {
          if (cursorDate == todayDate) {
            cursorDate = LogicalDate.addDays(cursorDate, -1);
            continue;
          }
          break;
        }

        if (log.dayType == 'off') {
          cursorDate = LogicalDate.addDays(cursorDate, -1);
          continue;
        }

        final isCheckedIn =
            log.productivityScore != null || log.antiWasteScore != null;
        final hasDoneTask = datesWithCompletedTask.contains(cursorDate);
        if (isCheckedIn || hasDoneTask) {
          streak++;
          cursorDate = LogicalDate.addDays(cursorDate, -1);
        } else if (cursorDate == todayDate) {
          cursorDate = LogicalDate.addDays(cursorDate, -1);
        } else {
          break;
        }
      }
      return streak;
    }).distinct();
  }

  /// Breaks down an un-frozen task into 1-level smaller subtasks atomically.
  Future<void> splitTaskIntoSubtasks({
    required String parentTaskId,
    required List<String> subtaskTitles,
  }) async {
    final cleaned = [
      for (final raw in subtaskTitles)
        if (raw.trim().isNotEmpty) raw.trim(),
    ];
    if (cleaned.isEmpty) return;

    final parent = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(parentTaskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (parent == null) return;
    if (parent.parentTaskId != null) {
      throw StateError('Subtasks are limited to 1 level only.');
    }
    if (parent.bucket == 'scheduled' && parent.date != null) {
      await assertDayNotFrozen(parent.date!);
    }

    final now = UtcTime.now();
    await _db.transaction(() async {
      for (var i = 0; i < cleaned.length; i++) {
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: DeterministicUuid.v4(),
                userId: userId,
                title: cleaned[i],
                bucket: Value(parent.bucket),
                date: Value(parent.date),
                plannedWeekStart: Value(parent.plannedWeekStart),
                parentTaskId: Value(parent.id),
                projectId: Value(parent.projectId),
                sortOrder: Value(i),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
      await (_db.update(_db.tasks)..where((t) => t.id.equals(parent.id))).write(
        TasksCompanion(
          isCompleted: const Value(false),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });

    if (parent.bucket == 'scheduled' && parent.date != null) {
      await recomputeDailyStat(parent.date!);
    }
  }

  /// Streams the active [WeeklyReview] for [weekStartDate] (`YYYY-MM-DD`).
  Stream<WeeklyReview?> watchWeeklyReview(String weekStartDate) {
    return (_db.select(_db.weeklyReviews)
          ..where((t) =>
              t.userId.equals(userId) &
              t.weekStartDate.equals(weekStartDate) &
              t.deletedAt.isNull())
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Inserts or updates a weekly review note synced cleanly to Supabase.
  Future<void> saveWeeklyReview({
    required String weekStartDate,
    required String nextWeekAdjustment,
  }) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.weeklyReviews)
          ..where((t) =>
              t.userId.equals(userId) &
              t.weekStartDate.equals(weekStartDate) &
              t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.weeklyReviews).insert(
            WeeklyReviewsCompanion.insert(
              id: DeterministicUuid.v4(),
              userId: userId,
              weekStartDate: weekStartDate,
              nextWeekAdjustment: Value(nextWeekAdjustment.trim()),
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );
    } else {
      await (_db.update(_db.weeklyReviews)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        WeeklyReviewsCompanion(
          nextWeekAdjustment: Value(nextWeekAdjustment.trim()),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    }
  }
}

final todayRepositoryProvider = Provider<TodayRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return TodayRepository(db, userId: userId);
});

`

---

## lib/data/sync/sync_service.dart
- **Path:** lib/data/sync/sync_service.dart

`dart
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/utils/notes_helper.dart';
import '../../core/utils/notes_merge_helper.dart';
import '../../core/utils/utc_time.dart';
import '../../features/timer/timer_controller.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import '../repositories/auth_repository.dart';
import '../repositories/today_repository.dart';

enum SyncPhase { idle, syncing, error }

class SyncSchemaOutdatedException implements Exception {
  const SyncSchemaOutdatedException({
    required this.serverVersion,
    required this.clientVersion,
  });

  final int serverVersion;
  final int clientVersion;

  @override
  String toString() =>
      'Sync schema outdated: server=$serverVersion, client=$clientVersion';
}

class SyncStatusState {
  const SyncStatusState({
    required this.phase,
    required this.pendingCount,
    this.lastSyncedAtUtc,
    this.lastError,
    this.consecutiveFailures = 0,
    this.schemaOutdated = false,
  });

  final SyncPhase phase;
  final int pendingCount;
  final DateTime? lastSyncedAtUtc;
  final String? lastError;
  final int consecutiveFailures;
  final bool schemaOutdated;

  bool get isStale5Days {
    if (lastSyncedAtUtc == null) return false;
    return UtcTime.now().difference(lastSyncedAtUtc!) >=
        const Duration(days: 5);
  }

  SyncStatusState copyWith({
    SyncPhase? phase,
    int? pendingCount,
    DateTime? lastSyncedAtUtc,
    String? lastError,
    bool clearError = false,
    int? consecutiveFailures,
    bool? schemaOutdated,
  }) {
    return SyncStatusState(
      phase: phase ?? this.phase,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncedAtUtc: lastSyncedAtUtc ?? this.lastSyncedAtUtc,
      lastError: clearError ? null : (lastError ?? this.lastError),
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      schemaOutdated: schemaOutdated ?? this.schemaOutdated,
    );
  }

  static const initial = SyncStatusState(
    phase: SyncPhase.idle,
    pendingCount: 0,
  );
}

abstract interface class RemoteSyncGateway {
  Future<int?> fetchServerSchemaVersion();

  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  });

  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
  });
}

class SupabaseRemoteSyncGateway implements RemoteSyncGateway {
  SupabaseRemoteSyncGateway(this._client);

  final SupabaseClient _client;

  @override
  Future<int?> fetchServerSchemaVersion() async {
    final row = await _client
        .from('app_metadata')
        .select('schema_version')
        .eq('key', 'sync')
        .maybeSingle();
    if (row == null) return null;
    return (row['schema_version'] as num?)?.toInt();
  }

  @override
  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  }) async {
    try {
      final res = await _client.rpc<dynamic>(
        'sync_push_batch',
        params: {
          'client_schema_version': clientSchemaVersion,
          'payload': payload,
        },
      );
      return Map<String, dynamic>.from(res as Map);
    } on PostgrestException catch (err) {
      _rethrowIfSchemaMismatch(err.message, clientSchemaVersion);
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
  }) async {
    try {
      final res = await _client.rpc<dynamic>(
        'sync_pull_delta',
        params: {
          'client_schema_version': clientSchemaVersion,
          'cursors': cursors,
        },
      );
      return Map<String, dynamic>.from(res as Map);
    } on PostgrestException catch (err) {
      _rethrowIfSchemaMismatch(err.message, clientSchemaVersion);
      rethrow;
    }
  }

  void _rethrowIfSchemaMismatch(String message, int clientVersion) {
    if (!message.contains('SCHEMA_MISMATCH')) return;
    final match = RegExp(r'server=(\d+)').firstMatch(message);
    final serverVersion =
        match != null ? int.tryParse(match.group(1)!) ?? 0 : 0;
    throw SyncSchemaOutdatedException(
      serverVersion: serverVersion,
      clientVersion: clientVersion,
    );
  }
}

class SyncEngine {
  SyncEngine({
    required this.db,
    required this.prefs,
    required this.remote,
  });

  static const int pullPageSize = 500;
  static const int pushBatchSize = 150;
  static const Duration tombstoneRetention = Duration(days: 30);
  static const Duration tombstoneCleanupInterval = Duration(hours: 24);
  static const int supportedSchemaVersion = 4;
  static const int _maxCasRetries = 2;

  static const List<String> syncTableOrder = [
    'settings',
    'projects',
    'recurring_tasks',
    'tasks',
    'daily_logs',
    'challenges',
    'challenge_logs',
    'weekly_reviews',
    'pomodoro_sessions',
    'time_waste_entries',
    'calendar_events',
  ];

  static final Set<String> _validSyncTables = syncTableOrder.toSet();

  final AppDatabase db;
  final SharedPreferences prefs;
  final RemoteSyncGateway remote;

  AppDatabase get _db => db;
  SharedPreferences get _prefs => prefs;
  RemoteSyncGateway get _remote => remote;

  String _cursorJsonKey(String userId, String table) =>
      'sync_rpc_cursor_${userId}_$table';

  String _legacyCursorKey(String userId, String table) =>
      'sync_cursor_${userId}_$table';

  String _legacyCursorIdKey(String userId, String table) =>
      'sync_cursor_id_${userId}_$table';

  String _lastSyncKey(String userId) => 'sync_last_at_$userId';

  String _lastTombstoneCleanupKey(String userId) =>
      'last_tombstone_cleanup_at_$userId';

  DateTime? getLastSyncedAt(String userId) {
    final raw = _prefs.getString(_lastSyncKey(userId));
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<int> countUnsyncedRows(String userId) async {
    final row = await _db.customSelect(
      '''
      SELECT
        (SELECT COUNT(*) FROM settings WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM projects WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM daily_logs WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM recurring_tasks WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM challenges WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM challenge_logs WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM weekly_reviews WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM pomodoro_sessions WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM time_waste_entries WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM calendar_events WHERE user_id = ? AND is_synced = 0)
        AS cnt
      ''',
      variables: [
        for (var i = 0; i < 11; i++) Variable.withString(userId),
      ],
    ).getSingle();
    return row.read<int>('cnt');
  }

  Future<void> _assertSchemaVersionMatches() async {
    final serverSchemaVersion = await _remote.fetchServerSchemaVersion();
    if (serverSchemaVersion != null &&
        serverSchemaVersion != supportedSchemaVersion) {
      throw SyncSchemaOutdatedException(
        serverVersion: serverSchemaVersion,
        clientVersion: supportedSchemaVersion,
      );
    }
  }

  /// Runs a full Pull-then-Push batched RPC sync cycle for [userId].
  Future<DateTime> synchronize(String userId) async {
    await _assertSchemaVersionMatches();

    final affectedDates = <String>{};

    // 1. Batched Delta Pull via sync_pull_delta RPC (2m overlap + dedupe).
    await _pullViaBatchRpc(userId, affectedDates);

    // 2. Batched Push via sync_push_batch RPC (with CAS & rejected-row guards).
    await _pushViaBatchRpc(userId, affectedDates);

    if (affectedDates.isNotEmpty) {
      final todayRepo = TodayRepository(_db, userId: userId);
      for (final d in affectedDates) {
        await todayRepo.recomputeDailyStat(d);
      }
    }

    // 3. Local-only tombstone compaction (>30d, already synced). Never deletes from server.
    await _cleanupTombstonesIfDue(userId);

    final syncedAt = UtcTime.now();
    await _prefs.setString(_lastSyncKey(userId), syncedAt.toIso8601String());
    return syncedAt;
  }

  /// Pushes pending dirty local rows via `sync_push_batch` without full pull.
  Future<DateTime> pushOnly(String userId) async {
    await _assertSchemaVersionMatches();

    final affectedDates = <String>{};
    await _pushViaBatchRpc(userId, affectedDates);

    if (affectedDates.isNotEmpty) {
      final todayRepo = TodayRepository(_db, userId: userId);
      for (final d in affectedDates) {
        await todayRepo.recomputeDailyStat(d);
      }
    }

    final syncedAt = UtcTime.now();
    await _prefs.setString(_lastSyncKey(userId), syncedAt.toIso8601String());
    return syncedAt;
  }

  Map<String, dynamic> _loadStoredCursors(String userId) {
    final cursors = <String, dynamic>{};
    for (final table in syncTableOrder) {
      final rawJson = _prefs.getString(_cursorJsonKey(userId, table));
      if (rawJson != null && rawJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawJson);
          if (decoded is Map) {
            cursors[table] = Map<String, dynamic>.from(decoded);
            continue;
          }
        } catch (_) {}
      }
      final legacyTs = _prefs.getString(_legacyCursorKey(userId, table));
      if (legacyTs != null && legacyTs.isNotEmpty) {
        final legacyId = _prefs.getString(_legacyCursorIdKey(userId, table));
        cursors[table] = {
          'ts': legacyTs,
          if (legacyId != null && legacyId.isNotEmpty) 'id': legacyId,
        };
      }
    }
    return cursors;
  }

  Future<void> _pullViaBatchRpc(
    String userId,
    Set<String> affectedDates,
  ) async {
    final persistedCursors = _loadStoredCursors(userId);
    var requestCursors = <String, dynamic>{
      for (final e in persistedCursors.entries)
        e.key: e.value is Map
            ? {
                ...Map<String, dynamic>.from(e.value as Map),
                'strict_keyset': false,
              }
            : e.value,
    };

    while (true) {
      final response = await _remote.syncPullDelta(
        clientSchemaVersion: supportedSchemaVersion,
        cursors: requestCursors,
      );

      final rowsMap =
          Map<String, dynamic>.from(response['rows'] as Map? ?? const {});
      final hasMoreMap =
          Map<String, dynamic>.from(response['has_more'] as Map? ?? const {});
      final nextCursorsRaw = Map<String, dynamic>.from(
        response['next_cursors'] as Map? ?? const {},
      );

      var appliedCount = 0;
      await _db.transaction(() async {
        for (final table in syncTableOrder) {
          final rawList = rowsMap[table] as List<dynamic>? ?? const [];
          if (rawList.isEmpty) continue;
          final rows = [
            for (final item in rawList) Map<String, dynamic>.from(item as Map),
          ];
          appliedCount += rows.length;
          await _applyPulledRowsForTable(table, rows, affectedDates);
        }
      });

      // Persist clean (non-strict) cursors atomically ONLY after DB commit.
      for (final table in syncTableOrder) {
        final next = nextCursorsRaw[table];
        if (next is Map) {
          final clean = <String, dynamic>{
            'ts': next['ts'],
            if (next['id'] != null) 'id': next['id'],
          };
          persistedCursors[table] = clean;
          await _prefs.setString(
            _cursorJsonKey(userId, table),
            jsonEncode(clean),
          );
        }
      }

      final anyMore = syncTableOrder.any((t) => hasMoreMap[t] == true);
      if (!anyMore || appliedCount == 0) break;

      // For continuation pages inside the same cycle, advance via strict_keyset
      // so tables never get stuck inside a dense 2-minute overlap window.
      requestCursors = {
        for (final table in syncTableOrder)
          if (persistedCursors[table] is Map)
            table: {
              ...Map<String, dynamic>.from(persistedCursors[table] as Map),
              'strict_keyset': true,
            },
      };
    }
  }

  Future<void> _applyPulledRowsForTable(
    String table,
    List<Map<String, dynamic>> rows,
    Set<String> affectedDates,
  ) async {
    switch (table) {
      case 'settings':
        for (final r in rows) {
          await _mergeRemoteSetting(r);
        }
      case 'projects':
        for (final r in rows) {
          await _mergeRemoteProject(r);
        }
      case 'recurring_tasks':
        final ordered = [
          ...rows.where((r) => r['parent_recurring_id'] == null),
          ...rows.where((r) => r['parent_recurring_id'] != null),
        ];
        for (final r in ordered) {
          await _mergeRemoteRecurringTask(r);
        }
      case 'tasks':
        final ordered = [
          ...rows.where((r) => r['parent_task_id'] == null),
          ...rows.where((r) => r['parent_task_id'] != null),
        ];
        for (final r in ordered) {
          await _mergeRemoteTask(r, affectedDates);
        }
      case 'daily_logs':
        for (final r in rows) {
          await _mergeRemoteDailyLog(r, affectedDates);
        }
      case 'challenges':
        for (final r in rows) {
          await _mergeRemoteChallenge(r);
        }
      case 'challenge_logs':
        for (final r in rows) {
          await _mergeRemoteChallengeLog(r);
        }
      case 'weekly_reviews':
        for (final r in rows) {
          await _mergeRemoteWeeklyReview(r);
        }
      case 'pomodoro_sessions':
        for (final r in rows) {
          await _mergeRemotePomodoroSession(r, affectedDates);
        }
      case 'time_waste_entries':
        for (final r in rows) {
          await _mergeRemoteTimeWasteEntry(r, affectedDates);
        }
      case 'calendar_events':
        for (final r in rows) {
          await _mergeRemoteCalendarEvent(r);
        }
    }
  }

  Future<void> _pushViaBatchRpc(
    String userId,
    Set<String> affectedDates,
  ) async {
    for (var attempt = 0; attempt <= _maxCasRetries; attempt++) {
      final flatEntries = await _collectDirtyEntries(userId);
      if (flatEntries.isEmpty) return;

      var hasConflicts = false;

      for (var i = 0; i < flatEntries.length; i += pushBatchSize) {
        final chunk = flatEntries.sublist(
          i,
          math.min(i + pushBatchSize, flatEntries.length),
        );

        final payload = <String, List<Map<String, dynamic>>>{};
        final sentUpdatedByKey = <String, String>{};
        for (final entry in chunk) {
          payload.putIfAbsent(entry.table, () => []).add(entry.row);
          sentUpdatedByKey['${entry.table}::${entry.row['id']}'] =
              entry.row['updated_at'] as String;
        }

        final response = await _remote.syncPushBatch(
          clientSchemaVersion: supportedSchemaVersion,
          payload: payload,
        );

        final applied =
            response['applied'] as List<dynamic>? ?? const <dynamic>[];
        final rejected =
            response['rejected'] as List<dynamic>? ?? const <dynamic>[];
        final conflicts =
            response['conflicts'] as List<dynamic>? ?? const <dynamic>[];

        if (conflicts.isNotEmpty) {
          hasConflicts = true;
        }

        await _db.transaction(() async {
          for (final raw in applied) {
            final item = Map<String, dynamic>.from(raw as Map);
            final table = item['table'] as String;
            if (!_validSyncTables.contains(table)) continue;
            final id = item['id'] as String;
            final updatedIso = item['updated_at'] as String;
            final srvRaw = item['server_updated_at'] as String?;
            final srvIso =
                srvRaw != null ? UtcTime.toIso(UtcTime.fromIso(srvRaw)) : null;
            await _db.customStatement(
              '''
              UPDATE $table
              SET is_synced = 1,
                  server_updated_at = COALESCE(?, server_updated_at)
              WHERE id = ? AND updated_at = ?
              ''',
              [srvIso, id, updatedIso],
            );
          }

          for (final raw in rejected) {
            final item = Map<String, dynamic>.from(raw as Map);
            final table = item['table'] as String;
            if (!_validSyncTables.contains(table)) continue;
            final id = item['id'] as String;
            final serverRowRaw = item['server_row'];
            if (serverRowRaw is! Map) continue;

            final sentUpdated = sentUpdatedByKey['$table::$id'];
            final currentUpdated = await _readLocalUpdatedAtIso(table, id);
            // Apply server authoritative row ONLY if user did not edit locally
            // after this push batch was snapshotted.
            if (sentUpdated != null && currentUpdated == sentUpdated) {
              await _applyServerRowAuthoritative(
                table,
                Map<String, dynamic>.from(serverRowRaw),
                affectedDates,
              );
            }
          }

          for (final raw in conflicts) {
            final item = Map<String, dynamic>.from(raw as Map);
            final table = item['table'] as String?;
            if (table != 'daily_logs') continue;
            final id = item['id'] as String;
            final serverRowRaw = item['server_row'];
            if (serverRowRaw is! Map) continue;
            await _resolveDailyLogCasConflict(
              id: id,
              serverRow: Map<String, dynamic>.from(serverRowRaw),
              affectedDates: affectedDates,
            );
          }
        });
      }

      if (!hasConflicts) return;
    }
  }

  Future<String?> _readLocalUpdatedAtIso(String table, String id) async {
    if (!_validSyncTables.contains(table)) return null;
    final row = await _db.customSelect(
      'SELECT updated_at FROM $table WHERE id = ? LIMIT 1',
      variables: [Variable.withString(id)],
    ).getSingleOrNull();
    return row?.readNullable<String>('updated_at');
  }

  Future<void> _applyServerRowAuthoritative(
    String table,
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    switch (table) {
      case 'settings':
        await _insertRemoteSetting(row);
      case 'projects':
        await _insertRemoteProject(row);
      case 'recurring_tasks':
        await _insertRemoteRecurringTask(row);
      case 'tasks':
        await _insertRemoteTask(row, affectedDates, null);
      case 'daily_logs':
        await _insertRemoteDailyLog(row, affectedDates);
      case 'challenges':
        await _insertRemoteChallenge(row);
      case 'challenge_logs':
        await _insertRemoteChallengeLog(row);
      case 'weekly_reviews':
        await _insertRemoteWeeklyReview(row);
      case 'pomodoro_sessions':
        await _insertRemotePomodoroSession(row, affectedDates);
      case 'time_waste_entries':
        await _insertRemoteTimeWasteEntry(row, affectedDates, null);
      case 'calendar_events':
        await _insertRemoteCalendarEvent(row);
    }
  }

  Future<void> _resolveDailyLogCasConflict({
    required String id,
    required Map<String, dynamic> serverRow,
    required Set<String> affectedDates,
  }) async {
    final local = await (_db.select(_db.dailyLogs)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local == null) {
      await _insertRemoteDailyLog(serverRow, affectedDates);
      return;
    }

    affectedDates.add(local.date);
    final remoteNotes = serverRow['notes_text'] as String? ?? '';
    final mergedNotes = NotesMergeHelper.merge(
      localText: local.notesText,
      remoteText: remoteNotes,
    );
    final mergedTags = NotesHelper.extractAndNormalizeTags(mergedNotes);
    final remoteUpdated = UtcTime.fromIso(serverRow['updated_at'] as String);
    final remoteSrvUpdated =
        UtcTime.fromIso(serverRow['server_updated_at'] as String);
    final localWinsScalars = !local.updatedAt.isBefore(remoteUpdated);
    final bumpUpdated = local.updatedAt.isAfter(remoteUpdated)
        ? local.updatedAt
        : remoteUpdated.add(const Duration(milliseconds: 1));

    await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(id))).write(
      DailyLogsCompanion(
        notesText: Value(mergedNotes),
        extractedTags: Value(mergedTags),
        productivityScore: localWinsScalars
            ? Value(local.productivityScore)
            : Value((serverRow['productivity_score'] as num?)?.toInt()),
        antiWasteScore: localWinsScalars
            ? Value(local.antiWasteScore)
            : Value((serverRow['anti_waste_score'] as num?)?.toInt()),
        highlight: localWinsScalars
            ? Value(local.highlight)
            : Value(serverRow['highlight'] as String?),
        dayType: localWinsScalars
            ? Value(local.dayType)
            : Value(serverRow['day_type'] as String? ?? 'normal'),
        sleepHours: localWinsScalars
            ? Value(local.sleepHours)
            : Value((serverRow['sleep_hours'] as num?)?.toDouble()),
        energyLevel: localWinsScalars
            ? Value(local.energyLevel)
            : Value((serverRow['energy_level'] as num?)?.toInt()),
        closedAt: localWinsScalars
            ? Value(local.closedAt)
            : Value(
                serverRow['closed_at'] != null
                    ? UtcTime.fromIso(serverRow['closed_at'] as String)
                    : null,
              ),
        deletedAt: localWinsScalars
            ? Value(local.deletedAt)
            : Value(
                serverRow['deleted_at'] != null
                    ? UtcTime.fromIso(serverRow['deleted_at'] as String)
                    : null,
              ),
        updatedAt: Value(bumpUpdated),
        serverUpdatedAt: Value(remoteSrvUpdated),
        isSynced: const Value(false),
      ),
    );
  }

  Future<List<({String table, Map<String, dynamic> row})>> _collectDirtyEntries(
    String userId,
  ) async {
    final entries = <({String table, Map<String, dynamic> row})>[];

    final dirtySettings = await (_db.select(_db.settings)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtySettings) {
      entries.add((
        table: 'settings',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'week_start_day': row.weekStartDay,
          'day_cutoff_hour': row.dayCutoffHour,
          'reminder_time': row.reminderTime,
          'morning_reminder_time': row.morningReminderTime,
          'streak_threshold_default': row.streakThresholdDefault,
          'pomodoro_focus_min': row.pomodoroFocusMin,
          'pomodoro_break_min': row.pomodoroBreakMin,
          'monthly_target_percent': row.monthlyTargetPercent,
          'short_break_min': row.shortBreakMin,
          'long_break_min': row.longBreakMin,
          'long_break_interval': row.longBreakInterval,
          'auto_start_pomodoro': row.autoStartPomodoro,
          'auto_start_break': row.autoStartBreak,
          'disable_breaks': row.disableBreaks,
          'ending_soon_alert_min': row.endingSoonAlertMin,
          'daily_focus_budget_min': row.dailyFocusBudgetMin,
          'effective_day_hours': row.effectiveDayHours,
          'default_task_estimate_min': row.defaultTaskEstimateMin,
          'weekly_review_day': row.weeklyReviewDay,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyProjects = await (_db.select(_db.projects)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyProjects) {
      entries.add((
        table: 'projects',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'name': row.name,
          'color_hex': row.colorHex,
          'icon': row.icon,
          'sort_order': row.sortOrder,
          'is_archived': row.isArchived,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyRec = await (_db.select(_db.recurringTasks)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.parentRecurringId)]))
        .get();
    for (final row in [
      ...dirtyRec.where((r) => r.parentRecurringId == null),
      ...dirtyRec.where((r) => r.parentRecurringId != null),
    ]) {
      entries.add((
        table: 'recurring_tasks',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'days_of_week': row.daysOfWeek,
          'is_active': row.isActive,
          'parent_recurring_id': row.parentRecurringId,
          'sort_order': row.sortOrder,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyTasks = await (_db.select(_db.tasks)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
    for (final row in [
      ...dirtyTasks.where((r) => r.parentTaskId == null),
      ...dirtyTasks.where((r) => r.parentTaskId != null),
    ]) {
      entries.add((
        table: 'tasks',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'date': row.date,
          'bucket': row.bucket,
          'planned_week_start': row.plannedWeekStart,
          'is_completed': row.isCompleted,
          'completed_at':
              row.completedAt != null ? UtcTime.toIso(row.completedAt!) : null,
          'parent_task_id': row.parentTaskId,
          'recurring_task_id': row.recurringTaskId,
          'carried_from_task_id': row.carriedFromTaskId,
          'sort_order': row.sortOrder,
          'project_id': row.projectId,
          'estimated_minutes': row.estimatedMinutes,
          'custom_pomodoro_min': row.customPomodoroMin,
          'priority': row.priority,
          'note': row.note,
          'is_top_priority': row.isTopPriority,
          'defer_count': row.deferCount,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyLogs = await (_db.select(_db.dailyLogs)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyLogs) {
      entries.add((
        table: 'daily_logs',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'date': row.date,
          'productivity_score': row.productivityScore,
          'anti_waste_score': row.antiWasteScore,
          'notes_text': row.notesText,
          'extracted_tags': row.extractedTags,
          'highlight': row.highlight,
          'day_type': row.dayType,
          'sleep_hours': row.sleepHours,
          'energy_level': row.energyLevel,
          'closed_at':
              row.closedAt != null ? UtcTime.toIso(row.closedAt!) : null,
          'base_server_updated_at': row.serverUpdatedAt != null
              ? UtcTime.toIso(row.serverUpdatedAt!)
              : null,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyChallenges = await (_db.select(_db.challenges)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyChallenges) {
      entries.add((
        table: 'challenges',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'start_date': row.startDate,
          'end_date': row.endDate,
          'is_active': row.isActive,
          'streak_threshold': row.streakThreshold,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyChallengeLogs = await (_db.select(_db.challengeLogs)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyChallengeLogs) {
      entries.add((
        table: 'challenge_logs',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'challenge_id': row.challengeId,
          'date': row.date,
          'score': row.score,
          'low_score_reason': row.lowScoreReason,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyReviews = await (_db.select(_db.weeklyReviews)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyReviews) {
      entries.add((
        table: 'weekly_reviews',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'week_start_date': row.weekStartDate,
          'next_week_adjustment': row.nextWeekAdjustment,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyPomodoro = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyPomodoro) {
      entries.add((
        table: 'pomodoro_sessions',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'date': row.date,
          'started_at': UtcTime.toIso(row.startedAt),
          'ended_at':
              row.endedAt != null ? UtcTime.toIso(row.endedAt!) : null,
          'duration_sec': row.durationSec,
          'kind': row.kind,
          'task_id': row.taskId,
          'completed': row.completed,
          'project_id': row.projectId,
          'mode': row.mode,
          'planned_duration_sec': row.plannedDurationSec,
          'actual_duration_sec': row.actualDurationSec,
          'was_interrupted': row.wasInterrupted,
          'is_manual': row.isManual,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyWaste = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyWaste) {
      entries.add((
        table: 'time_waste_entries',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'date': row.date,
          'reason': row.reason,
          'minutes': row.minutes,
          'note': row.note,
          'occurred_at': UtcTime.toIso(row.occurredAt),
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyEvents = await (_db.select(_db.calendarEvents)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyEvents) {
      entries.add((
        table: 'calendar_events',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'start_date': row.startDate,
          'end_date': row.endDate,
          'start_time': row.startTime,
          'end_time': row.endTime,
          'days_of_week': row.daysOfWeek,
          'note': row.note,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    return entries;
  }

  bool _localWinsLww({
    required bool localIsSynced,
    required DateTime localUpdatedAt,
    required DateTime remoteUpdatedAt,
  }) {
    return !localIsSynced && localUpdatedAt.isAfter(remoteUpdatedAt);
  }

  Future<void> _mergeRemoteSetting(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.settings)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteSetting(row);
  }

  Future<void> _insertRemoteSetting(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            weekStartDay: Value((row['week_start_day'] as num).toInt()),
            dayCutoffHour: Value((row['day_cutoff_hour'] as num).toInt()),
            reminderTime: Value(row['reminder_time'] as String),
            morningReminderTime: Value(row['morning_reminder_time'] as String?),
            streakThresholdDefault:
                Value((row['streak_threshold_default'] as num).toInt()),
            pomodoroFocusMin: Value((row['pomodoro_focus_min'] as num).toInt()),
            pomodoroBreakMin: Value((row['pomodoro_break_min'] as num).toInt()),
            monthlyTargetPercent:
                Value((row['monthly_target_percent'] as num).toInt()),
            shortBreakMin:
                Value((row['short_break_min'] as num? ?? 5).toInt()),
            longBreakMin:
                Value((row['long_break_min'] as num? ?? 15).toInt()),
            longBreakInterval:
                Value((row['long_break_interval'] as num? ?? 4).toInt()),
            autoStartPomodoro:
                Value(row['auto_start_pomodoro'] as bool? ?? false),
            autoStartBreak: Value(row['auto_start_break'] as bool? ?? false),
            disableBreaks: Value(row['disable_breaks'] as bool? ?? false),
            endingSoonAlertMin:
                Value((row['ending_soon_alert_min'] as num? ?? 1).toInt()),
            dailyFocusBudgetMin:
                Value((row['daily_focus_budget_min'] as num? ?? 300).toInt()),
            effectiveDayHours:
                Value((row['effective_day_hours'] as num? ?? 10).toInt()),
            defaultTaskEstimateMin:
                Value((row['default_task_estimate_min'] as num? ?? 0).toInt()),
            weeklyReviewDay:
                Value((row['weekly_review_day'] as num? ?? 5).toInt()),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteProject(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.projects)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteProject(row);
  }

  Future<void> _insertRemoteProject(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.projects).insertOnConflictUpdate(
          ProjectsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            name: row['name'] as String,
            colorHex: Value(row['color_hex'] as String? ?? '#1F4E43'),
            icon: Value(row['icon'] as String? ?? 'folder'),
            sortOrder: Value((row['sort_order'] as num? ?? 0).toInt()),
            isArchived: Value(row['is_archived'] as bool? ?? false),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteRecurringTask(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.recurringTasks)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteRecurringTask(row);
  }

  Future<void> _insertRemoteRecurringTask(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final days = (row['days_of_week'] as List<dynamic>? ?? const [])
        .map((e) => (e as num).toInt())
        .toList();

    await _db.into(_db.recurringTasks).insertOnConflictUpdate(
          RecurringTasksCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            daysOfWeek: Value(days),
            isActive: Value(row['is_active'] as bool? ?? true),
            parentRecurringId: Value(row['parent_recurring_id'] as String?),
            sortOrder: Value((row['sort_order'] as num? ?? 0).toInt()),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteTask(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.tasks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteTask(row, affectedDates, local);
  }

  Future<void> _insertRemoteTask(
    Map<String, dynamic> row,
    Set<String> affectedDates,
    TaskItem? existingLocal,
  ) async {
    final id = row['id'] as String;
    final local = existingLocal ??
        await (_db.select(_db.tasks)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    final date = row['date'] as String?;
    final plannedWeekStart = row['planned_week_start'] as String?;
    final bucket = row['bucket'] as String? ??
        (date != null
            ? 'scheduled'
            : (plannedWeekStart != null ? 'this_week' : 'inbox'));
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);

    if (date != null) {
      affectedDates.add(date);
    }
    if (local != null && local.date != null && local.date != date) {
      affectedDates.add(local.date!);
    }

    await _db.into(_db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            date: Value(date),
            bucket: Value(bucket),
            plannedWeekStart: Value(plannedWeekStart),
            isCompleted: Value(row['is_completed'] as bool? ?? false),
            completedAt: Value(
              row['completed_at'] != null
                  ? UtcTime.fromIso(row['completed_at'] as String)
                  : null,
            ),
            parentTaskId: Value(row['parent_task_id'] as String?),
            recurringTaskId: Value(row['recurring_task_id'] as String?),
            carriedFromTaskId: Value(row['carried_from_task_id'] as String?),
            sortOrder: Value((row['sort_order'] as num? ?? 0).toInt()),
            projectId: Value(row['project_id'] as String?),
            estimatedMinutes:
                Value((row['estimated_minutes'] as num? ?? 0).toInt()),
            customPomodoroMin:
                Value((row['custom_pomodoro_min'] as num?)?.toInt()),
            priority: Value((row['priority'] as num? ?? 0).toInt()),
            note: Value(row['note'] as String?),
            isTopPriority: Value(row['is_top_priority'] as bool? ?? false),
            deferCount: Value((row['defer_count'] as num? ?? 0).toInt()),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteDailyLog(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final userId = row['user_id'] as String;
    final date = row['date'] as String;
    affectedDates.add(date);
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final remoteNotes = row['notes_text'] as String? ?? '';
    final remoteTags = (row['extracted_tags'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();

    final local = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.id.equals(id) |
              (t.userId.equals(userId) &
                  t.date.equals(date) &
                  t.deletedAt.isNull())))
        .getSingleOrNull();

    if (local == null) {
      await _insertRemoteDailyLog(row, affectedDates);
      return;
    }

    final String finalNotes;
    final List<String> finalTags;
    final bool keepDirty;
    if (!local.isSynced && local.notesText.trim() != remoteNotes.trim()) {
      finalNotes = NotesMergeHelper.merge(
        localText: local.notesText,
        remoteText: remoteNotes,
      );
      finalTags = NotesHelper.extractAndNormalizeTags(finalNotes);
      keepDirty = finalNotes.trim() != remoteNotes.trim();
    } else if (_localWinsLww(
      localIsSynced: local.isSynced,
      localUpdatedAt: local.updatedAt,
      remoteUpdatedAt: remoteUpdated,
    )) {
      finalNotes = local.notesText;
      finalTags = local.extractedTags;
      keepDirty = true;
    } else {
      finalNotes = remoteNotes;
      finalTags = remoteTags;
      keepDirty = false;
    }

    final localWinsScalars = _localWinsLww(
      localIsSynced: local.isSynced,
      localUpdatedAt: local.updatedAt,
      remoteUpdatedAt: remoteUpdated,
    );

    await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(local.id))).write(
      DailyLogsCompanion(
        notesText: Value(finalNotes),
        extractedTags: Value(finalTags),
        productivityScore: localWinsScalars
            ? Value(local.productivityScore)
            : Value((row['productivity_score'] as num?)?.toInt()),
        antiWasteScore: localWinsScalars
            ? Value(local.antiWasteScore)
            : Value((row['anti_waste_score'] as num?)?.toInt()),
        highlight: localWinsScalars
            ? Value(local.highlight)
            : Value(row['highlight'] as String?),
        dayType: localWinsScalars
            ? Value(local.dayType)
            : Value(row['day_type'] as String? ?? 'normal'),
        sleepHours: localWinsScalars
            ? Value(local.sleepHours)
            : Value((row['sleep_hours'] as num?)?.toDouble()),
        energyLevel: localWinsScalars
            ? Value(local.energyLevel)
            : Value((row['energy_level'] as num?)?.toInt()),
        closedAt: localWinsScalars
            ? Value(local.closedAt)
            : Value(
                row['closed_at'] != null
                    ? UtcTime.fromIso(row['closed_at'] as String)
                    : null,
              ),
        updatedAt: Value(
          localWinsScalars ? local.updatedAt : remoteUpdated,
        ),
        serverUpdatedAt: Value(
          UtcTime.fromIso(row['server_updated_at'] as String),
        ),
        deletedAt: localWinsScalars
            ? Value(local.deletedAt)
            : Value(
                row['deleted_at'] != null
                    ? UtcTime.fromIso(row['deleted_at'] as String)
                    : null,
              ),
        isSynced: Value(!(keepDirty || localWinsScalars)),
      ),
    );
  }

  Future<void> _insertRemoteDailyLog(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final date = row['date'] as String;
    affectedDates.add(date);
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final remoteNotes = row['notes_text'] as String? ?? '';
    final remoteTags = (row['extracted_tags'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();

    await _db.into(_db.dailyLogs).insertOnConflictUpdate(
          DailyLogsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            date: date,
            productivityScore:
                Value((row['productivity_score'] as num?)?.toInt()),
            antiWasteScore: Value((row['anti_waste_score'] as num?)?.toInt()),
            notesText: Value(remoteNotes),
            extractedTags: Value(remoteTags),
            highlight: Value(row['highlight'] as String?),
            dayType: Value(row['day_type'] as String? ?? 'normal'),
            sleepHours: Value((row['sleep_hours'] as num?)?.toDouble()),
            energyLevel: Value((row['energy_level'] as num?)?.toInt()),
            closedAt: Value(
              row['closed_at'] != null
                  ? UtcTime.fromIso(row['closed_at'] as String)
                  : null,
            ),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteChallenge(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.challenges)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteChallenge(row);
  }

  Future<void> _insertRemoteChallenge(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.challenges).insertOnConflictUpdate(
          ChallengesCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            startDate: row['start_date'] as String,
            endDate: row['end_date'] as String,
            isActive: Value(row['is_active'] as bool? ?? true),
            streakThreshold:
                Value((row['streak_threshold'] as num? ?? 7).toInt()),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteChallengeLog(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.challengeLogs)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteChallengeLog(row);
  }

  Future<void> _insertRemoteChallengeLog(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.challengeLogs).insertOnConflictUpdate(
          ChallengeLogsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            challengeId: row['challenge_id'] as String,
            date: row['date'] as String,
            score: (row['score'] as num).toInt(),
            lowScoreReason: Value(row['low_score_reason'] as String?),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteWeeklyReview(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.weeklyReviews)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteWeeklyReview(row);
  }

  Future<void> _insertRemoteWeeklyReview(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.weeklyReviews).insertOnConflictUpdate(
          WeeklyReviewsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            weekStartDate: row['week_start_date'] as String,
            nextWeekAdjustment:
                Value(row['next_week_adjustment'] as String? ?? ''),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  /// Append-Only + Soft Delete only (no LWW updates on existing sessions).
  Future<void> _mergeRemotePomodoroSession(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final date = row['date'] as String;
    final remoteDeletedAt = row['deleted_at'] != null
        ? UtcTime.fromIso(row['deleted_at'] as String)
        : null;
    final local = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (local != null) {
      if (remoteDeletedAt != null && local.deletedAt == null) {
        affectedDates.add(local.date);
        await (_db.update(_db.pomodoroSessions)..where((t) => t.id.equals(id)))
            .write(
          PomodoroSessionsCompanion(
            deletedAt: Value(remoteDeletedAt),
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            isSynced: const Value(true),
          ),
        );
      }
      return;
    }

    affectedDates.add(date);
    await _db.into(_db.pomodoroSessions).insert(
          PomodoroSessionsCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            date: date,
            startedAt: UtcTime.fromIso(row['started_at'] as String),
            endedAt: Value(
              row['ended_at'] != null
                  ? UtcTime.fromIso(row['ended_at'] as String)
                  : null,
            ),
            durationSec: Value((row['duration_sec'] as num? ?? 0).toInt()),
            kind: Value(row['kind'] as String? ?? 'focus'),
            taskId: Value(row['task_id'] as String?),
            completed: Value(row['completed'] as bool? ?? false),
            projectId: Value(row['project_id'] as String?),
            mode: Value(row['mode'] as String? ?? 'countdown'),
            plannedDurationSec:
                Value((row['planned_duration_sec'] as num? ?? 0).toInt()),
            actualDurationSec:
                Value((row['actual_duration_sec'] as num? ?? 0).toInt()),
            wasInterrupted: Value(row['was_interrupted'] as bool? ?? false),
            isManual: Value(row['is_manual'] as bool? ?? false),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: UtcTime.fromIso(row['updated_at'] as String),
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(remoteDeletedAt),
            isSynced: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> _insertRemotePomodoroSession(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final date = row['date'] as String;
    affectedDates.add(date);
    final remoteDeletedAt = row['deleted_at'] != null
        ? UtcTime.fromIso(row['deleted_at'] as String)
        : null;
    await _db.into(_db.pomodoroSessions).insertOnConflictUpdate(
          PomodoroSessionsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            date: date,
            startedAt: UtcTime.fromIso(row['started_at'] as String),
            endedAt: Value(
              row['ended_at'] != null
                  ? UtcTime.fromIso(row['ended_at'] as String)
                  : null,
            ),
            durationSec: Value((row['duration_sec'] as num? ?? 0).toInt()),
            kind: Value(row['kind'] as String? ?? 'focus'),
            taskId: Value(row['task_id'] as String?),
            completed: Value(row['completed'] as bool? ?? false),
            projectId: Value(row['project_id'] as String?),
            mode: Value(row['mode'] as String? ?? 'countdown'),
            plannedDurationSec:
                Value((row['planned_duration_sec'] as num? ?? 0).toInt()),
            actualDurationSec:
                Value((row['actual_duration_sec'] as num? ?? 0).toInt()),
            wasInterrupted: Value(row['was_interrupted'] as bool? ?? false),
            isManual: Value(row['is_manual'] as bool? ?? false),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: UtcTime.fromIso(row['updated_at'] as String),
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(remoteDeletedAt),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteTimeWasteEntry(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteTimeWasteEntry(row, affectedDates, local);
  }

  Future<void> _insertRemoteTimeWasteEntry(
    Map<String, dynamic> row,
    Set<String> affectedDates,
    TimeWasteEntry? existingLocal,
  ) async {
    final id = row['id'] as String;
    final local = existingLocal ??
        await (_db.select(_db.timeWasteEntries)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    final date = row['date'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);

    affectedDates.add(date);
    if (local != null && local.date != date) {
      affectedDates.add(local.date);
    }

    await _db.into(_db.timeWasteEntries).insertOnConflictUpdate(
          TimeWasteEntriesCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            date: date,
            reason: row['reason'] as String,
            minutes: (row['minutes'] as num).toInt(),
            note: Value(row['note'] as String?),
            occurredAt: UtcTime.fromIso(row['occurred_at'] as String),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteCalendarEvent(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.calendarEvents)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    await _insertRemoteCalendarEvent(row);
  }

  Future<void> _insertRemoteCalendarEvent(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final rawDays = row['days_of_week'] as List<dynamic>?;
    final daysOfWeek = rawDays?.map((e) => (e as num).toInt()).toList();

    await _db.into(_db.calendarEvents).insertOnConflictUpdate(
          CalendarEventsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            startDate: row['start_date'] as String,
            endDate: Value(row['end_date'] as String?),
            startTime: row['start_time'] as String,
            endTime: row['end_time'] as String,
            daysOfWeek: Value(daysOfWeek),
            note: Value(row['note'] as String?),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _cleanupTombstonesIfDue(String userId) async {
    final key = _lastTombstoneCleanupKey(userId);
    final rawLast = _prefs.getString(key);
    final now = UtcTime.now();
    if (rawLast != null && rawLast.isNotEmpty) {
      final last = DateTime.tryParse(rawLast)?.toUtc();
      if (last != null && now.difference(last) < tombstoneCleanupInterval) {
        return;
      }
    }
    await _cleanupTombstones(userId);
    await _prefs.setString(key, now.toIso8601String());
  }

  Future<void> _cleanupTombstones(String userId) async {
    final cutoff = UtcTime.now().subtract(tombstoneRetention);
    final cutoffIso = UtcTime.toIso(cutoff);

    for (final tbl in syncTableOrder) {
      await _db.customStatement(
        'DELETE FROM $tbl WHERE user_id = ? AND is_synced = 1 AND deleted_at IS NOT NULL AND deleted_at < ?',
        [userId, cutoffIso],
      );
      // Never purge tombstones from Supabase so devices offline >30d
      // always receive deleted_at tombstones cleanly.
    }
  }
}

class SyncController extends Notifier<SyncStatusState> {
  Timer? _inactivityTimer;
  Timer? _backoffTimer;
  bool _isRunning = false;
  int _generation = 0;

  @override
  SyncStatusState build() {
    _generation++;
    final myGen = _generation;
    ref.onDispose(() {
      _generation++;
      _inactivityTimer?.cancel();
      _backoffTimer?.cancel();
    });
    final auth = ref.watch(authControllerProvider);
    final db = ref.watch(appDatabaseProvider);
    final prefs = ref.watch(sharedPreferencesProvider);

    final lastSyncedAt = _readLastSync(prefs, auth.userId);
    unawaited(_refreshPendingCount(db, auth.userId, myGen));

    return SyncStatusState(
      phase: SyncPhase.idle,
      pendingCount: 0,
      lastSyncedAtUtc: lastSyncedAt,
    );
  }

  bool _isStaleGeneration(int gen, String userId) =>
      !ref.mounted ||
      gen != _generation ||
      ref.read(authControllerProvider).userId != userId;

  DateTime? _readLastSync(SharedPreferences prefs, String userId) {
    final raw = prefs.getString('sync_last_at_$userId');
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<void> _refreshPendingCount(
    AppDatabase db,
    String userId,
    int gen,
  ) async {
    final engine = SyncEngine(
      db: db,
      prefs: ref.read(sharedPreferencesProvider),
      remote: _buildGateway() ?? _NoopRemoteGateway(),
    );
    final pending = await engine.countUnsyncedRows(userId);
    if (_isStaleGeneration(gen, userId)) return;
    state = state.copyWith(pendingCount: pending);
  }

  RemoteSyncGateway? _buildGateway() {
    final override = ref.read(syncRemoteGatewayOverrideProvider);
    if (override != null) return override;
    try {
      return SupabaseRemoteSyncGateway(Supabase.instance.client);
    } catch (_) {
      return null;
    }
  }

  /// Schedules a batched sync 35 seconds after local edits stop (Section 11.5).
  void scheduleInactivitySync() {
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    if (ref.read(timerControllerProvider).status == TimerStatus.running) {
      return;
    }
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(seconds: 35), () {
      unawaited(syncNow());
    });
  }

  /// Used on app resume: skips redundant remote pull if no local pending
  /// changes exist and the last sync succeeded less than 2 minutes ago.
  Future<void> syncOnResume() async {
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    final db = ref.read(appDatabaseProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final engine = SyncEngine(
      db: db,
      prefs: prefs,
      remote: _buildGateway() ?? _NoopRemoteGateway(),
    );
    final pending = await engine.countUnsyncedRows(auth.userId);
    if (!ref.mounted) return;
    final last = state.lastSyncedAtUtc ?? engine.getLastSyncedAt(auth.userId);
    if (pending == 0 &&
        last != null &&
        UtcTime.now().difference(last) < const Duration(minutes: 2)) {
      return;
    }
    await syncNow();
  }

  /// Used on app pause/background: pushes pending rows only (skips pull).
  Future<void> syncOnPause() async {
    if (_isRunning) return;
    if (ref.read(timerControllerProvider).status == TimerStatus.running) {
      return;
    }
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    final gateway = _buildGateway();
    if (gateway == null) return;

    final userId = auth.userId;
    final gen = _generation;
    final engine = SyncEngine(
      db: ref.read(appDatabaseProvider),
      prefs: ref.read(sharedPreferencesProvider),
      remote: gateway,
    );
    final pending = await engine.countUnsyncedRows(userId);
    if (pending <= 0 || _isStaleGeneration(gen, userId)) return;

    _isRunning = true;
    _inactivityTimer?.cancel();
    try {
      final syncedAt = await engine.pushOnly(userId);
      final remaining = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = SyncStatusState(
        phase: SyncPhase.idle,
        pendingCount: remaining,
        lastSyncedAtUtc: syncedAt,
        consecutiveFailures: 0,
        schemaOutdated: false,
      );
    } catch (_) {
      // Non-fatal background pause push; retry resumes on next foreground/syncNow.
    } finally {
      _isRunning = false;
    }
  }

  Future<void> syncNow({bool isRetry = false}) async {
    if (_isRunning) return;
    if (ref.read(timerControllerProvider).status == TimerStatus.running) {
      return;
    }
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    final gateway = _buildGateway();
    if (gateway == null) return;

    final userId = auth.userId;
    final gen = _generation;

    _isRunning = true;
    _inactivityTimer?.cancel();
    if (!isRetry) _backoffTimer?.cancel();

    state = state.copyWith(phase: SyncPhase.syncing, clearError: true);

    final engine = SyncEngine(
      db: ref.read(appDatabaseProvider),
      prefs: ref.read(sharedPreferencesProvider),
      remote: gateway,
    );

    try {
      final syncedAt = await engine.synchronize(userId);
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = SyncStatusState(
        phase: SyncPhase.idle,
        pendingCount: pending,
        lastSyncedAtUtc: syncedAt,
        consecutiveFailures: 0,
        schemaOutdated: false,
      );
    } on SyncSchemaOutdatedException catch (err) {
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = state.copyWith(
        phase: SyncPhase.error,
        pendingCount: pending,
        lastError: err.toString(),
        schemaOutdated: true,
      );
    } catch (err) {
      final failures = state.consecutiveFailures + 1;
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = state.copyWith(
        phase: SyncPhase.error,
        pendingCount: pending,
        lastError: err.toString(),
        consecutiveFailures: failures,
        schemaOutdated: false,
      );
      if (failures <= 4) {
        final delaySec = math.min(60, 1 << failures);
        _backoffTimer?.cancel();
        _backoffTimer = Timer(Duration(seconds: delaySec), () {
          unawaited(syncNow(isRetry: true));
        });
      }
    } finally {
      _isRunning = false;
    }
  }
}

class _NoopRemoteGateway implements RemoteSyncGateway {
  @override
  Future<int?> fetchServerSchemaVersion() async => null;

  @override
  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  }) async =>
      const {
        'applied': <Map<String, dynamic>>[],
        'rejected': <Map<String, dynamic>>[],
        'conflicts': <Map<String, dynamic>>[],
      };

  @override
  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
  }) async =>
      const {
        'rows': <String, dynamic>{},
        'has_more': <String, dynamic>{},
        'next_cursors': <String, dynamic>{},
      };
}

final syncRemoteGatewayOverrideProvider =
    Provider<RemoteSyncGateway?>((ref) => null);

final syncControllerProvider =
    NotifierProvider<SyncController, SyncStatusState>(SyncController.new);

`

---

## lib/features/analytics/analytics_screen.dart
- **Path:** lib/features/analytics/analytics_screen.dart

`dart
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/waste_reason_helper.dart';
import '../../data/repositories/analytics_repository.dart';
import '../../l10n/app_localizations.dart';
import '../today/today_providers.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  AnalyticsPeriodType _periodType = AnalyticsPeriodType.week;
  String? _anchorDate;
  String? _customStart;
  String? _customEnd;

  (String start, String end) _resolveBounds({
    required String todayDate,
    required int weekStartDay,
  }) {
    final anchor = _anchorDate ?? todayDate;
    return switch (_periodType) {
      AnalyticsPeriodType.today => (anchor, anchor),
      AnalyticsPeriodType.week => AnalyticsRepository.computeWeekBounds(
          anchorDate: anchor,
          weekStartDay: weekStartDay,
        ),
      AnalyticsPeriodType.month =>
        AnalyticsRepository.computeMonthBounds(anchor),
      AnalyticsPeriodType.custom => (
          _customStart ?? LogicalDate.addDays(todayDate, -6),
          _customEnd ?? todayDate,
        ),
    };
  }

  void _shiftPeriod(int direction, String todayDate) {
    final anchor = _anchorDate ?? todayDate;
    setState(() {
      switch (_periodType) {
        case AnalyticsPeriodType.today:
          _anchorDate = LogicalDate.addDays(anchor, direction);
        case AnalyticsPeriodType.week:
          _anchorDate = LogicalDate.addDays(anchor, direction * 7);
        case AnalyticsPeriodType.month:
          _anchorDate = AnalyticsRepository.shiftMonth(anchor, direction);
        case AnalyticsPeriodType.custom:
          break;
      }
    });
  }

  Future<void> _pickCustomRange(String todayDate) async {
    final initialStartUtc = LogicalDate.parseYmdUtc(
      _customStart ?? LogicalDate.addDays(todayDate, -6),
    );
    final initialEndUtc = LogicalDate.parseYmdUtc(_customEnd ?? todayDate);
    final initialStart = DateTime(
      initialStartUtc.year,
      initialStartUtc.month,
      initialStartUtc.day,
    );
    final initialEnd = DateTime(
      initialEndUtc.year,
      initialEndUtc.month,
      initialEndUtc.day,
    );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _periodType = AnalyticsPeriodType.custom;
      _customStart = LogicalDate.formatYmd(picked.start);
      _customEnd = LogicalDate.formatYmd(picked.end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final todayAsync = ref.watch(logicalTodayProvider);
    final settingsAsync = ref.watch(userSettingsStreamProvider);

    return todayAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (todayDate) {
        final weekStartDay = settingsAsync.value?.weekStartDay ?? 6;
        final (startDate, endDate) = _resolveBounds(
          todayDate: todayDate,
          weekStartDay: weekStartDay,
        );
        final analyticsAsync = ref.watch(
          periodAnalyticsProvider((
            startDate: startDate,
            endDate: endDate,
            todayDate: todayDate,
          )),
        );
        final heatmapPoints =
            ref.watch(yearlyHeatmapProvider(todayDate)).value ??
                const <String, AnalyticsDayPoint>{};
        final data = analyticsAsync.value;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: EdgeInsets.all(tokens.pagePadding),
              children: [
                // Period Selector & Navigation
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(tokens.cardPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<AnalyticsPeriodType>(
                          showSelectedIcon: false,
                          segments: [
                                ButtonSegment(
                                  value: AnalyticsPeriodType.today,
                                  label: Text(l10n.analyticsPeriodToday),
                                ),
                                ButtonSegment(
                                  value: AnalyticsPeriodType.week,
                                  label: Text(l10n.analyticsPeriodWeek),
                                ),
                                ButtonSegment(
                                  value: AnalyticsPeriodType.month,
                                  label: Text(l10n.analyticsPeriodMonth),
                                ),
                                ButtonSegment(
                                  value: AnalyticsPeriodType.custom,
                                  label: Text(l10n.analyticsPeriodCustom),
                                ),
                              ],
                              selected: {_periodType},
                              onSelectionChanged: (sel) {
                                final next = sel.first;
                                if (next == AnalyticsPeriodType.custom) {
                                  _pickCustomRange(todayDate);
                                } else {
                                  setState(() {
                                    _periodType = next;
                                    _anchorDate ??= todayDate;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (_periodType != AnalyticsPeriodType.custom)
                                  IconButton(
                                    onPressed: () =>
                                        _shiftPeriod(-1, todayDate),
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Icon(
                                      Directionality.of(context) ==
                                              TextDirection.rtl
                                          ? Icons.chevron_right_rounded
                                          : Icons.chevron_left_rounded,
                                    ),
                                  ),
                                Expanded(
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      startDate == endDate
                                          ? startDate
                                          : '$startDate → $endDate',
                                      textAlign: TextAlign.center,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_periodType != AnalyticsPeriodType.custom)
                                  IconButton(
                                    onPressed: () => _shiftPeriod(1, todayDate),
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Icon(
                                      Directionality.of(context) ==
                                              TextDirection.rtl
                                          ? Icons.chevron_left_rounded
                                          : Icons.chevron_right_rounded,
                                    ),
                                  )
                                else
                                  IconButton(
                                    tooltip: l10n.analyticsSelectRangeTooltip,
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    onPressed: () =>
                                        _pickCustomRange(todayDate),
                                    icon: const Icon(Icons.date_range_rounded),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.itemSpacing),

                    if (analyticsAsync.hasError && data == null)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Text(
                            analyticsAsync.error.toString(),
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      )
                    else if (data == null)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else ...[
                      // KPI Summary Responsive Grid
                      // Grouped Summary KPIs & Empty Period State
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsFocusSummaryGroup,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.totalTasks == 0 &&
                                  data.totalFocusMinutes == 0 &&
                                  data.totalWastedMinutes == 0 &&
                                  data.avgProductivity == null &&
                                  data.avgAntiWaste == null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    l10n.analyticsEmptyOverview,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final columns =
                                        constraints.maxWidth < 600 ? 2 : 3;
                                    final cardWidth = (constraints.maxWidth -
                                            tokens.itemSpacing * (columns - 1)) /
                                        columns;
                                    final kpis = [
                                      _KpiCard(
                                        title:
                                            l10n.analyticsCumulativeCompletion,
                                        value: '${data.cumulativePercent}%',
                                        subtitle: l10n.todayTasksSummary(
                                          data.completedTasks,
                                          data.totalTasks,
                                        ),
                                        color: theme.colorScheme.primary,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsAvgProductivity,
                                        value: data.avgProductivity == null
                                            ? '—'
                                            : '${data.avgProductivity!.toStringAsFixed(1)} / 10',
                                        subtitle: l10n.analyticsOffDaysExcluded(
                                          data.offDaysCount,
                                        ),
                                        color: theme.colorScheme.secondary,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsAvgAntiWaste,
                                        value: data.avgAntiWaste == null
                                            ? '—'
                                            : '${data.avgAntiWaste!.toStringAsFixed(1)} / 10',
                                        subtitle:
                                            l10n.analyticsPeriodWasteSummary(
                                          data.totalWastedMinutes,
                                        ),
                                        color: tokens.successColor,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsTotalFocusHours,
                                        value: _formatHoursMinutes(
                                          l10n,
                                          data.totalFocusMinutes,
                                        ),
                                        subtitle:
                                            l10n.analyticsCompletedPomodoros(
                                          data.completedPomodoros,
                                        ),
                                        color: theme.colorScheme.primary,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsNetFocusRatio,
                                        value: '${data.netFocusPercent}%',
                                        subtitle:
                                            '${l10n.analyticsMinutesUnit(data.totalFocusMinutes)} / ${l10n.analyticsMinutesUnit(data.totalFocusMinutes + data.totalWastedMinutes)}',
                                        color: tokens.successColor,
                                      ),
                                    ];
                                    return Wrap(
                                      spacing: tokens.itemSpacing,
                                      runSpacing: tokens.itemSpacing,
                                      children: [
                                        for (final card in kpis)
                                          SizedBox(
                                            width: cardWidth,
                                            child: card,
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

                      // Project Time Distribution (Donut Chart)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsProjectDonutTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.projectBreakdown.isEmpty)
                                Text(
                                  l10n.analyticsNoFocusData,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                _ProjectDonutSection(
                                  breakdown: data.projectBreakdown,
                                  totalMinutes: data.totalFocusMinutes,
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Unified Gantt Timeline (Focus merged + Time Waste union)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsGanttTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.ganttDays.isEmpty)
                                Text(
                                  l10n.analyticsGanttEmpty,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else ...[
                                _UnifiedGanttSection(
                                  days: data.ganttDays,
                                  formatUnion: (m) =>
                                      _formatHoursMinutes(l10n, m),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 6,
                                  children: [
                                    _LegendItem(
                                      color: theme.colorScheme.primary,
                                      label: l10n.analyticsGanttFocusLegend,
                                    ),
                                    _LegendItem(
                                      color: tokens.warningAmberColor,
                                      label: l10n.analyticsGanttWasteLegend,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Estimation Accuracy per Project
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsEstimationTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.estimationAccuracy.isEmpty)
                                Text(
                                  l10n.analyticsEstimationEmpty,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                _EstimationAccuracySection(
                                  items: data.estimationAccuracy,
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Daily Completion Bar Chart
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsDailyChartTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              SizedBox(
                                height: 174,
                                child: _CompletionBarChart(
                                  points: data.dayPoints,
                                  barColor: theme.colorScheme.primary,
                                  offDayColor: tokens.warningAmberColor
                                      .withValues(alpha: 0.45),
                                  trackColor: tokens.subtleSurface,
                                  labelStyle: theme.textTheme.labelSmall
                                      ?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 16,
                                runSpacing: 6,
                                children: [
                                  _LegendItem(
                                    color: theme.colorScheme.primary,
                                    label: l10n.analyticsLegendCompleted,
                                  ),
                                  _LegendItem(
                                    color: tokens.warningAmberColor
                                        .withValues(alpha: 0.5),
                                    label: l10n.analyticsLegendOffDay,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Time Thieves & Peak Distraction Hour
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsWasteSectionTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing * 0.75),
                              if (data.peakDistractionHour != null)
                                Container(
                                  padding: EdgeInsets.all(
                                    tokens.cardPadding * 0.85,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.warningAmberColor
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(
                                      tokens.chipRadius,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.access_time_filled_rounded,
                                        color: tokens.warningAmberColor,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          '${l10n.analyticsPeakHourTitle}: ${l10n.analyticsPeakHourValue(_formatHour(context, data.peakDistractionHour!.hour), data.peakDistractionHour!.totalMinutes)}',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 10),
                              if (data.topWasteReasons.isEmpty)
                                Text(
                                  l10n.analyticsNoWasteData,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                for (final item in data.topWasteReasons)
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            WasteReasonHelper.localizedLabel(
                                              l10n,
                                              item.reason,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          l10n.analyticsMinutesUnit(
                                            item.totalMinutes,
                                          ),
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: tokens.warningAmberColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Yearly Productivity Heatmap (26 weeks)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsYearlyHeatmapTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              _YearlyHeatmap(
                                todayDate: todayDate,
                                pointsByDate: heatmapPoints,
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 12,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.analyticsHeatmapLegendLow,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  for (final c in _heatmapScaleColors(
                                    tokens,
                                    theme.colorScheme.error,
                                  ))
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: c,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  Text(
                                    l10n.analyticsHeatmapLegendHigh,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _LegendItem(
                                    color: tokens.warningAmberColor
                                        .withValues(alpha: 0.35),
                                    label: l10n.analyticsLegendOffDay,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
      },
    );
  }

  List<Color> _heatmapScaleColors(AppDesignTokens tokens, Color errorColor) => [
        errorColor.withValues(alpha: 0.7),
        tokens.warningAmberColor.withValues(alpha: 0.8),
        tokens.successColor.withValues(alpha: 0.65),
        tokens.successColor,
      ];

  String _formatHour(BuildContext context, int hour) {
    final dt = DateTime(2026, 1, 1, hour);
    final locale = Localizations.localeOf(context).languageCode;
    return DateFormat.j(locale).format(dt);
  }

  String _formatHoursMinutes(AppLocalizations l10n, int totalMinutes) {
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (h == 0) return l10n.analyticsMinutesUnit(m);
    return l10n.analyticsHoursMinutesUnit(h, m);
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CompletionBarChart extends StatelessWidget {
  const _CompletionBarChart({
    required this.points,
    required this.barColor,
    required this.offDayColor,
    required this.trackColor,
    required this.labelStyle,
  });

  final List<AnalyticsDayPoint> points;
  final Color barColor;
  final Color offDayColor;
  final Color trackColor;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final step = points.length > 14 ? (points.length / 7).ceil() : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomPaint(
            painter: _CompletionBarPainter(
              points: points,
              barColor: barColor,
              offDayColor: offDayColor,
              trackColor: trackColor,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        if (points.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < points.length; i++)
                Expanded(
                  child: Text(
                    i % step == 0 || i == points.length - 1
                        ? points[i].date.substring(8)
                        : '',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: labelStyle,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CompletionBarPainter extends CustomPainter {
  const _CompletionBarPainter({
    required this.points,
    required this.barColor,
    required this.offDayColor,
    required this.trackColor,
  });

  final List<AnalyticsDayPoint> points;
  final Color barColor;
  final Color offDayColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final count = points.length;
    final slotWidth = size.width / count;
    final barWidth = (slotWidth * 0.65).clamp(4.0, 28.0);

    final trackPaint = Paint()..color = trackColor;
    final activePaint = Paint()..color = barColor;
    final offPaint = Paint()..color = offDayColor;
    final hatchPaint = Paint()
      ..color = offDayColor.withValues(alpha: 0.9)
      ..strokeWidth = 1.5;

    for (var i = 0; i < count; i++) {
      final p = points[i];
      final x = i * slotWidth + (slotWidth - barWidth) / 2;
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 0, barWidth, size.height),
        const Radius.circular(4),
      );
      canvas.drawRRect(trackRect, trackPaint);

      if (p.isOffDay) {
        final markerHeight = 14.0.clamp(0.0, size.height);
        final rect = Rect.fromLTWH(
          x,
          size.height - markerHeight,
          barWidth,
          markerHeight,
        );
        final markerRRect =
            RRect.fromRectAndRadius(rect, const Radius.circular(4));
        canvas.drawRRect(markerRRect, offPaint);
        canvas.save();
        canvas.clipRRect(markerRRect);
        for (var dx = -markerHeight; dx < barWidth + markerHeight; dx += 5) {
          canvas.drawLine(
            Offset(x + dx, size.height),
            Offset(x + dx + markerHeight, size.height - markerHeight),
            hatchPaint,
          );
        }
        canvas.restore();
        continue;
      }

      final ratio = p.completionRatio.clamp(0.0, 1.0);
      if (ratio > 0) {
        final h = size.height * ratio;
        final barRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barWidth, h),
          const Radius.circular(4),
        );
        canvas.drawRRect(barRect, activePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CompletionBarPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.barColor != barColor ||
      oldDelegate.offDayColor != offDayColor ||
      oldDelegate.trackColor != trackColor;
}

class _YearlyHeatmap extends StatefulWidget {
  const _YearlyHeatmap({
    required this.todayDate,
    required this.pointsByDate,
  });

  final String todayDate;
  final Map<String, AnalyticsDayPoint> pointsByDate;

  @override
  State<_YearlyHeatmap> createState() => _YearlyHeatmapState();
}

class _YearlyHeatmapState extends State<_YearlyHeatmap> {
  static const double _cellSize = 14.0;
  static const double _cellGap = 4.0;
  static const int _weeks = 26;
  static const int _daysPerWeek = 7;

  String? _selectedInfo;

  void _handleTap(Offset localPosition, String startDate) {
    const pitch = _cellSize + _cellGap;
    final week = (localPosition.dx / pitch).floor();
    final day = (localPosition.dy / pitch).floor();
    if (week < 0 || week >= _weeks || day < 0 || day >= _daysPerWeek) return;
    final date = LogicalDate.addDays(startDate, week * _daysPerWeek + day);
    final point = widget.pointsByDate[date];
    setState(() {
      _selectedInfo = point == null
          ? date
          : '$date · ${point.completedTasks}/${point.totalTasks}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final startDate = LogicalDate.addDays(widget.todayDate, -181);
    const totalWidth = _weeks * (_cellSize + _cellGap) - _cellGap;
    const totalHeight = _daysPerWeek * (_cellSize + _cellGap) - _cellGap;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => _handleTap(details.localPosition, startDate),
            child: RepaintBoundary(
              child: CustomPaint(
                size: const Size(totalWidth, totalHeight),
                painter: _YearlyHeatmapPainter(
                  startDate: startDate,
                  pointsByDate: widget.pointsByDate,
                  tokens: tokens,
                  errorColor: theme.colorScheme.error,
                ),
              ),
            ),
          ),
        ),
        if (_selectedInfo != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: tokens.subtleSurface,
              borderRadius: BorderRadius.circular(tokens.chipRadius),
              border: Border.all(color: tokens.borderColor),
            ),
            child: Text(
              _selectedInfo!,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _YearlyHeatmapPainter extends CustomPainter {
  const _YearlyHeatmapPainter({
    required this.startDate,
    required this.pointsByDate,
    required this.tokens,
    required this.errorColor,
  });

  final String startDate;
  final Map<String, AnalyticsDayPoint> pointsByDate;
  final AppDesignTokens tokens;
  final Color errorColor;

  static const double _cellSize = 14.0;
  static const double _cellGap = 4.0;
  static const int _weeks = 26;
  static const int _daysPerWeek = 7;

  @override
  void paint(Canvas canvas, Size size) {
    const pitch = _cellSize + _cellGap;
    final paint = Paint()..style = PaintingStyle.fill;
    final radius = const Radius.circular(3);

    for (var week = 0; week < _weeks; week++) {
      for (var day = 0; day < _daysPerWeek; day++) {
        final offset = week * _daysPerWeek + day;
        final date = LogicalDate.addDays(startDate, offset);
        final point = pointsByDate[date];
        paint.color = _cellColor(point);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(week * pitch, day * pitch, _cellSize, _cellSize),
          radius,
        );
        canvas.drawRRect(rect, paint);
      }
    }
  }

  Color _cellColor(AnalyticsDayPoint? point) {
    if (point == null) return tokens.subtleSurface;
    if (point.isOffDay) return tokens.warningAmberColor.withValues(alpha: 0.35);
    if (point.totalTasks == 0) return tokens.subtleSurface;
    final ratio = point.completionRatio;
    if (ratio < 0.35) return errorColor.withValues(alpha: 0.7);
    if (ratio < 0.70) return tokens.warningAmberColor.withValues(alpha: 0.8);
    if (ratio < 0.95) return tokens.successColor.withValues(alpha: 0.65);
    return tokens.successColor;
  }

  @override
  bool shouldRepaint(covariant _YearlyHeatmapPainter oldDelegate) =>
      oldDelegate.startDate != startDate ||
      oldDelegate.pointsByDate != pointsByDate ||
      oldDelegate.errorColor != errorColor ||
      oldDelegate.tokens != tokens;
}

class _ProjectDonutSection extends StatelessWidget {
  const _ProjectDonutSection({
    required this.breakdown,
    required this.totalMinutes,
  });

  final List<ProjectFocusBreakdown> breakdown;
  final int totalMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        final donut = SizedBox(
          width: 156,
          height: 156,
          child: CustomPaint(
            painter: _DonutChartPainter(
              slices: breakdown,
              trackColor: tokens.subtleSurface,
            ),
            child: Center(
              child: Text(
                l10n.analyticsMinutesUnit(totalMinutes),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        );

        final legend = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in breakdown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ProjectVisuals.parseColor(item.colorHex),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.projectName ?? l10n.analyticsUnassignedProject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${l10n.analyticsMinutesUnit(item.focusMinutes)} (${(item.ratio * 100).round()}%)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );

        if (isNarrow) {
          return Column(
            children: [
              donut,
              const SizedBox(height: 16),
              legend,
            ],
          );
        }

        return Row(
          children: [
            donut,
            const SizedBox(width: 24),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({
    required this.slices,
    required this.trackColor,
  });

  final List<ProjectFocusBreakdown> slices;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 22.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    var startAngle = -math.pi / 2;
    for (final slice in slices) {
      final sweep = 2 * math.pi * slice.ratio.clamp(0.0, 1.0);
      if (sweep <= 0) continue;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = ProjectVisuals.parseColor(slice.colorHex)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.trackColor != trackColor;
}


class _UnifiedGanttSection extends StatelessWidget {
  const _UnifiedGanttSection({
    required this.days,
    required this.formatUnion,
  });

  final List<GanttDaySummary> days;
  final String Function(int minutes) formatUnion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final visible = days.length <= 7 ? days : days.sublist(days.length - 7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 86, end: 58),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final lbl in const ['00:00', '06:00', '12:00', '18:00', '24:00'])
                  Text(
                    lbl,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        for (final day in visible) ...[
          Row(
            children: [
              SizedBox(
                width: 82,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    day.date.length >= 5 ? day.date.substring(5) : day.date,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SizedBox(
                  height: 18,
                  child: CustomPaint(
                    painter: _GanttDayPainter(
                      day: day,
                      trackColor: tokens.subtleSurface,
                      focusColor: theme.colorScheme.primary,
                      wasteColor: tokens.warningAmberColor,
                      borderColor: tokens.borderColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 56,
                child: Text(
                  formatUnion(day.unionMinutes),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _GanttDayPainter extends CustomPainter {
  const _GanttDayPainter({
    required this.day,
    required this.trackColor,
    required this.focusColor,
    required this.wasteColor,
    required this.borderColor,
  });

  final GanttDaySummary day;
  final Color trackColor;
  final Color focusColor;
  final Color wasteColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgRRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );
    canvas.drawRRect(bgRRect, Paint()..color = trackColor);
    canvas.drawRRect(
      bgRRect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    void paintBlocks(List<GanttBlock> blocks, Color color, double top, double h) {
      final paint = Paint()..color = color;
      for (final b in blocks) {
        final left = (b.startMinuteOfDay / 1440.0) * size.width;
        final rawW = ((b.endMinuteOfDay - b.startMinuteOfDay) / 1440.0) * size.width;
        final width = math.max(3.0, rawW).clamp(0.0, size.width - left);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, top, width, h),
            const Radius.circular(3),
          ),
          paint,
        );
      }
    }

    paintBlocks(day.focusBlocks, focusColor, 2, size.height - 4);
    paintBlocks(day.wasteBlocks, wasteColor.withValues(alpha: 0.85), 5, size.height - 10);
  }

  @override
  bool shouldRepaint(covariant _GanttDayPainter oldDelegate) =>
      oldDelegate.day != day ||
      oldDelegate.focusColor != focusColor ||
      oldDelegate.wasteColor != wasteColor;
}

class _EstimationAccuracySection extends StatelessWidget {
  const _EstimationAccuracySection({required this.items});

  final List<ProjectEstimationAccuracy> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Builder(
            builder: (context) {
              final item = items[i];
              final dotColor = ProjectVisuals.parseColor(item.colorHex);
              final ratio = (item.accuracyPercent / 100.0).clamp(0.0, 1.0);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.projectName ?? l10n.todayNoProject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${item.accuracyPercent}%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: item.accuracyPercent >= 75
                                ? tokens.successColor
                                : tokens.warningAmberColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4),
                    color: dotColor,
                    backgroundColor: tokens.subtleSurface,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.analyticsEstimationDetail(
                      item.estimatedMinutes,
                      item.actualFocusMinutes,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
          if (i < items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

`

---

## lib/features/auth/auth_dialog.dart
- **Path:** lib/features/auth/auth_dialog.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';

Future<bool> showAuthDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => const _AuthDialog(),
  );
  return result ?? false;
}

class _AuthDialog extends ConsumerStatefulWidget {
  const _AuthDialog();

  @override
  ConsumerState<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends ConsumerState<_AuthDialog> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.length < 6) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      final auth = ref.read(authControllerProvider.notifier);
      if (_isSignUp) {
        final signedIn = await auth.signUpWithEmail(
          email: email,
          password: password,
        );
        if (!mounted) return;
        if (signedIn) {
          await ref.read(syncControllerProvider.notifier).syncNow();
          if (mounted) Navigator.of(context).pop(true);
        } else {
          setState(() {
            _isSubmitting = false;
            _errorText = l10n.authCheckEmailConfirmation;
          });
        }
      } else {
        await auth.signInWithEmail(email: email, password: password);
        if (!mounted) return;
        await ref.read(syncControllerProvider.notifier).syncNow();
        if (mounted) Navigator.of(context).pop(true);
      }
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = err.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(_isSignUp ? l10n.authSignUpTitle : l10n.authSignInTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l10n.authEmailLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(labelText: l10n.authPasswordLabel),
                onSubmitted: (_) => _isSubmitting ? null : _submit(),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() {
                          _isSignUp = !_isSignUp;
                          _errorText = null;
                        }),
                child: Text(
                  _isSignUp ? l10n.authSwitchToSignIn : l10n.authSwitchToSignUp,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  _isSignUp ? l10n.authSignUpButton : l10n.authSignInButton,
                ),
        ),
      ],
    );
  }
}

`

---

## lib/features/auth/onboarding_screen.dart
- **Path:** lib/features/auth/onboarding_screen.dart

`dart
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

`

---

## lib/features/challenges/challenge_detail_screen.dart
- **Path:** lib/features/challenges/challenge_detail_screen.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/challenges_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import 'challenges_providers.dart';

class ChallengeDetailScreen extends ConsumerStatefulWidget {
  const ChallengeDetailScreen({
    super.key,
    required this.challengeId,
    required this.todayDate,
  });

  final String challengeId;
  final String todayDate;

  @override
  ConsumerState<ChallengeDetailScreen> createState() =>
      _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends ConsumerState<ChallengeDetailScreen> {
  double _score = 8;
  final _reasonController = TextEditingController();
  bool _initializedFromExisting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final detailAsync = ref.watch(
      challengeDetailProvider((
        challengeId: widget.challengeId,
        todayDate: widget.todayDate,
      )),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(detailAsync.value?.challenge.title ?? l10n.navChallenges),
        actions: [
          IconButton(
            tooltip: l10n.todayDeleteTaskTooltip,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              await ref
                  .read(challengesRepositoryProvider)
                  .softDeleteChallenge(widget.challengeId);
              ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(SnackBar(content: Text(l10n.challengesDeleted)));
            },
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (detail) {
          if (detail == null) {
            return const SizedBox.shrink();
          }
          final challenge = detail.challenge;
          final todayLog = detail.logs
              .where((l) => l.date == widget.todayDate)
              .firstOrNull;
          if (!_initializedFromExisting && todayLog != null) {
            _initializedFromExisting = true;
            _score = todayLog.score.toDouble();
            _reasonController.text = todayLog.lowScoreReason ?? '';
          }

          final avgText = detail.averageScore == null
              ? '—'
              : detail.averageScore!.toStringAsFixed(1);
          final isBelowThreshold = _score.round() < challenge.streakThreshold;
          final suggestedScore = ref
              .watch(challengeSuggestedScoreProvider(widget.todayDate))
              .value;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: EdgeInsets.all(tokens.pagePadding),
                children: [
                  // Summary Header + Extend Action
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${challenge.startDate} → ${challenge.endDate}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final extendedEnd = LogicalDate.addDays(
                                    challenge.endDate,
                                    7,
                                  );
                                  await ref
                                      .read(challengesRepositoryProvider)
                                      .extendChallenge(
                                        challengeId: challenge.id,
                                        newEndDate: extendedEnd,
                                      );
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context)
                                    ..clearSnackBars()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.challengesExtendedSnackbar,
                                        ),
                                      ),
                                    );
                                },
                                icon: const Icon(Icons.date_range_rounded,
                                    size: 18),
                                label: Text(l10n.challengesExtendButton),
                              ),
                            ],
                          ),
                          SizedBox(height: tokens.itemSpacing),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar: Icon(
                                  Icons.local_fire_department_rounded,
                                  color: tokens.streakColor,
                                ),
                                label: Text(
                                  l10n.todayStreakLabel(detail.currentStreak),
                                ),
                              ),
                              Chip(
                                avatar: Icon(
                                  Icons.insights_rounded,
                                  color: theme.colorScheme.primary,
                                ),
                                label: Text(
                                  l10n.challengesAverageLabel(avgText),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  '${l10n.challengesThresholdLabel}: ${challenge.streakThreshold}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.itemSpacing),

                  // Rate Today Card
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.challengesRateTodayTitle(widget.todayDate),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${_score.round()} / 10',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          if (suggestedScore != null) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.subtleSurface,
                                borderRadius: BorderRadius.circular(
                                  tokens.chipRadius,
                                ),
                                border: Border.all(color: tokens.borderColor),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 18,
                                    color: theme.colorScheme.secondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.challengesSuggestedScoreLabel(
                                        suggestedScore,
                                      ),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _score = suggestedScore.toDouble(),
                                    ),
                                    child: Text(l10n.challengesApplySuggestion),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Slider(
                            value: _score,
                            min: 0,
                            max: 10,
                            divisions: 10,
                            label: '${_score.round()}',
                            onChanged: (v) => setState(() => _score = v),
                          ),
                          if (isBelowThreshold) ...[
                            TextField(
                              controller: _reasonController,
                              decoration: InputDecoration(
                                hintText: l10n.challengesLowScoreReasonHint,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    tokens.chipRadius,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          FilledButton(
                            onPressed: () async {
                              await ref
                                  .read(challengesRepositoryProvider)
                                  .logChallengeDay(
                                    challengeId: challenge.id,
                                    date: widget.todayDate,
                                    score: _score.round(),
                                    lowScoreReason: isBelowThreshold
                                        ? _reasonController.text
                                        : null,
                                  );
                              ref
                                  .read(syncControllerProvider.notifier)
                                  .scheduleInactivitySync();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..clearSnackBars()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.challengesRatingSaved),
                                  ),
                                );
                            },
                            child: Text(l10n.challengesSaveRatingButton),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.itemSpacing),

                  // Challenge Color Heatmap (Moderate Coral -> Amber -> Emerald)
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.challengesHeatmapTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: tokens.itemSpacing),
                          _ChallengeHeatmapGrid(
                            startDate: challenge.startDate,
                            endDate: challenge.endDate,
                            logs: detail.logs,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.itemSpacing),

                  // Trend Line Chart
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.challengesChartTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: tokens.itemSpacing),
                          SizedBox(
                            height: 160,
                            child: _ScoreTrendChart(
                              logs: detail.logs,
                              threshold: challenge.streakThreshold,
                              lineColor: theme.colorScheme.primary,
                              gridColor: tokens.borderColor,
                              thresholdColor: tokens.warningAmberColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChallengeHeatmapGrid extends StatefulWidget {
  const _ChallengeHeatmapGrid({
    required this.startDate,
    required this.endDate,
    required this.logs,
  });

  final String startDate;
  final String endDate;
  final List<ChallengeLog> logs;

  @override
  State<_ChallengeHeatmapGrid> createState() => _ChallengeHeatmapGridState();
}

class _ChallengeHeatmapGridState extends State<_ChallengeHeatmapGrid> {
  static const double _cellSize = 24.0;
  static const double _cellGap = 6.0;

  String? _selectedInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final totalDays =
        (LogicalDate.daysBetween(widget.startDate, widget.endDate) + 1)
            .clamp(1, 365);
    final scoreByDate = {for (final l in widget.logs) l.date: l.score};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const pitch = _cellSize + _cellGap;
            final columns =
                ((constraints.maxWidth + _cellGap) / pitch).floor().clamp(1, 30);
            final rows = (totalDays / columns).ceil();
            final canvasHeight = rows * pitch - _cellGap;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final col = (details.localPosition.dx / pitch).floor();
                final row = (details.localPosition.dy / pitch).floor();
                if (col < 0 || col >= columns || row < 0 || row >= rows) {
                  return;
                }
                final index = row * columns + col;
                if (index >= totalDays) return;
                final date = LogicalDate.addDays(widget.startDate, index);
                final score = scoreByDate[date];
                setState(() {
                  _selectedInfo =
                      score == null ? date : '$date · $score/10';
                });
              },
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size(constraints.maxWidth, canvasHeight),
                  painter: _ChallengeHeatmapPainter(
                    startDate: widget.startDate,
                    totalDays: totalDays,
                    columns: columns,
                    scoreByDate: scoreByDate,
                    tokens: tokens,
                    errorColor: theme.colorScheme.error,
                    labelStyle: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (_selectedInfo != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.subtleSurface,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                border: Border.all(color: tokens.borderColor),
              ),
              child: Text(
                _selectedInfo!,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.analyticsHeatmapLegendLow,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            for (final c in _legendColors(tokens, theme.colorScheme.error))
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: c,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            Text(
              l10n.analyticsHeatmapLegendHigh,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Color> _legendColors(AppDesignTokens tokens, Color errorColor) => [
        errorColor.withValues(alpha: 0.72),
        tokens.warningAmberColor.withValues(alpha: 0.85),
        tokens.successColor.withValues(alpha: 0.65),
        tokens.successColor,
      ];
}

class _ChallengeHeatmapPainter extends CustomPainter {
  const _ChallengeHeatmapPainter({
    required this.startDate,
    required this.totalDays,
    required this.columns,
    required this.scoreByDate,
    required this.tokens,
    required this.errorColor,
    required this.labelStyle,
  });

  final String startDate;
  final int totalDays;
  final int columns;
  final Map<String, int> scoreByDate;
  final AppDesignTokens tokens;
  final Color errorColor;
  final TextStyle? labelStyle;

  static const double _cellSize = 24.0;
  static const double _cellGap = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    const pitch = _cellSize + _cellGap;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tokens.borderColor.withValues(alpha: 0.6);
    final radius = const Radius.circular(5);

    for (var i = 0; i < totalDays; i++) {
      final col = i % columns;
      final row = i ~/ columns;
      final x = col * pitch;
      final y = row * pitch;
      final date = LogicalDate.addDays(startDate, i);
      final score = scoreByDate[date];

      fillPaint.color = _heatmapColor(score);
      final rect = Rect.fromLTWH(x, y, _cellSize, _cellSize);
      final rrect = RRect.fromRectAndRadius(rect, radius);
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, borderPaint);

      if (score != null) {
        final tp = TextPainter(
          text: TextSpan(text: '$score', style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(x + (_cellSize - tp.width) / 2, y + (_cellSize - tp.height) / 2),
        );
      }
    }
  }

  Color _heatmapColor(int? score) {
    if (score == null) return tokens.subtleSurface;
    if (score <= 3) return errorColor.withValues(alpha: 0.72);
    if (score <= 6) return tokens.warningAmberColor.withValues(alpha: 0.85);
    if (score <= 8) return tokens.successColor.withValues(alpha: 0.65);
    return tokens.successColor;
  }

  @override
  bool shouldRepaint(covariant _ChallengeHeatmapPainter oldDelegate) =>
      oldDelegate.startDate != startDate ||
      oldDelegate.totalDays != totalDays ||
      oldDelegate.columns != columns ||
      oldDelegate.scoreByDate != scoreByDate ||
      oldDelegate.tokens != tokens;
}

class _ScoreTrendChart extends StatelessWidget {
  const _ScoreTrendChart({
    required this.logs,
    required this.threshold,
    required this.lineColor,
    required this.gridColor,
    required this.thresholdColor,
  });

  final List<ChallengeLog> logs;
  final int threshold;
  final Color lineColor;
  final Color gridColor;
  final Color thresholdColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScoreTrendPainter(
        logs: logs,
        threshold: threshold,
        lineColor: lineColor,
        gridColor: gridColor,
        thresholdColor: thresholdColor,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ScoreTrendPainter extends CustomPainter {
  const _ScoreTrendPainter({
    required this.logs,
    required this.threshold,
    required this.lineColor,
    required this.gridColor,
    required this.thresholdColor,
  });

  final List<ChallengeLog> logs;
  final int threshold;
  final Color lineColor;
  final Color gridColor;
  final Color thresholdColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    // Horizontal grid lines (0, 5, 10)
    for (final ratio in [0.0, 0.5, 1.0]) {
      final y = size.height - ratio * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Threshold line
    final thresholdY = size.height - (threshold / 10.0) * size.height;
    final thresholdPaint = Paint()
      ..color = thresholdColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, thresholdY),
      Offset(size.width, thresholdY),
      thresholdPaint,
    );

    if (logs.isEmpty) return;

    final path = Path();
    final dotPaint = Paint()..color = lineColor;
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < logs.length; i++) {
      final x = logs.length == 1
          ? size.width / 2
          : (i / (logs.length - 1)) * size.width;
      final y = size.height - (logs[i].score / 10.0) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }

    if (logs.length > 1) {
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScoreTrendPainter oldDelegate) =>
      oldDelegate.logs != logs ||
      oldDelegate.threshold != threshold ||
      oldDelegate.lineColor != lineColor;
}

`

---

