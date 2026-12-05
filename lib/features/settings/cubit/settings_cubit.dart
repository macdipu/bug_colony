import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:bug_colony/features/settings/data/game_settings.dart';

/// Loads settings at start and saves on every change (M5.2 rule).
class SettingsCubit extends Cubit<GameSettings> {
  SettingsCubit(this._store) : super(const GameSettings());

  static const String key = 'settings';
  final BlobStore _store;

  Future<void> load() async {
    final text = await _store.read(key);
    if (text == null) return;
    try {
      emit(GameSettings.fromJson(jsonDecode(text) as Map<String, Object?>));
    } on Object {
      // Damaged settings are not worth keeping; defaults are fine.
    }
  }

  Future<void> update(GameSettings settings) async {
    if (settings == state) return;
    emit(settings);
    await _store.write(key, jsonEncode(settings.toJson()));
  }
}
