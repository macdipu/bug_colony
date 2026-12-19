import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Rendered image of a model (`assets/portraits/<id>.png`, made by
/// tool/branding/render_portraits.py). Falls back to the painted
/// [fallback] glyph if the image is missing, so a bad asset never breaks a
/// screen.
class Portrait extends StatelessWidget {
  const Portrait({
    required this.id,
    required this.fallback,
    this.size = 40,
    this.backed = false,
    super.key,
  });

  final String id;

  /// Painted HUD icon shown when the image is missing (A5.2, M6.6).
  final HudGlyph fallback;
  final double size;

  /// Draws a light disc behind the image so dark art reads on dark panels.
  final bool backed;

  static String path(String id) => 'assets/portraits/$id.png';

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      path(id),
      width: size,
      height: size,
      errorBuilder: (_, _, _) => HudIcon(fallback, size: size),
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
