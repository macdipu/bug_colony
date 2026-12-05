import 'dart:math' as math;
import 'dart:ui';

import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:flame_3d/resources.dart';

/// Placeholder colours until the generated palette texture (asset task A0.5)
/// replaces them. Matte: metallic 0 so the PBR shader does not look plastic.
class ColonyPalette {
  ColonyPalette._();

  static const Map<GridMaterial, Color> gridColors = {
    GridMaterial.grass: Color(0xFF7DB548),
    GridMaterial.grassAlt: Color(0xFF74AA42),
    GridMaterial.soilTop: Color(0xFF9A6B43),
    GridMaterial.soilTopAlt: Color(0xFF92643E),
    GridMaterial.soilSide: Color(0xFF6E4A2E),
    GridMaterial.rockTop: Color(0xFF9C9A94),
    GridMaterial.rockSide: Color(0xFF75736E),
    GridMaterial.tunnel: Color(0xFF4A3424),
    GridMaterial.tunnelAlt: Color(0xFF443020),
    GridMaterial.room: Color(0xFFC79A5E),
    GridMaterial.roomAlt: Color(0xFFBE9157),
  };

  static const Color antBody = Color(0xFF2B1D16);
  static const Color antLeg = Color(0xFF1C130E);
  static const Color highlight = Color(0x66FFE27A);
  static const Color shadow = Color(0x59000000);
  static const Color queenBody = Color(0xFF5A2E1A);
  static const Color egg = Color(0xFFF4EEDC);
  static const Color larva = Color(0xFFE8D9B0);
  static const Color dust = Color(0xFFB08458);
  static const Color spider = Color(0xFF24202A);
  static const Color spiderMark = Color(0xFFB8432E);

  /// Matte lit material. Colours here are authored in sRGB; flame_3d's
  /// shader works in linear space and gamma-corrects at the end, so convert.
  static SpatialMaterial matte(Color color) => SpatialMaterial(
    albedoColor: toLinear(color),
    metallic: 0,
    roughness: 0.9,
  );

  /// Unlit (overlay) material; alpha blends premultiplied.
  static UnlitMaterial overlay(Color color) => UnlitMaterial(
    albedoColor: Color.from(
      alpha: color.a,
      red: color.r * color.a,
      green: color.g * color.a,
      blue: color.b * color.a,
    ),
  );

  static Color toLinear(Color c) =>
      Color.from(alpha: c.a, red: _lin(c.r), green: _lin(c.g), blue: _lin(c.b));

  static double _lin(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}
