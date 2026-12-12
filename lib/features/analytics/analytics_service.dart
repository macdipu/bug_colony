import 'package:bug_colony/features/analytics/analytics_event.dart';

/// Playtest metrics (GAME_DESIGN §15.5). Behind an interface like every
/// service (CLAUDE.md §3); the real one keeps events on the device only.
abstract class AnalyticsService {
  /// Records [event]. Never throws and never blocks the game.
  void log(AnalyticsEvent event);

  /// Every stored event, oldest first.
  Future<List<AnalyticsEvent>> events();

  /// All events as JSON text for the debug export.
  Future<String> exportJson();
}

/// Test double: keeps events in memory.
class FakeAnalyticsService implements AnalyticsService {
  final List<AnalyticsEvent> logged = [];

  @override
  void log(AnalyticsEvent event) => logged.add(event);

  @override
  Future<List<AnalyticsEvent>> events() async => List.of(logged);

  @override
  Future<String> exportJson() async => '[]';
}
