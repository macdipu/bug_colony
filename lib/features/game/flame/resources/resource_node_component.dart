import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/resources/resource_meshes.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:game_engine/game_engine.dart';

/// A resource pile that shrinks as workers carry it away.
class ResourceNodeComponent extends MeshComponent {
  ResourceNodeComponent({required this.node})
    : _start = node.amount,
      super(
        mesh: ResourceMeshes.pile(node.type),
        position: Vector3(node.pos.x + 0.5, 0, node.pos.y + 0.5),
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
