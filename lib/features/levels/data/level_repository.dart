import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:game_engine/game_engine.dart';

/// Source of the campaign's levels. Behind an interface so tests use
/// [FakeLevelRepository] instead of the asset bundle (CLAUDE.md §3).
abstract class LevelRepository {
  /// All campaign levels in play order.
  Future<List<LevelDefinition>> loadAll();
}

/// Reads `assets/levels/index.json` and each `<id>.json` it lists.
class AssetLevelRepository implements LevelRepository {
  AssetLevelRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<LevelDefinition>? _cache;

  @override
  Future<List<LevelDefinition>> loadAll() async {
    final cached = _cache;
    if (cached != null) return cached;
    final index = jsonDecode(
      await _bundle.loadString('assets/levels/index.json'),
    ) as Map<String, Object?>;
    final ids = (index['levels']! as List<Object?>).cast<String>();
    final levels = [
      for (final id in ids)
        LevelDefinition.parse(
          await _bundle.loadString('assets/levels/$id.json'),
        ),
    ];
    return _cache = levels;
  }
}

/// In-memory levels for tests.
class FakeLevelRepository implements LevelRepository {
  FakeLevelRepository(this.levels);

  final List<LevelDefinition> levels;

  @override
  Future<List<LevelDefinition>> loadAll() async => levels;
}
