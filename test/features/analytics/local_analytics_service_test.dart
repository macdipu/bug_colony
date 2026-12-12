import 'package:bug_colony/features/analytics/analytics_event.dart';
import 'package:bug_colony/features/analytics/local_analytics_service.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter_test/flutter_test.dart';

AnalyticsEvent _e(AnalyticsKind k, {String? level, double? s, int? stars}) =>
    AnalyticsEvent(
      kind: k,
      at: DateTime.utc(2026, 12, 12, 10),
      levelId: level,
      seconds: s,
      stars: stars,
    );

void main() {
  test('events are stored in order and survive a restart', () async {
    final store = MemoryBlobStore();
    final first = LocalAnalyticsService(store)
      ..log(_e(AnalyticsKind.levelStart, level: '1-1'))
      ..log(_e(AnalyticsKind.levelWin, level: '1-1', s: 95.5, stars: 3));
    await first.events(); // waits for the queued writes
    final svc = LocalAnalyticsService(store);
    final all = await svc.events();
    expect(all.map((e) => e.kind), [
      AnalyticsKind.levelStart,
      AnalyticsKind.levelWin,
    ]);
    expect(all.last.stars, 3);
    expect(all.last.seconds, 95.5);
  });

  test('export is plain JSON with no personal fields', () async {
    final svc = LocalAnalyticsService(MemoryBlobStore())
      ..log(_e(AnalyticsKind.levelFail, level: '2-3', s: 40));
    final text = await svc.exportJson();
    expect(text, contains('"kind": "levelFail"'));
    expect(text, contains('"level": "2-3"'));
    expect(text, isNot(contains('@')));
  });

  test('the store keeps only the newest events', () async {
    final svc = LocalAnalyticsService(MemoryBlobStore());
    for (var i = 0; i < LocalAnalyticsService.maxEvents + 5; i++) {
      svc.log(_e(AnalyticsKind.levelRetry, s: i.toDouble()));
    }
    final all = await svc.events();
    expect(all, hasLength(LocalAnalyticsService.maxEvents));
    expect(all.first.seconds, 5);
  });

  test('a damaged file starts fresh instead of crashing', () async {
    final store = MemoryBlobStore();
    await store.write(LocalAnalyticsService.key, '{not json');
    final svc = LocalAnalyticsService(store)
      ..log(_e(AnalyticsKind.tutorialDone));
    expect((await svc.events()).single.kind, AnalyticsKind.tutorialDone);
  });
}
