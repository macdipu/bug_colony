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

  /// Terrain overrides per chapter (A4.1, A4.2): the Mushroom Forest is
  /// damp and mossy, the Rocky Underground dry and grey. Materials not
  /// listed keep the backyard colour.
  static const Map<int, Map<GridMaterial, Color>> chapterGridColors = {
    2: {
      GridMaterial.grass: Color(0xFF5E8F4A),
      GridMaterial.grassAlt: Color(0xFF578744),
      GridMaterial.soilTop: Color(0xFF7A5A52),
      GridMaterial.soilTopAlt: Color(0xFF73554D),
      GridMaterial.soilSide: Color(0xFF56403A),
      GridMaterial.tunnel: Color(0xFF3E2C2A),
      GridMaterial.tunnelAlt: Color(0xFF392826),
    },
    3: {
      GridMaterial.grass: Color(0xFF9AA060),
      GridMaterial.grassAlt: Color(0xFF929858),
      GridMaterial.soilTop: Color(0xFF8A7B6A),
      GridMaterial.soilTopAlt: Color(0xFF837463),
      GridMaterial.soilSide: Color(0xFF62574A),
      GridMaterial.rockTop: Color(0xFFAAA8A2),
      GridMaterial.tunnel: Color(0xFF45403A),
      GridMaterial.tunnelAlt: Color(0xFF403B35),
    },
  };

  /// Backdrop behind the map per chapter: dark and low-saturation so the
  /// lit diorama stands out (the default was a flat black void).
  static Color backgroundFor(int chapter) => switch (chapter) {
    2 => const Color(0xFF2A2433),
    3 => const Color(0xFF2B2C30),
    _ => const Color(0xFF26301F),
  };

  /// Terrain colours for [chapter]. Deeper soil bands, the tunnel trail and
  /// the cliff strata are mixed from the chapter's own colours, so every
  /// palette gets them without listing them.
  static Map<GridMaterial, Color> gridColorsFor(int chapter) {
    final c = {...gridColors, ...?chapterGridColors[chapter]};
    Color mix(GridMaterial top, double t) =>
        Color.lerp(c[top], c[GridMaterial.soilSide], t)!;
    return {
      ...c,
      GridMaterial.soilTopMid: mix(GridMaterial.soilTop, 0.3),
      GridMaterial.soilTopMidAlt: mix(GridMaterial.soilTopAlt, 0.3),
      GridMaterial.soilTopDeep: mix(GridMaterial.soilTop, 0.6),
      GridMaterial.soilTopDeepAlt: mix(GridMaterial.soilTopAlt, 0.6),
      GridMaterial.tunnelTrail: Color.lerp(
        c[GridMaterial.tunnel],
        c[GridMaterial.soilTop],
        0.3,
      )!,
      GridMaterial.cliffUpper: Color.lerp(
        c[GridMaterial.soilSide],
        const Color(0xFF000000),
        0.12,
      )!,
      GridMaterial.cliffLower: Color.lerp(
        c[GridMaterial.soilSide],
        c[GridMaterial.rockSide],
        0.55,
      )!,
    };
  }

  static const Color antBody = Color(0xFF2B1D16);
  static const Color antLeg = Color(0xFF1C130E);
  static const Color highlight = Color(0x66FFE27A);
  static const Color shadow = Color(0x59000000);
  static const Color queenBody = Color(0xFF5A2E1A);
  static const Color egg = Color(0xFFF4EEDC);
  static const Color larva = Color(0xFFE8D9B0);
  static const Color pupa = Color(0xFFEDE3C8);
  static const Color dust = Color(0xFFB08458);
  static const Color spore = Color(0xCCF6E58C);
  static const Color pulse = Color(0x887FE0FF);

  /// Flood water, a sealed tunnel plug and a pending seal order (M9.1).
  static const Color water = Color(0xB03C82D2);
  static const Color seal = Color(0xE07A5A34);
  static const Color sealOrder = Color(0x9040B0E0);

  /// Marks the entrance a spider will use, where defenders wait (M9.4).
  static const Color guard = Color(0xA0E8503A);

  /// One-wide tunnel cells packed with ants: traffic slows here (M9.5).
  static const Color crowd = Color(0x90F0B030);

  /// Unexplored ground (M9.7): dark, almost opaque blocks over hidden cells.
  static const Color fog = Color(0xF0222838);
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
