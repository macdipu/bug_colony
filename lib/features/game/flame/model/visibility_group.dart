import 'dart:ui';

import 'package:flame_3d/components.dart';

/// Holds 3D children that are shown and hidden often (soldier look,
/// carried items). flame_3d has no visibility flag, and a zero scale still
/// culls, sorts, skins and draws the model; skipping the subtree here costs
/// nothing while hidden.
class VisibilityGroup extends Component3D {
  VisibilityGroup({this.visible = true, super.children});

  /// Whether the children render. They keep updating either way, so an
  /// animation clock stays in step when the group shows again.
  bool visible;

  @override
  void renderTree(Canvas canvas) {
    if (visible) super.renderTree(canvas);
  }
}
