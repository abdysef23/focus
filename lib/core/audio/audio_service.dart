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
  Stream<void> get onExternalStop;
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
  final StreamController<void> _externalStopController =
      StreamController<void>.broadcast();
  bool _initialized = false;
  bool _pausedByInterruption = false;
  bool _ducked = false;
  double _userVolume = 0.6;

  @override
  Stream<void> get onExternalStop => _externalStopController.stream;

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
    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
    } catch (_) {}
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
              audio_session.AndroidAudioFocusGainType.gain,
        ),
      );
      _interruptionSub = session.interruptionEventStream.listen((event) {
        unawaited(handleInterruptionEvent(event));
      });
      _noisySub = session.becomingNoisyEventStream.listen((_) async {
        await stop();
        if (!_externalStopController.isClosed) {
          _externalStopController.add(null);
        }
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
    _pausedByInterruption = false;
    await _ensureInitialized();
    try {
      await _session?.setActive(true);
    } catch (_) {}
    await _player.stop();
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
    await _externalStopController.close();
  }
}

/// Safe no-op [AudioService] used in unit/widget tests or platforms without audio.
class NoopAudioService implements AudioService {
  @override
  Stream<void> get onExternalStop => const Stream<void>.empty();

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
    final stopSub = ref.read(audioServiceProvider).onExternalStop.listen((_) {
      state = state.copyWith(isPlaying: false);
    });
    ref.onDispose(stopSub.cancel);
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
    try {
      await _service.playLoop(track, volume: state.volume);
      state = state.copyWith(track: track, isPlaying: true);
    } catch (err, st) {
      debugPrint('AudioService.playLoop error for ${track.name}: $err\n$st');
      state = state.copyWith(track: track, isPlaying: false);
    }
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
