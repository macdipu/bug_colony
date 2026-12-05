import 'package:flame_3d/model.dart';

/// Animation clips exported by tool/models/assets/worker_ant.py.
enum AntAnimation { idle, walk, carry, dig, build }

/// GLB ant with clip switching that only restarts on change, and a
/// playback rate (flame_3d plays clips at 1x only).
class AntModelComponent extends ModelComponent {
  AntModelComponent({required super.model, this.playbackRate = 1});

  /// Speeds clips up or down; walk cycles should match ground speed.
  double playbackRate;

  AntAnimation? _current;

  void play(AntAnimation clip) {
    if (clip == _current) return;
    _current = clip;
    playAnimationByName(clip.name, resetClock: false);
  }

  @override
  void update(double dt) => super.update(dt * playbackRate);
}
