import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:bug_colony/features/game/flame/ants/ant_model_component.dart';
import 'package:bug_colony/features/game/flame/model/model_socket.dart';
import 'package:bug_colony/features/game/flame/model/socket_anchor.dart';
import 'package:flame_3d/core.dart';
import 'package:flame_3d/model.dart';
// The interpolation enum is not exported; tests build splines by hand.
import 'package:flame_3d/src/parser/gltf/animation_interpolation.dart';
import 'package:flutter_test/flutter_test.dart';

ModelNode _node(int index, String name, int? parent, Matrix4 transform) =>
    ModelNode(
      name: name,
      nodeIndex: index,
      parentNodeIndex: parent,
      transform: transform,
      mesh: null,
      joints: {},
    );

Quaternion _axisAngle(Vector3 axis, double angle) =>
    Quaternion.axisAngle(axis, angle);

/// Rig, thorax, head and socket like the ant GLBs, plus a sibling leg.
Model _model({bool withSocket = true, List<ModelAnimation>? animations}) {
  final socketRest = Matrix4.compose(
    Vector3(0, 0.17, -0.03),
    _axisAngle(Vector3(1, 0, 0), math.pi / 2),
    Vector3.all(1),
  );
  return Model(
    nodes: {
      0: _node(0, 'rig', null, Matrix4.identity()),
      1: _node(
        1,
        'thorax',
        0,
        Matrix4.compose(
          Vector3(-0.04, 0.13, 0),
          Quaternion(-0.5, -0.5, -0.5, 0.5),
          Vector3.all(1),
        ),
      ),
      2: _node(
        2,
        'head',
        1,
        Matrix4.compose(
          Vector3(0, 0.1, 0.015),
          _axisAngle(Vector3(0, 0, 1), 0.1),
          Vector3.all(1),
        ),
      ),
      if (withSocket) 3: _node(3, AntSockets.mandible, 2, socketRest),
      4: _node(4, 'leg', 1, Matrix4.translationValues(0.03, 0.08, 0)),
    },
    animations: animations ?? [_walk(), _carry()],
  );
}

AnimationController<dynamic> _translation(
  List<double> times,
  List<Vector3> values, [
  AnimationInterpolation interpolation = AnimationInterpolation.linear,
]) => AnimationController(
  animation: TranslationAnimationSpline.from(
    interpolation: interpolation,
    times: times,
    values: values,
  ),
);

AnimationController<dynamic> _rotation(
  List<double> times,
  List<Quaternion> values, [
  AnimationInterpolation interpolation = AnimationInterpolation.linear,
]) => AnimationController(
  animation: RotationAnimationSpline.from(
    interpolation: interpolation,
    times: times,
    values: values,
  ),
);

AnimationController<dynamic> _scale(List<double> times, List<Vector3> values) =>
    AnimationController(
      animation: ScaleAnimationSpline.from(
        interpolation: AnimationInterpolation.step,
        times: times,
        values: values,
      ),
    );

/// Thorax bobs and rocks, head nods; channel order as Blender exports it.
ModelAnimation _walk() => ModelAnimation(
  name: AntClips.walk,
  nodes: {
    1: NodeAnimation(
      channels: [
        _translation(
          [0, 0.25, 0.5],
          [
            Vector3(-0.04, 0.13, 0),
            Vector3(-0.04, 0.15, 0.01),
            Vector3(-0.04, 0.13, 0),
          ],
        ),
        _rotation(
          [0, 0.5],
          [
            Quaternion(-0.5, -0.5, -0.5, 0.5),
            Quaternion(-0.5, -0.5, -0.5, 0.5) *
                _axisAngle(Vector3(0, 1, 0), 0.3),
          ],
          AnimationInterpolation.step,
        ),
        _scale([0, 0.5], [Vector3.all(1), Vector3.all(1)]),
      ],
    ),
    2: NodeAnimation(
      channels: [
        _translation(
          [0, 0.5],
          [Vector3(0, 0.1, 0.015), Vector3(0, 0.1, 0.015)],
          AnimationInterpolation.step,
        ),
        _rotation(
          [0, 0.2, 0.5],
          [
            _axisAngle(Vector3(0, 0, 1), 0.1),
            _axisAngle(Vector3(0, 0, 1), -0.4),
            _axisAngle(Vector3(1, 0, 0), 0.2),
          ],
        ),
        _scale([0, 0.5], [Vector3.all(1), Vector3.all(1)]),
      ],
    ),
  },
);

