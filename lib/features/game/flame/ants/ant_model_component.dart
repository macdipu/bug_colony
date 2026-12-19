import 'package:bug_colony/features/game/flame/model/animated_model_component.dart';
import 'package:bug_colony/features/game/flame/model/model_socket.dart';
import 'package:bug_colony/features/game/flame/model/socket_anchor.dart';
import 'package:flame_3d/core.dart';
import 'package:flame_3d/model.dart';

/// Clips the worker and soldier GLBs share (tool/models/assets/
/// worker_ant.py, soldier_ant.py); each model also has its own extras.
abstract final class AntClips {
  static const idle = 'idle';
  static const walk = 'walk';
  static const carry = 'carry';
  static const dig = 'dig';
  static const attack = 'attack';
}

/// Named attachment nodes the ant GLBs export (tool/models/lib/kit.py
/// `add_socket`).
abstract final class AntSockets {
  /// Where carried items sit, parented to the head bone.
  static const mandible = 'socket_mandible';
}

/// GLB ant with clip switching that only restarts on change, and a
/// playback rate (flame_3d plays clips at 1x only).
///
/// Also reports the animated [AntSockets.mandible] pose so carried items
/// follow the head. flame_3d keeps its animation clock private, so this
/// keeps a twin clock advanced with the same steps.
class AntModelComponent extends AnimatedModelComponent implements SocketSource {
  AntModelComponent({required super.model, this.playbackRate = 1})
    : _socket = ModelSocket.find(model, AntSockets.mandible) {
    final socket = _socket;
    if (socket == null) return;
    // Items are modelled upright in ant space; turn them only by how far
    // the head moves away from its rest pose, not by the bone's own frame.
    socket.sampleInto(null, 0, _scratch);
    _scratch
      ..copyRotation(_restRotation)
      ..setIdentity()
      ..setRotation(_restRotation)
      ..transpose();
    _restInverse.setFrom(_scratch);
  }

  /// Speeds clips up or down; walk cycles should match ground speed.
  double playbackRate;

  final ModelSocket? _socket;

  /// Inverse of the socket's rest rotation (rotation only).
  final Matrix4 _restInverse = Matrix4.identity();
  final Matrix3 _restRotation = Matrix3.zero();
  final Matrix4 _scratch = Matrix4.zero();

  String? _current;
  ModelAnimation? _clip;
  double _clock = 0;

  /// Whether the GLB has a mandible socket (else items use a fixed offset).
  bool get hasSocket => _socket != null;

  void play(String clip) {
    if (clip == _current) return;
    _current = clip;
    playAnimationByName(clip, resetClock: false);
    for (final animation in model.animations) {
      if (animation.name == clip) {
        _clip = animation;
        break;
      }
    }
  }

  @override
  void update(double dt) {
    final scaled = dt * playbackRate;
    super.update(scaled);
    // Same steps as flame_3d's AnimationState.update, so both clocks agree.
    final clip = _clip;
    if (clip == null) return;
    _clock += scaled;
    while (_clock > clip.lastTime) {
      _clock -= clip.lastTime;
    }
  }

  @override
  bool sampleSocket(Matrix4 out) {
    final socket = _socket;
    if (socket == null) return false;
    socket.sampleInto(_clip, _clock, _scratch);
    _scratch.multiply(_restInverse);
    out
      ..setFrom(transformMatrix)
      ..multiply(_scratch);
    return true;
  }
}
