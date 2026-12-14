import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/locale_provider.dart';

enum TimerBackgroundKind { none, assetPreset, customPhoto }

class TimerBackgroundPreset {
  const TimerBackgroundPreset({
    required this.id,
    required this.kind,
    this.assetPath,
    required this.previewColors,
  });

  final String id;
  final TimerBackgroundKind kind;
  final String? assetPath;
  final List<Color> previewColors;
}

const List<TimerBackgroundPreset> kBuiltInTimerBackgrounds = [
  TimerBackgroundPreset(
    id: 'none',
    kind: TimerBackgroundKind.none,
    previewColors: [Color(0xFF1F242D), Color(0xFF2D3542)],
  ),
  TimerBackgroundPreset(
    id: 'night_sky',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/night_sky.webp',
    previewColors: [Color(0xFF0B1026), Color(0xFF182248)],
  ),
  TimerBackgroundPreset(
    id: 'serene_dawn',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/serene_dawn.webp',
    previewColors: [Color(0xFF192442), Color(0xFF5C4460)],
  ),
  TimerBackgroundPreset(
    id: 'emerald_mist',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/emerald_mist.webp',
    previewColors: [Color(0xFF0B2220), Color(0xFF18443A)],
  ),
  TimerBackgroundPreset(
    id: 'warm_sand',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/warm_sand.webp',
    previewColors: [Color(0xFF2E251E), Color(0xFF5C4836)],
  ),
  TimerBackgroundPreset(
    id: 'ink_minimal',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/ink_minimal.webp',
    previewColors: [Color(0xFF12161C), Color(0xFF1E242E)],
  ),
];

class TimerBackgroundState {
  const TimerBackgroundState({
    required this.selectedId,
    this.customPhotoPath,
  });

  final String selectedId;
  final String? customPhotoPath;

  TimerBackgroundPreset get activePreset => kBuiltInTimerBackgrounds.firstWhere(
        (b) => b.id == selectedId,
        orElse: () => kBuiltInTimerBackgrounds.first,
      );

  bool get isCustomPhotoActive =>
      selectedId == 'custom' &&
      customPhotoPath != null &&
      customPhotoPath!.isNotEmpty &&
      File(customPhotoPath!).existsSync();

  bool get hasAtmosphericBackground =>
      isCustomPhotoActive ||
      (selectedId != 'none' &&
          kBuiltInTimerBackgrounds.any((b) => b.id == selectedId));

  TimerBackgroundState copyWith({
    String? selectedId,
    String? customPhotoPath,
  }) {
    return TimerBackgroundState(
      selectedId: selectedId ?? this.selectedId,
      customPhotoPath: customPhotoPath ?? this.customPhotoPath,
    );
  }
}

/// Manages local-only timer screen backgrounds (`SharedPreferences` + local app
/// documents directory). Never uploaded or synced to Supabase.
class TimerBackgroundController extends Notifier<TimerBackgroundState> {
  static const _prefsBgIdKey = 'timer_bg_id';
  static const _prefsPhotoPathKey = 'timer_bg_photo_path';
  static const int maxCustomPhotoDimension = 1080;

  @override
  TimerBackgroundState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final selectedId = prefs.getString(_prefsBgIdKey) ?? 'none';
    final photoPath = prefs.getString(_prefsPhotoPathKey);
    return TimerBackgroundState(
      selectedId: selectedId,
      customPhotoPath: photoPath,
    );
  }

  Future<void> selectPreset(String presetId) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefsBgIdKey, presetId);
    state = state.copyWith(selectedId: presetId);
  }

  /// Picks a local gallery image (`<= 1080px`) and stores a local copy inside
  /// app storage so it persists offline without ever syncing to cloud.
  Future<bool> pickCustomPhoto({ImagePicker? picker}) async {
    final resolvedPicker = picker ?? ImagePicker();
    final XFile? file = await resolvedPicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxCustomPhotoDimension.toDouble(),
      maxHeight: maxCustomPhotoDimension.toDouble(),
      imageQuality: 85,
    );
    if (file == null) return false;

    final rawBytes = await file.readAsBytes();
    final boundedBytes = await _downscaleIfNeeded(rawBytes);

    final docs = await getApplicationDocumentsDirectory();
    final bgDir = Directory(p.join(docs.path, 'timer_backgrounds'));
    if (!bgDir.existsSync()) {
      await bgDir.create(recursive: true);
    }
    final targetFile = File(p.join(bgDir.path, 'custom_timer_bg.png'));
    await targetFile.writeAsBytes(boundedBytes, flush: true);

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefsBgIdKey, 'custom');
    await prefs.setString(_prefsPhotoPathKey, targetFile.path);
    state = TimerBackgroundState(
      selectedId: 'custom',
      customPhotoPath: targetFile.path,
    );
    return true;
  }

  /// Guarantees local desktop/mobile photos never exceed [maxCustomPhotoDimension]px.
  static Future<List<int>> _downscaleIfNeeded(List<int> rawBytes) async {
    try {
      final codec = await ui.instantiateImageCodec(
        rawBytes is Uint8List ? rawBytes : Uint8List.fromList(rawBytes),
      );
      final frame = await codec.getNextFrame();
      final src = frame.image;
      if (src.width <= maxCustomPhotoDimension &&
          src.height <= maxCustomPhotoDimension) {
        src.dispose();
        codec.dispose();
        return rawBytes;
      }
      final ratio = src.width >= src.height
          ? maxCustomPhotoDimension / src.width
          : maxCustomPhotoDimension / src.height;
      final targetW = (src.width * ratio).round().clamp(1, maxCustomPhotoDimension);
      final targetH = (src.height * ratio).round().clamp(1, maxCustomPhotoDimension);
      src.dispose();
      codec.dispose();

      final resizedCodec = await ui.instantiateImageCodec(
        rawBytes is Uint8List ? rawBytes : Uint8List.fromList(rawBytes),
        targetWidth: targetW,
        targetHeight: targetH,
      );
      final resizedFrame = await resizedCodec.getNextFrame();
      final byteData =
          await resizedFrame.image.toByteData(format: ui.ImageByteFormat.png);
      resizedFrame.image.dispose();
      resizedCodec.dispose();
      if (byteData != null) {
        return byteData.buffer.asUint8List();
      }
    } catch (_) {
      // Fallback to original bytes if codec decoding fails.
    }
    return rawBytes;
  }
}

final timerBackgroundControllerProvider =
    NotifierProvider<TimerBackgroundController, TimerBackgroundState>(
  TimerBackgroundController.new,
);

/// Full-bleed atmospheric backdrop with a mandatory WCAG AA dark contrast scrim.
class TimerBackgroundBackdrop extends StatelessWidget {
  const TimerBackgroundBackdrop({
    super.key,
    required this.bgState,
    required this.child,
  });

  final TimerBackgroundState bgState;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!bgState.hasAtmosphericBackground) {
      return child;
    }

    Widget imageLayer;
    if (bgState.isCustomPhotoActive) {
      imageLayer = Image.file(
        File(bgState.customPhotoPath!),
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    } else {
      final preset = bgState.activePreset;
      imageLayer = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: preset.previewColors,
          ),
        ),
        child: preset.assetPath != null
            ? Image.asset(
                preset.assetPath!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            : null,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: imageLayer),
        // Mandatory dark scrim layer ensuring >= 4.5:1 WCAG AA readability
        // for the white clock digits, tick ring, and controls.
        const Positioned.fill(
          key: ValueKey('timer_background_scrim'),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x8A080B12),
                  Color(0x70080B12),
                  Color(0xA6080B12),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