/// Longer clip that only lifts the head.
ModelAnimation _carry() => ModelAnimation(
  name: AntClips.carry,
  nodes: {
    2: NodeAnimation(
      channels: [
        _rotation(
          [0, 0.8],
          [
            _axisAngle(Vector3(0, 0, 1), 0.35),
            _axisAngle(Vector3(0, 0, 1), 0.2),
          ],
        ),
      ],
    ),
  },
);

/// What flame_3d itself draws the node with at [clock].
Matrix4 _flamePose(Model model, ModelAnimation? clip, double clock, int node) {
  final state = AnimationState()
    ..startAnimation(clip)
    ..clock = clock;
  return model.processNodes(state)[node]!.combinedTransform;
}

void _expectMatrix(Matrix4 actual, Matrix4 expected) {
  for (var i = 0; i < 16; i++) {
    expect(actual.storage[i], closeTo(expected.storage[i], 1e-5), reason: '$i');
  }
}

class _FakeSource implements SocketSource {
  Matrix4? pose;
  int calls = 0;

  @override
  bool sampleSocket(Matrix4 out) {
    calls++;
    final pose = this.pose;
    if (pose == null) return false;
    out.setFrom(pose);
    return true;
  }
}

void main() {
  group('ModelSocket', () {
    test('find returns null when the node is missing', () {
      expect(
        ModelSocket.find(_model(withSocket: false), AntSockets.mandible),
        isNull,
      );
      expect(ModelSocket.find(_model(), 'socket_tail'), isNull);
    });

    test('rest pose is the parent chain product', () {
      final model = _model();
      final out = Matrix4.zero();
      ModelSocket.find(model, AntSockets.mandible)!.sampleInto(null, 0, out);
      _expectMatrix(out, _flamePose(model, null, 0, 3));
    });

    test('matches flame_3d node processing through a clip', () {
      final model = _model();
      final socket = ModelSocket.find(model, AntSockets.mandible)!;
      final out = Matrix4.zero();
      for (final clip in model.animations) {
        // flame_3d throws on the exact last key, so stop short of it.
        for (var t = 0.0; t < clip.lastTime; t += 0.037) {
          socket.sampleInto(clip, t, out);
          _expectMatrix(out, _flamePose(model, clip, t, 3));
        }
      }
    });

    test('the last key time holds the last pose instead of throwing', () {
      final model = _model();
      final clip = model.animations.first;
      final out = Matrix4.zero();
      ModelSocket.find(
        model,
        AntSockets.mandible,
      )!.sampleInto(clip, clip.lastTime, out);
      // Past the end flame_3d clamps to the last keys; the end key matches.
      _expectMatrix(out, _flamePose(model, clip, clip.lastTime + 1e-9, 3));
    });
  });

  group('AntModelComponent socket', () {
    test('reports no socket for a model without one', () {
      final ant = AntModelComponent(model: _model(withSocket: false));
      expect(ant.hasSocket, isFalse);
      expect(ant.sampleSocket(Matrix4.zero()), isFalse);
    });

    test('rest pose keeps items upright at the socket position', () {
      final model = _model();
      final ant = AntModelComponent(model: model);
      final out = Matrix4.zero();
      expect(ant.hasSocket, isTrue);
      expect(ant.sampleSocket(out), isTrue);
      final rest = _flamePose(model, null, 0, 3);
      expect(
        out.getTranslation().distanceTo(rest.getTranslation()),
        lessThan(1e-5),
      );
      _expectMatrix(
        Matrix4.identity()..setRotation(out.getRotation()),
        Matrix4.identity(),
      );
    });

    test('follows the animated socket with its twin clock', () {
      final model = _model();
      final ant = AntModelComponent(model: model, playbackRate: 1.7)
        ..play(AntClips.walk);
      final walk = model.animations.first;
      final out = Matrix4.zero();
      final restInverse = Matrix4.identity()
        ..setRotation(_flamePose(model, null, 0, 3).getRotation())
        ..transpose();
      var clock = 0.0;
      for (var frame = 0; frame < 40; frame++) {
        ant.update(1 / 60);
        clock += 1 / 60 * 1.7;
        while (clock > walk.lastTime) {
          clock -= walk.lastTime;
        }
        ant.sampleSocket(out);
        _expectMatrix(
          out,
          _flamePose(model, walk, clock, 3)..multiply(restInverse),
        );
      }
      // Switching clips keeps the clock running, like flame_3d.
      ant
        ..playbackRate = 1
        ..play(AntClips.carry)
        ..update(0.1);
      clock += 0.1;
      ant.sampleSocket(out);
      _expectMatrix(
        out,
        _flamePose(model, model.animations[1], clock, 3)..multiply(restInverse),
      );
    });

    test('includes the model component transform', () {
      final ant = AntModelComponent(model: _model());
      final out = Matrix4.zero();
      ant.sampleSocket(out);
      final local = out.getTranslation();
      ant.position.setValues(1, 2, 3);
      ant.sampleSocket(out);
      expect(
        out.getTranslation().distanceTo(local + Vector3(1, 2, 3)),
        lessThan(1e-5),
      );
    });
  });

  for (final ant in ['worker_ant', 'soldier_ant']) {
    test('$ant GLB exports the mandible socket on the head bone', () {
      // The asset side of the contract (tool/models/assets/$ant.py).
      expect(
        _glbParents('assets/models/$ant.glb')[AntSockets.mandible],
        'head',
      );
    });
  }

  group('SocketAnchor', () {
    final fallback = Vector3(0.27, 0.12, 0);

    test('starts at the fallback and stays there without a source', () {
      final anchor = SocketAnchor(fallback: fallback);
      expect(anchor.position, fallback);
      anchor.update(0.016);
      expect(anchor.position, fallback);
    });

    test('falls back when the source has no socket', () {
      final source = _FakeSource();
      final anchor = SocketAnchor(fallback: fallback)
        ..source = source
        ..update(0.016);
      expect(source.calls, 1);
      expect(anchor.position, fallback);
      expect(anchor.rotation.w, 1);
    });

    test('copies the socket translation and rotation', () {
      final turn = _axisAngle(Vector3(0, 0, 1), 0.4);
      final source = _FakeSource()
        ..pose = Matrix4.compose(Vector3(0.3, 0.1, 0.02), turn, Vector3.all(1));
      final anchor = SocketAnchor(fallback: fallback)
        ..source = source
        ..update(0.016);
      expect(
        anchor.position.distanceTo(Vector3(0.3, 0.1, 0.02)),
        lessThan(1e-5),
      );
      final r = anchor.rotation;
      expect(
        (r.x * turn.x + r.y * turn.y + r.z * turn.z + r.w * turn.w).abs(),
        closeTo(1, 1e-5),
      );

      // Losing the socket (soldier without one) returns to the fallback.
      source.pose = null;
      anchor.update(0.016);
      expect(anchor.position, fallback);
      expect(anchor.rotation.w, 1);
    });

    test('does not sample while inactive', () {
      final source = _FakeSource()..pose = Matrix4.translationValues(1, 1, 1);
      final anchor = SocketAnchor(fallback: fallback)
        ..source = source
        ..active = false
        ..update(0.016);
      expect(source.calls, 0);
      expect(anchor.position, fallback);
    });
  });
}

/// Node names of a GLB and each node's parent name, read from its JSON.
Map<String, String?> _glbParents(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  final length = data.getUint32(12, Endian.little);
  final json = jsonDecode(
    utf8.decode(bytes.sublist(20, 20 + length)),
  ) as Map<String, dynamic>;
  final nodes = (json['nodes'] as List<dynamic>).cast<Map<String, dynamic>>();
  final parents = <String, String?>{};
  for (final node in nodes) {
    parents.putIfAbsent(node['name'] as String, () => null);
    for (final child in (node['children'] as List<dynamic>? ?? const [])) {
      parents[nodes[child as int]['name'] as String] = node['name'] as String;
    }
  }
  return parents;
}
