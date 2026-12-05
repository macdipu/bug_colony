import 'dart:async';

import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// [AudioService] on flame_audio. Each effect is rate-limited so a busy
/// colony does not turn into noise, and plays from a small pool of reused
/// players: a fresh player per sound made Android open a new decoder each
/// time, and on the emulator those stalled into 30 s timeouts.
class FlameAudioService implements AudioService {
  static const Duration _minGap = Duration(milliseconds: 140);
  static const int _poolSize = 3;

  final Map<Sfx, DateTime> _last = {};
  final Map<Sfx, AudioPool> _pools = {};
  bool _music = true;
  bool _sfx = true;
  bool _vibration = true;
  MusicTrack? _track;
  bool _playing = false;

  @override
  Future<void> preload() async {
    try {
      await FlameAudio.audioCache.loadAll([
        for (final s in Sfx.values) '${s.file}.wav',
      ]);
    } on Object catch (e) {
      // No audio is better than no game.
      debugPrint('audio preload failed: $e');
      return;
    }
    for (final s in Sfx.values) {
      try {
        _pools[s] = await FlameAudio.createPool(
          '${s.file}.wav',
          maxPlayers: _poolSize,
        );
      } on Object catch (e) {
        debugPrint('audio pool ${s.file} failed: $e');
      }
    }
  }

  @override
  void play(Sfx sfx) {
    if (!_sfx) return;
    final now = DateTime.now();
    final last = _last[sfx];
    if (last != null && now.difference(last) < _minGap) return;
    _last[sfx] = now;
    // Effects without a pool (preload failed or not done yet) stay silent
    // rather than fall back to a new player per sound.
    final pool = _pools[sfx];
    if (pool == null) return;
    unawaited(_guard(pool.start(volume: 0.7)));
  }

  @override
  void music(MusicTrack? track) {
    if (track == _track && (_playing || !_music)) return;
    _track = track;
    _applyMusic();
  }

  void _applyMusic() {
    final track = _track;
    if (!_music || track == null) {
      if (_playing) unawaited(_guard(FlameAudio.bgm.stop()));
      _playing = false;
      return;
    }
    _playing = true;
    unawaited(_guard(FlameAudio.bgm.play('${track.file}.wav', volume: 0.4)));
  }

  @override
  void vibrate() {
    if (_vibration) unawaited(HapticFeedback.mediumImpact());
  }

  @override
  void configure({
    required bool music,
    required bool sfx,
    required bool vibration,
  }) {
    _sfx = sfx;
    _vibration = vibration;
    if (music != _music) {
      _music = music;
      _applyMusic();
    }
  }

  static Future<void> _guard(Future<Object?> f) async {
    try {
      await f;
    } on Object catch (e) {
      debugPrint('audio failed: $e');
    }
  }
}
