/// Sound effects synthesized by tool/sfx_gen (file name = [file]).
enum Sfx {
  tap('tap'),
  dig('dig'),
  pickup('pickup'),
  deliver('deliver'),
  buildDone('build_done'),
  hatch('hatch'),
  pulse('pulse'),
  spider('spider'),
  bite('bite'),
  win('win'),
  lose('lose');

  Sfx(this.file);
  final String file;
}

enum MusicTrack {
  colony('music_colony'),
  danger('music_danger');

  MusicTrack(this.file);
  final String file;
}

/// Plays sound, music and vibration, honouring the player's settings.
/// Behind an interface so tests use [FakeAudioService] (CLAUDE.md §3).
abstract class AudioService {
  Future<void> preload();

  void play(Sfx sfx);

  /// Switches the music loop; null stops it.
  void music(MusicTrack? track);

  /// A short buzz for big moments (bites, losing), if enabled.
  void vibrate();

  void configure({
    required bool music,
    required bool sfx,
    required bool vibration,
  });
}

/// Records calls for tests; makes no sound.
class FakeAudioService implements AudioService {
  final List<Sfx> played = [];
  final List<MusicTrack?> tracks = [];
  int vibrations = 0;
  bool musicOn = true;
  bool sfxOn = true;
  bool vibrationOn = true;

  @override
  Future<void> preload() async {}

  @override
  void play(Sfx sfx) {
    if (sfxOn) played.add(sfx);
  }

  @override
  void music(MusicTrack? track) => tracks.add(track);

  @override
  void vibrate() {
    if (vibrationOn) vibrations++;
  }

  @override
  void configure({
    required bool music,
    required bool sfx,
    required bool vibration,
  }) {
    musicOn = music;
    sfxOn = sfx;
    vibrationOn = vibration;
  }
}
