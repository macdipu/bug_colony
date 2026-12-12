import 'package:equatable/equatable.dart';

/// What happened (M9.11). No personal data: only game events.
enum AnalyticsKind {
  /// The player finished the How to play pages.
  tutorialDone,

  /// The player tapped Start on a level briefing.
  levelStart,

  /// A level was won.
  levelWin,

  /// A level was lost.
  levelFail,

  /// The player restarted a level from the result screen.
  levelRetry,
}

/// One logged event with the time it happened.
class AnalyticsEvent extends Equatable {
  const AnalyticsEvent({
    required this.kind,
    required this.at,
    this.levelId,
    this.seconds,
    this.stars,
  });

  factory AnalyticsEvent.fromJson(Map<String, Object?> json) => AnalyticsEvent(
    kind: AnalyticsKind.values.byName(json['kind']! as String),
    at: DateTime.fromMillisecondsSinceEpoch(json['at']! as int, isUtc: true),
    levelId: json['level'] as String?,
    seconds: (json['seconds'] as num?)?.toDouble(),
    stars: json['stars'] as int?,
  );

  final AnalyticsKind kind;
  final DateTime at;

  /// Level id such as `1-3`; null for events outside a level.
  final String? levelId;

  /// Game seconds played in the attempt (win, fail and retry).
  final double? seconds;

  /// Stars earned (win only).
  final int? stars;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'at': at.millisecondsSinceEpoch,
    if (levelId != null) 'level': levelId,
    if (seconds != null) 'seconds': seconds,
    if (stars != null) 'stars': stars,
  };

  @override
  List<Object?> get props => [kind, at, levelId, seconds, stars];
}
