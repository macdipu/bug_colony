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

  static SpatialMaterial matte(Color color) =>
      SpatialMaterial(albedoColor: color, metallic: 0, roughness: 0.9);
}
