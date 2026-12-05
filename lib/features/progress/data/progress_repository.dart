import 'dart:convert';

import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter/foundation.dart';
import 'package:game_engine/game_engine.dart';

/// Loads and saves [PlayerProgress] as JSON in a [BlobStore].
class ProgressRepository {
  ProgressRepository(this._store);

  static const String key = 'progress';

  final BlobStore _store;

  /// Saved progress, or fresh progress when there is none. A damaged or
  /// newer-format save is copied aside and the game starts fresh, so a
  /// downgrade never destroys data for good.
  Future<PlayerProgress> load() async {
    final text = await _store.read(key);
    if (text == null) return const PlayerProgress();
    try {
      return PlayerProgress.fromJson(jsonDecode(text) as Map<String, Object?>);
    } on Object catch (e) {
      debugPrint('progress unreadable, starting fresh: $e');
      // Keep a copy: the next save replaces the original.
      await _store.write('$key.unreadable', text);
      return const PlayerProgress();
    }
  }

  Future<void> save(PlayerProgress progress) =>
      _store.write(key, jsonEncode(progress.toJson()));
}
