import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

/// Zero-stutter Android AudioManager:
/// Preloads 1 dedicated low-latency AudioPlayer per hot SFX ONCE so Android never runs
/// `SoundPool.load()` / disk WAV extraction during combat, plus enforces an 80ms global SFX gate.
class AudioManager {
  static final AudioManager instance = AudioManager._();
  AudioManager._();

  static const Map<String, double> _kPreloadSfx = {
    'shoot': 0.26,
    'hit': 0.22,
    'crit': 0.34,
    'xp': 0.24,
    'coin': 0.28,
    'hurt': 0.44,
    'lightning': 0.34,
    'frost': 0.36,
    'click': 0.36,
    'level_up': 0.45,
    'chest': 0.48,
    'boss_warn': 0.55,
    'victory': 0.52,
    'game_over': 0.48,
  };

  AudioPlayer? _bgmPlayer;
  final Map<String, AudioPlayer> _sfxPlayers = {};
  final Set<String> _loadedSfx = {};

  bool bgmEnabled = true;
  bool sfxEnabled = true;
  bool _bgmPlaying = false;
  bool _bgmPaused = false;
  Future<void>? _initFuture;

  final Map<String, int> _lastPlayedMs = {};
  int _lastAnySfxMs = 0;

  Future<void> _ensurePlayers() {
    return _initFuture ??= _initPlayersInternal();
  }

  Future<void> _initPlayersInternal() async {
    try {
      final bgm = AudioPlayer();
      _bgmPlayer = bgm;

      await bgm.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );

      // SFX must NEVER steal Android AudioFocus from BGM!
      final sfxContext = AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      );

      for (final entry in _kPreloadSfx.entries) {
        final p = AudioPlayer();
        await p.setAudioContext(sfxContext);
        await p.setPlayerMode(PlayerMode.lowLatency);
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setVolume(entry.value);
        await p.setSource(AssetSource('audio/${entry.key}.wav'));
        _sfxPlayers[entry.key] = p;
        _loadedSfx.add(entry.key);
      }
    } catch (_) {
      // Safe fallback on web/test platforms without native audio channels.
    }
  }

  Future<void> configure({required bool bgm, required bool sfx}) async {
    bgmEnabled = bgm;
    sfxEnabled = sfx;
    if (bgmEnabled || sfxEnabled) {
      await _ensurePlayers();
    }
    if (!bgmEnabled) {
      await stopBgm();
    }
  }

  Future<void> startBgm() async {
    if (!bgmEnabled) return;
    await _ensurePlayers();
    if (_bgmPaused) {
      await resumeBgm();
      return;
    }
    if (_bgmPlaying) return;
    final bgm = _bgmPlayer;
    if (bgm == null) return;
    try {
      await bgm.setReleaseMode(ReleaseMode.loop);
      await bgm.setVolume(0.32);
      await bgm.play(AssetSource('audio/bgm_main.wav'));
      _bgmPlaying = true;
      _bgmPaused = false;
    } catch (_) {
      // Safe fallback when audio hardware or web autoplay is unavailable.
    }
  }

  Future<void> pauseBgm() async {
    if (!_bgmPlaying || _bgmPaused) return;
    try {
      await _bgmPlayer?.pause();
      _bgmPaused = true;
    } catch (_) {}
  }

  Future<void> resumeBgm() async {
    if (!bgmEnabled || !_bgmPaused) return;
    try {
      await _bgmPlayer?.resume();
      _bgmPaused = false;
    } catch (_) {}
  }

  Future<void> stopBgm() async {
    if (!_bgmPlaying && !_bgmPaused) return;
    try {
      await _bgmPlayer?.stop();
    } catch (_) {}
    _bgmPlaying = false;
    _bgmPaused = false;
  }

  Future<void> setBgmEnabled(bool enabled) async {
    bgmEnabled = enabled;
    if (enabled) {
      await startBgm();
    } else {
      await stopBgm();
    }
  }

  void setSfxEnabled(bool enabled) {
    sfxEnabled = enabled;
  }

  void playSfx(String name, {double volume = 0.45, int throttleMs = 70}) {
    if (!sfxEnabled) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    // High-priority UI/event sounds bypass the global combat gate
    final isPriority = name == 'click' ||
        name == 'level_up' ||
        name == 'chest' ||
        name == 'boss_warn' ||
        name == 'victory' ||
        name == 'game_over' ||
        name == 'hurt';

    if (!isPriority && (nowMs - _lastAnySfxMs) < 75) {
      return;
    }

    final prevMs = _lastPlayedMs[name];
    if (prevMs != null && (nowMs - prevMs) < throttleMs) {
      return;
    }
    _lastPlayedMs[name] = nowMs;
    if (!isPriority) _lastAnySfxMs = nowMs;
    unawaited(_playSfxSafe(name));
  }

  Future<void> _playSfxSafe(String name) async {
    try {
      await _ensurePlayers();
      final player = _sfxPlayers[name];
      if (player == null || !_loadedSfx.contains(name)) return;
      // Dedicated preloaded SoundPool player: resume() replays immediately with ZERO reload/disk I/O!
      await player.resume();
    } catch (_) {
      // Never leak unhandled async platform audio exceptions.
    }
  }
}
