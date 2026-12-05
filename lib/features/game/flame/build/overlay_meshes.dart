import 'dart:ui';

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';

/// Shared translucent overlay meshes. Each covers one cell (0..1 on X and
/// Z); scale them for bigger footprints.
class OverlayMeshes {
  OverlayMeshes._();

  static const Color valid = Color(0x7040D060);
  static const Color invalid = Color(0x80E04040);
  static const Color digOrder = Color(0x90F0A020);
  static const Color site = Color(0x704A90E0);

  static final Mesh validFill = _quad(valid);
  static final Mesh invalidFill = _cross(invalid);
  static final Mesh digMarker = _quad(digOrder, inset: 0.12);
  static final Mesh siteFill = _quad(site);

  static Mesh _quad(Color color, {double inset = 0.03}) {
    final g = Geometry()
      ..addQuad(
        Vector3(inset, 0, inset),
        Vector3(1 - inset, 0, inset),
        Vector3(1 - inset, 0, 1 - inset),
        Vector3(inset, 0, 1 - inset),
        Vector3(0, 1, 0),
      );
    return Mesh()..addSurface(g.toSurface(ColonyPalette.overlay(color)));
  }

  /// Fill plus an X, so "invalid" reads without relying on red alone.
  static Mesh _cross(Color color) {
    const w = 0.08;
    final up = Vector3(0, 1, 0);
    final g = Geometry()
      ..addQuad(
        Vector3(0.03, 0, 0.03),
        Vector3(0.97, 0, 0.03),
        Vector3(0.97, 0, 0.97),
        Vector3(0.03, 0, 0.97),
        up,
      )
      ..addQuad(
        Vector3(0, 0.002, w),
        Vector3(w, 0.002, 0),
        Vector3(1, 0.002, 1 - w),
        Vector3(1 - w, 0.002, 1),
        up,
      )
      ..addQuad(
        Vector3(1 - w, 0.002, 0),
        Vector3(1, 0.002, w),
        Vector3(w, 0.002, 1),
        Vector3(0, 0.002, 1 - w),
        up,
      );
    return Mesh()..addSurface(g.toSurface(ColonyPalette.overlay(color)));
  }
}
