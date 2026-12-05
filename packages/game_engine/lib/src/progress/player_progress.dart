import 'package:equatable/equatable.dart';

/// Saved campaign progress (M5). Pure data plus the unlock and reward
/// rules; storage lives in the app behind `ProgressRepository`.
///
/// Amber here is an in-game reward with no real-money value (CLAUDE.md
/// §5): it is only ever granted, never bought.
class PlayerProgress extends Equatable {
  const PlayerProgress({this.bestStars = const {}, this.amber = 0});

  factory PlayerProgress.fromJson(Map<String, Object?> json) {
    final version = json['version'];
    if (version is! int || version > schemaVersion) {
      throw FormatException('unsupported progress version', version);
    }
    final stars = (json['bestStars'] as Map<String, Object?>?) ?? const {};
    return PlayerProgress(
      bestStars: {
        for (final e in stars.entries)
          if (e.value is int) e.key: (e.value! as int).clamp(1, 3),
      },
      amber: ((json['amber'] as int?) ?? 0).clamp(0, 1 << 30),
    );
  }

  /// Bump when the format changes; [PlayerProgress.fromJson] migrates
  /// older versions.
  static const int schemaVersion = 1;

  /// Best star count per completed level id (1 to 3).
  final Map<String, int> bestStars;
  final int amber;

  bool completed(String levelId) => bestStars.containsKey(levelId);

  int starsFor(String levelId) => bestStars[levelId] ?? 0;

  int get totalStars => bestStars.values.fold(0, (a, b) => a + b);

  /// The first level is always open; each later one opens when the one
  /// before it is completed. Replays stay open.
  bool isUnlocked(List<String> levelIds, int index) =>
      index == 0 || (index < levelIds.length && completed(levelIds[index - 1]));

  /// Records a win. Keeps the best stars; grants [rewardAmber] only on
  /// the first win so replays cannot farm it.
  PlayerProgress recordWin(String levelId, int stars, {int rewardAmber = 0}) {
    final first = !completed(levelId);
    final best = stars > starsFor(levelId) ? stars : starsFor(levelId);
    return PlayerProgress(
      bestStars: {...bestStars, levelId: best},
      amber: amber + (first ? rewardAmber : 0),
    );
  }

  Map<String, Object?> toJson() => {
    'version': schemaVersion,
    'bestStars': bestStars,
    'amber': amber,
  };

  @override
  List<Object?> get props => [bestStars, amber];
}
