import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  static final AudioManager instance = AudioManager._();
  AudioManager._();

  AudioPlayer? _bgmPlayer;
  List<AudioPlayer>? _sfxPool;
  int _poolIndex = 0;

  bool bgmEnabled = true;
  bool sfxEnabled = true;
  bool _bgmPlaying = false;
  bool _bgmPaused = false;
  bool _configured = false;

  final Map<String, DateTime> _lastPlayed = {};

  Future<void> _ensurePlayers() async {
    if (_configured) return;
    _configured = true;
    try {
      final bgm = AudioPlayer();
      final pool = List.generate(6, (_) => AudioPlayer());
      _bgmPlayer = bgm;
      _sfxPool = pool;

      // BGM uses standard music usage & gains audio focus cleanly.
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
      for (final player in pool) {
        await player.setAudioContext(sfxContext);
        await player.setPlayerMode(PlayerMode.lowLatency);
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

  void playSfx(String name, {double volume = 0.45, int throttleMs = 55}) {
    if (!sfxEnabled) return;
    final now = DateTime.now();
    final prev = _lastPlayed[name];
    if (prev != null && now.difference(prev).inMilliseconds < throttleMs) {
      return;
    }
    _lastPlayed[name] = now;
    unawaited(_playSfxSafe(name, volume));
  }

  Future<void> _playSfxSafe(String name, double volume) async {
    try {
      await _ensurePlayers();
      final pool = _sfxPool;
      if (pool == null || pool.isEmpty) return;
      final player = pool[_poolIndex];
      _poolIndex = (_poolIndex + 1) % pool.length;
      await player.setVolume(volume);
      await player.play(AssetSource('audio/$name.wav'));
    } catch (_) {
      // Never leak unhandled async platform audio exceptions.
    }
  }
}
