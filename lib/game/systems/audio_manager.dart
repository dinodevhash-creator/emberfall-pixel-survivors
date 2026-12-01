import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  static final AudioManager instance = AudioManager._();
  AudioManager._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPool = List.generate(6, (_) => AudioPlayer());
  int _poolIndex = 0;

  bool bgmEnabled = true;
  bool sfxEnabled = true;
  bool _bgmPlaying = false;

  final Map<String, DateTime> _lastPlayed = {};

  Future<void> configure({required bool bgm, required bool sfx}) async {
    bgmEnabled = bgm;
    sfxEnabled = sfx;
    if (!bgmEnabled) {
      await stopBgm();
    }
  }

  Future<void> startBgm() async {
    if (!bgmEnabled || _bgmPlaying) return;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.32);
      await _bgmPlayer.play(AssetSource('audio/bgm_main.wav'));
      _bgmPlaying = true;
    } catch (_) {
      // Safe fallback when audio hardware or web autoplay is unavailable.
    }
  }

  Future<void> stopBgm() async {
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
    _bgmPlaying = false;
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

    final player = _sfxPool[_poolIndex];
    _poolIndex = (_poolIndex + 1) % _sfxPool.length;
    try {
      player.setVolume(volume);
      player.play(AssetSource('audio/$name.wav'));
    } catch (_) {
      // Ignore platform audio failures cleanly.
    }
  }
}
