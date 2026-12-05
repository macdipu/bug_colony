import 'package:bug_colony/features/game/flame/model/animated_model_component.dart';

/// Clips the worker and soldier GLBs share (tool/models/assets/
/// worker_ant.py, soldier_ant.py); each model also has its own extras.
abstract final class AntClips {
  static const idle = 'idle';
  static const walk = 'walk';
  static const carry = 'carry';
  static const dig = 'dig';
  static const attack = 'attack';
}

/// GLB ant with clip switching that only restarts on change, and a
/// playback rate (flame_3d plays clips at 1x only).
class AntModelComponent extends AnimatedModelComponent {
  AntModelComponent({required super.model, this.playbackRate = 1});

  /// Speeds clips up or down; walk cycles should match ground speed.
  double playbackRate;

  String? _current;

  void play(String clip) {
    if (clip == _current) return;
    _current = clip;
    playAnimationByName(clip, resetClock: false);
  }

  @override
  void update(double dt) => super.update(dt * playbackRate);
}
