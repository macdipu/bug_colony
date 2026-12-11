import 'package:equatable/equatable.dart';

/// Player settings (M5.6). Saved as JSON whenever one changes.
class GameSettings extends Equatable {
  const GameSettings({
    this.music = true,
    this.sfx = true,
    this.vibration = true,
    this.speed = 1,
    this.howToSeen = false,
  });

  /// Unknown or missing fields fall back to defaults, so old saves load.
  factory GameSettings.fromJson(Map<String, Object?> json) {
    const d = GameSettings();
    bool flag(String key, bool fallback) {
      final v = json[key];
      return v is bool ? v : fallback;
    }

    final raw = json['speed'];
    final speed = raw is num ? raw.toDouble() : d.speed;
    return GameSettings(
      music: flag('music', d.music),
      sfx: flag('sfx', d.sfx),
      vibration: flag('vibration', d.vibration),
      speed: speeds.contains(speed) ? speed : d.speed,
      howToSeen: flag('howToSeen', d.howToSeen),
    );
  }

  /// Gameplay speed choices.
  static const List<double> speeds = [1, 1.5, 2];

  final bool music;
  final bool sfx;
  final bool vibration;

  /// Simulation time multiplier.
  final double speed;

  /// True once the player has seen How to play; until then Play shows
  /// it first (M9.0).
  final bool howToSeen;

  GameSettings copyWith({
    bool? music,
    bool? sfx,
    bool? vibration,
    double? speed,
    bool? howToSeen,
  }) => GameSettings(
    music: music ?? this.music,
    sfx: sfx ?? this.sfx,
    vibration: vibration ?? this.vibration,
    speed: speed ?? this.speed,
    howToSeen: howToSeen ?? this.howToSeen,
  );

  Map<String, Object?> toJson() => {
    'version': 1,
    'music': music,
    'sfx': sfx,
    'vibration': vibration,
    'speed': speed,
    'howToSeen': howToSeen,
  };

  @override
  List<Object?> get props => [music, sfx, vibration, speed, howToSeen];
}
