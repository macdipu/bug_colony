import 'package:material_ui/material_ui.dart';

/// Rendered image of a model (`assets/portraits/<id>.png`, made by
/// tool/branding/render_portraits.py). Falls back to [fallback] if the
/// image is missing, so a bad asset never breaks a screen.
class Portrait extends StatelessWidget {
  const Portrait({
    required this.id,
    required this.fallback,
    this.size = 40,
    this.color,
    super.key,
  });

  final String id;
  final IconData fallback;
  final double size;

  /// Tint for the fallback icon only.
  final Color? color;

  static String path(String id) => 'assets/portraits/$id.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path(id),
      width: size,
      height: size,
      errorBuilder: (_, _, _) => Icon(fallback, size: size, color: color),
    );
  }
}
