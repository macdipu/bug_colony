import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Rendered image of a model (`assets/portraits/<id>.png`, made by
/// tool/branding/render_portraits.py). Falls back to [fallbackGlyph] (a
/// painted icon) or else [fallback] if the image is missing, so a bad asset
/// never breaks a screen.
class Portrait extends StatelessWidget {
  const Portrait({
    required this.id,
    required this.fallback,
    this.fallbackGlyph,
    this.size = 40,
    this.backed = false,
    this.color,
    super.key,
  });

  final String id;
  final IconData fallback;

  /// Painted HUD icon used instead of [fallback] when set (A5.2).
  final HudGlyph? fallbackGlyph;
  final double size;

  /// Draws a light disc behind the image so dark art reads on dark panels.
  final bool backed;

  /// Tint for the fallback icon only.
  final Color? color;

  static String path(String id) => 'assets/portraits/$id.png';

  @override
  Widget build(BuildContext context) {
    final glyph = fallbackGlyph;
    final image = Image.asset(
      path(id),
      width: size,
      height: size,
      errorBuilder: (_, _, _) => glyph == null
          ? Icon(fallback, size: size, color: color)
          : HudIcon(glyph, size: size),
    );
    if (!backed) return image;
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFF1DDB8),
      ),
      child: image,
    );
  }
}
