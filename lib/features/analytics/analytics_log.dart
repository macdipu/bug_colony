import 'package:bug_colony/features/analytics/analytics_event.dart';
import 'package:bug_colony/features/analytics/analytics_service.dart';

/// Short helper: logs `kind` stamped with the current UTC time.
extension AnalyticsLog on AnalyticsService {
  void record(
    AnalyticsKind kind, {
    String? levelId,
    double? seconds,
    int? stars,
  }) => log(
    AnalyticsEvent(
      kind: kind,
      at: DateTime.now().toUtc(),
      levelId: levelId,
      seconds: seconds,
      stars: stars,
    ),
  );
}
