import 'package:bloc/bloc.dart';
import 'package:bug_colony/features/progress/data/progress_repository.dart';
import 'package:game_engine/game_engine.dart';

/// Campaign progress for the whole app. Saves only when a level is won
/// (M5.2): losing or quitting a level never touches the save.
class ProgressCubit extends Cubit<PlayerProgress> {
  ProgressCubit(this._repository) : super(const PlayerProgress());

  final ProgressRepository _repository;

  Future<void> load() async => emit(await _repository.load());

  /// Buys the next tier of [upgrade] if affordable, and saves.
  Future<bool> buy(Upgrade upgrade) async {
    final next = state.buy(upgrade);
    if (next == null) return false;
    emit(next);
    await _repository.save(next);
    return true;
  }

  Future<void> recordWin(LevelDefinition level, int stars) async {
    final next = state.recordWin(
      level.id,
      stars,
      rewardAmber: level.rewardAmber,
    );
    if (next == state) return;
    emit(next);
    await _repository.save(next);
  }
}
