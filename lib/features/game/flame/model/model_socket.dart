import 'dart:math' as math;

import 'package:flame_3d/core.dart';
import 'package:flame_3d/model.dart';

/// Model-space pose of one named node (a socket such as `socket_mandible`)
/// of an animated [Model].
///
/// flame_3d only resolves node transforms inside `draw`, and its sampler
/// allocates a new matrix per node per frame. Attachments (carried items)
/// need the pose every frame for many ants, so this walks just the parent
/// chain of the socket with cached scratch objects instead. The math
/// mirrors `ModelNode.processNode` and `AnimationController.sampleInto`
/// channel for channel, so the result matches what the renderer draws.
class ModelSocket {
  ModelSocket._(this._rest, this._nodes);

  /// The socket named [name] in [model], or null when the model has no
  /// such node (callers then fall back to a fixed offset).
  static ModelSocket? find(Model model, String name) {
    ModelNode? node;
    for (final candidate in model.nodes.values) {
      if (candidate.name == name) {
        node = candidate;
        break;
      }
    }
    if (node == null) return null;
    final chain = <ModelNode>[];
    for (ModelNode? n = node; n != null;) {
      chain.add(n);
      final parent = n.parentNodeIndex;
      n = parent == null ? null : model.nodes[parent];
    }
    final rootFirst = chain.reversed.toList(growable: false);
    return ModelSocket._(
      [for (final n in rootFirst) n.transform],
      [for (final n in rootFirst) n.nodeIndex],
    );
  }

  /// Local rest transforms, root first.
  final List<Matrix4> _rest;

  /// Node indices matching [_rest], for animation lookup.
  final List<int> _nodes;

  final Matrix4 _local = Matrix4.zero();
  final Matrix3 _rotation = Matrix3.zero();
  final Vector3 _vector = Vector3.zero();
  final Quaternion _quaternion = Quaternion.identity();

  /// Writes the socket's model-space transform into [out] for [animation]
  /// sampled at [clock] seconds (null means the rest pose).
  void sampleInto(ModelAnimation? animation, double clock, Matrix4 out) {
    out.setIdentity();
    for (var i = 0; i < _nodes.length; i++) {
      _local.setFrom(_rest[i]);
      final channels = animation?.nodes[_nodes[i]]?.channels;
      if (channels != null) {
        for (var c = 0; c < channels.length; c++) {
          _applyChannel(channels[c].animation, clock);
        }
      }
      out.multiply(_local);
    }
  }

  void _applyChannel(AnimationSpline<dynamic> spline, double clock) {
    switch (spline) {
      case TranslationAnimationSpline():
        _sampleVector(spline, clock);
        _local.setTranslation(_vector);
      case RotationAnimationSpline():
        _sampleQuaternion(spline, clock);
        _quaternion.copyRotationInto(_rotation);
        _local.setRotation(_rotation);
      case ScaleAnimationSpline():
        _sampleVector(spline, clock);
        _local.scaleByVector3(_vector);
    }
  }

  // Key at or before the sampled time, and the blend factor towards the
  // next key. Fields rather than a returned record keep sampling free of
  // allocations.
  int _key = 0;
  double _blend = 0;

  // Times outside the clip clamp to its ends; the end key itself is valid
  // here (flame_3d's sampler throws on it).
  void _locate<T>(List<AnimationKeyframe<T>> keys, double time) {
    _blend = 0;
    final last = keys.length - 1;
    if (time <= keys.first.time) {
      _key = 0;
      return;
    }
    if (time >= keys[last].time) {
      _key = last;
      return;
    }
    for (var i = 0; i < last; i++) {
      final t1 = keys[i + 1].time;
      if (time < t1) {
        final t0 = keys[i].time;
        _key = i;
        _blend = (time - t0) / (t1 - t0);
        return;
      }
    }
    _key = last;
  }

  // glTF STEP holds each key until the next; flame_3d's own enum lives in
  // its parser sources, so compare by name rather than import them.
  static bool _isStep(AnimationSpline<dynamic> spline) =>
      spline.interpolation.name == 'step';

  void _sampleVector(AnimationSpline<Vector3> spline, double time) {
    final keys = spline.values;
    _locate(keys, time);
    final a = keys[_key].value;
    final t = _blend;
    if (t == 0 || _isStep(spline)) {
      _vector.setFrom(a);
      return;
    }
    final b = keys[_key + 1].value;
    _vector.setValues(
      a.x + (b.x - a.x) * t,
      a.y + (b.y - a.y) * t,
      a.z + (b.z - a.z) * t,
    );
  }

  void _sampleQuaternion(AnimationSpline<Quaternion> spline, double time) {
    final keys = spline.values;
    _locate(keys, time);
    final a = keys[_key].value;
    if (_blend == 0 || _isStep(spline)) {
      _quaternion.setFrom(a);
      return;
    }
    _slerp(a, keys[_key + 1].value, _blend);
  }

  // Same steps as flame_3d's QuaternionUtils.slerp, written into a scratch
  // quaternion.
  void _slerp(Quaternion q0, Quaternion q1, double t) {
    if (q0.x == q1.x && q0.y == q1.y && q0.z == q1.z && q0.w == q1.w) {
      _quaternion.setFrom(q0);
      return;
    }
    final dot = math.max<double>(
      -1,
      math.min<double>(
        1,
        q0.x * q1.x + q0.y * q1.y + q0.z * q1.z + q0.w * q1.w,
      ),
    );
    if (1 - dot.abs() < 10e-6) {
      _quaternion
        ..setValues(
          q0.x + (q1.x - q0.x) * t,
          q0.y + (q1.y - q0.y) * t,
          q0.z + (q1.z - q0.z) * t,
          q0.w + (q1.w - q0.w) * t,
        )
        ..normalize();
      return;
    }
    final angle = math.acos(dot.abs());
    final sign = dot >= 0 ? 1.0 : -1.0;
    final a = math.sin((1 - t) * angle);
    final b = math.sin(t * angle) * sign;
    final s = math.sin(angle);
    _quaternion.setValues(
      (q0.x * a + q1.x * b) / s,
      (q0.y * a + q1.y * b) / s,
      (q0.z * a + q1.z * b) / s,
      (q0.w * a + q1.w * b) / s,
    );
  }
}
