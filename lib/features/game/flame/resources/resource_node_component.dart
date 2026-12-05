import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/resources/resource_meshes.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// A resource pile that shrinks as workers carry it away. Shows the
/// generated pile model when it loaded, else the primitive mesh.
class ResourceNodeComponent extends Component3D {
  ResourceNodeComponent({required this.node, Model? model})
    : _start = node.amount,
      super(
        position: Vector3(node.pos.x + 0.5, 0, node.pos.y + 0.5),
        // Stable per-cell turn so neighbouring piles do not look stamped.
        rotation: Quaternion.axisAngle(
          Vector3(0, 1, 0),
          ((node.pos.x * 7 + node.pos.y * 13) * 0.9) % (2 * math.pi),
        ),
        children: [
          if (model != null)
            ModelComponent(model: model)
          else
            MeshComponent(mesh: ResourceMeshes.pile(node.type)),
        ],
      );

  final ResourceNode node;
  final int _start;

  /// Updates the size from the snapshot's remaining [amount].
  void showAmount(int amount) {
    if (amount <= 0) {
      scale.setZero();
      return;
    }
    // Volume-ish: shrink with the cube root so small piles stay visible.
    final s = 0.35 + 0.65 * math.pow(amount / _start, 1 / 3);
    scale.setValues(s, s, s);
  }
}
