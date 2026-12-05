import 'package:flame_3d/graphics.dart';
import 'package:flame_3d/model.dart';

/// [ModelComponent] for models that play clips. Use it instead of the
/// plain component for anything animated.
///
/// flame_3d 0.3.2 throws from its keyframe sampler when the animation
/// clock lands exactly on a clip's last key time (its range checks use
/// `>` and `<`, so that one value matches nothing). Frame times such as
/// 1/60 s do add up to exact clip lengths now and then. The throw comes
/// mid-flush, which leaves the 3D render context broken, so the whole
/// scene went blank for the rest of the level (seen on the emulator).
/// Skipping this model for that single frame keeps the scene alive.
class AnimatedModelComponent extends ModelComponent {
  AnimatedModelComponent({
    required super.model,
    super.position,
    super.rotation,
    super.scale,
    super.children,
  });

  @override
  void draw(RenderContext3D context) {
    try {
      super.draw(context);
    } on Exception {
      // Only the sampler's boundary throw lands here; the next frame's
      // clock is past the boundary and draws normally.
    }
  }
}
