import 'dart:async';
import 'dart:convert';

import 'package:bug_colony/features/analytics/analytics_event.dart';
import 'package:bug_colony/features/analytics/analytics_service.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';

/// Keeps events in a [BlobStore] on the device. Nothing is sent anywhere:
/// there is no network code in this class (M9.11).
class LocalAnalyticsService implements AnalyticsService {
  LocalAnalyticsService(this._store);

  /// Blob name in the store.
  static const key = 'analytics';

  /// Oldest events are dropped past this, so the file stays small.
  static const maxEvents = 1000;

  final BlobStore _store;
  List<AnalyticsEvent>? _events;

  /// Writes queue up so two quick events never overwrite each other.
  Future<void> _pending = Future.value();

  Future<List<AnalyticsEvent>> _load() async {
    final cached = _events;
    if (cached != null) return cached;
    final text = await _store.read(key);
    var loaded = <AnalyticsEvent>[];
    if (text != null) {
      try {
        loaded = [
          for (final e in jsonDecode(text) as List<Object?>)
            AnalyticsEvent.fromJson(e! as Map<String, Object?>),
        ];
      } on Object {
        // A damaged file must never stop the game: start fresh.
        loaded = [];
      }
    }
    return _events = loaded;
  }

  @override
  void log(AnalyticsEvent event) {
    _pending = _pending.then((_) async {
      try {
        final list = await _load();
        list.add(event);
        if (list.length > maxEvents) {
          list.removeRange(0, list.length - maxEvents);
        }
        await _store.write(key, jsonEncode([for (final e in list) e.toJson()]));
      } on Object {
        // Metrics are optional; ignore a failed write.
      }
    });
  }

  @override
  Future<List<AnalyticsEvent>> events() async {
    await _pending;
    return List.of(await _load());
  }

  @override
  Future<String> exportJson() async {
    final list = await events();
    return const JsonEncoder.withIndent('  ')
        .convert([for (final e in list) e.toJson()]);
  }
}
