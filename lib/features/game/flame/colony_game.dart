import 'dart:async';
import 'dart:ui' show Color, Offset;

import 'package:bug_colony/features/game/cubit/build_cubit.dart';
import 'package:bug_colony/features/game/cubit/build_state.dart';
import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/ants/ants_layer.dart';
import 'package:bug_colony/features/game/flame/build/footprint_component.dart';
import 'package:bug_colony/features/game/flame/build/orders_layer.dart';
import 'package:bug_colony/features/game/flame/build/rooms_layer.dart';
import 'package:bug_colony/features/game/flame/camera/colony_camera.dart';
import 'package:bug_colony/features/game/flame/camera/iso_camera_rig.dart';
import 'package:bug_colony/features/game/flame/colony/brood_layer.dart';
import 'package:bug_colony/features/game/flame/colony/dust_layer.dart';
import 'package:bug_colony/features/game/flame/colony/flood_layer.dart';
import 'package:bug_colony/features/game/flame/colony/fog_layer.dart';
import 'package:bug_colony/features/game/flame/colony/mound_layer.dart';
import 'package:bug_colony/features/game/flame/colony/pulse_overlay.dart';
import 'package:bug_colony/features/game/flame/colony/pulse_wave.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/model/static_glb.dart';
import 'package:bug_colony/features/game/flame/predators/predators_layer.dart';
import 'package:bug_colony/features/game/flame/resources/resource_node_component.dart';
import 'package:bug_colony/features/game/flame/world/cell_highlight_component.dart';
import 'package:bug_colony/features/game/flame/world/colony_grid_component.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:bug_colony/features/game/flame/world/decor_layer.dart';
import 'package:bug_colony/features/game/flame/world/decor_scatter.dart';
import 'package:bug_colony/features/game/flame/world/spores_layer.dart';
import 'package:flame/flame.dart';
import 'package:flame_3d/camera.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:flame_3d/parser.dart';
import 'package:flame_3d/resources.dart';
import 'package:flutter/foundation.dart';
import 'package:game_engine/game_engine.dart';

/// The colony scene. Renders [SimulationCubit] state and turns gestures
/// into camera moves and cell selection; it never changes rules itself
/// (ADR-0001).
///
/// Gestures arrive from a Flutter `GestureDetector` around the game widget
/// (tap and scale together), not from Flame detectors.
class ColonyGame extends FlameGame3D<World3D, ColonyCamera> {
  ColonyGame({required this.cubit, required this.build})
    : super(
        world: World3D(),
        camera: ColonyCamera(
          rig: IsoCameraRig(
            boundsMin: Vector2(0, 0),
            boundsMax: Vector2(
              cubit.grid.width.toDouble(),
              cubit.grid.height.toDouble(),
            ),
          ),
        ),
      );

  final SimulationCubit cubit;
  final BuildCubit build;
  final FootprintComponent _footprint = FootprintComponent();
  late final OrdersLayer _orders = OrdersLayer(cubit: cubit);
  late final FloodLayer _flood = FloodLayer(cubit: cubit);
  late final MoundLayer _mounds = MoundLayer(cubit: cubit);
  late final FogLayer _fog = FogLayer(cubit: cubit);
  StreamSubscription<BuildState>? _buildSub;
  final CellHighlightComponent _highlight = CellHighlightComponent();
  late final AntsLayer _ants = AntsLayer(cubit: cubit);
  late final BroodLayer _brood = BroodLayer(cubit: cubit);
  late final PredatorsLayer _predators = PredatorsLayer(cubit: cubit);
  late final PulseOverlay _pulse = PulseOverlay(cubit: cubit);
  late final DustLayer _dust = DustLayer(cubit: cubit);
  late final PulseWave _wave = PulseWave(cubit: cubit);
  late final DecorLayer _decor = DecorLayer(cubit: cubit);
  late final RoomsLayer _rooms = RoomsLayer(cubit: cubit);
  final Component3D _level = _Group();

  /// Selected cell, for the HUD.
  final ValueNotifier<GridPos?> selectedCell = ValueNotifier(null);

  /// Smoothed frames per second, refreshed twice a second for the HUD.
  final ValueNotifier<double> fps = ValueNotifier(0);

  /// 3D draw calls in the last frame, refreshed with [fps] (M7.2 audit).
  int drawCount = 0;
  double _fpsAccum = 0;
  int _fpsFrames = 0;

  double _zoomStartDistance = 0;
  Model? _antModel;

  /// Generated pile model per resource type; missing ones use primitives.
  final Map<ResourceType, Model?> _pileModels = {};
  final List<ResourceNodeComponent> _nodes = [];

  /// True when ants use the generated GLB model, false for primitives.
  bool get glbAnts => _ants.model != null;

  /// Switches ant visuals (M1.5 comparison).
  void setGlbAnts({required bool enabled}) {
    _ants
      ..model = enabled ? _antModel : null
      ..rebuild();
  }

  @override
  Color backgroundColor() => ColonyPalette.backgroundFor(cubit.level.chapter);

  /// Loads a generated GLB, or null so the primitive stand-in is used: a
  /// bad asset never blocks the scene.
  static Future<Model?> _loadModel(String name) async {
    try {
      return await ModelParser.parse('models/$name.glb');
    } on Exception catch (e) {
      debugPrint('$name.glb failed to load: $e');
      return null;
    }
  }

  /// Triangles of a static GLB for baking (decor), or null if it fails.
  static Future<Geometry?> _loadShape(String name) async {
    try {
      return parseStaticGlb(
        await Flame.assets.readBinaryFile('models/$name.glb'),
      );
    } on Exception catch (e) {
      debugPrint('$name.glb failed to read: $e');
      return null;
    }
  }

  /// Material of a GLB's first surface: the shared palette material of the
  /// generated props, rooms and decor. Null if the GLB fails to load.
  static Future<Material?> _loadMaterial(String name) async =>
      (await _loadModel(name))?.nodes.values
          .map((n) => n.mesh)
          .nonNulls
          .firstOrNull
          ?.surfaces
          .firstOrNull
          ?.material;

  @override
  Future<void> onLoad() async {
    _antModel = await _loadModel('worker_ant');
    _ants
      ..model = _antModel
      ..soldierModel = await _loadModel('soldier_ant');
    _brood.queenModel = await _loadModel('queen_ant');
    _predators.model = await _loadModel('spider');
    _brood
      ..eggModel = await _loadModel('egg')
      ..larvaModel = await _loadModel('larva')
      ..pupaModel = await _loadModel('pupa');
    for (final type in ResourceType.values) {
      _pileModels[type] = await _loadModel('${type.name}_pile');
      final carried = await _loadModel('carried_${type.name}');
      if (carried != null) _ants.carriedModels[type] = carried;
    }
    _orders.scaffoldModel = await _loadModel('scaffold');
    for (final type in StructureType.values) {
      final name = RoomsLayer.modelName(type);
      final shape = await _loadShape(name);
      if (shape == null) continue;
      _rooms.shapes[type] = shape;
      // Room GLBs share one palette material, like decor; take it once.
      _rooms.material ??= await _loadMaterial(name);
    }
    for (final kind in DecorKind.values) {
      final shape = await _loadShape(kind.model);
      if (shape == null) continue;
      _decor.shapes[kind] = shape;
      // Every decor GLB carries the same palette material; take it once.
      _decor.material ??= await _loadMaterial(kind.model);
    }
    final cx = cubit.grid.width / 2;
    final cz = cubit.grid.height / 2;
    await world.addAll([
      // flame_3d tone-maps (Reinhard), so lights run brighter than 1.
      LightComponent.ambient(intensity: 1.6),
      // No directional light in flame_3d; a far, strong point light acts as
      // the sun and gives tops and sides different shading.
      LightComponent.point(
        position: Vector3(cx - 12, 30, cz + 18),
        intensity: 1800,
      ),
      _level,
      _decor,
      _rooms,
      _orders,
      _flood,
      _mounds,
      _fog,
      _pulse,
      _wave,
      _brood,
      _highlight..select(null, cubit.grid),
      _footprint..hide(),
      _ants,
      _predators,
      _dust,
    ]);
    await _buildLevel();
    _buildSub = build.stream.listen(_showBuildState);
  }

  /// Rebuilds terrain and resource piles from the cubit's current
  /// simulation (after a restart).
  Future<void> _buildLevel() async {
    _level.removeAll(_level.children);
    _nodes
      ..clear()
      ..addAll([
        for (final n in cubit.nodes)
          ResourceNodeComponent(node: n, model: _pileModels[n.type]),
      ]);
    await _level.addAll([
      ColonyGridComponent(grid: cubit.grid, chapter: cubit.level.chapter),
      ..._nodes,
      if (cubit.level.chapter == 2)
        SporesLayer(
          width: cubit.grid.width.toDouble(),
          depth: cubit.grid.height.toDouble(),
        ),
    ]);
  }

  /// Restarts the simulation from [factory], e.g. with another worker
  /// count for the stress test (M1.7).
  Future<void> restart(LevelSession Function() factory) async {
    cubit.restart(factory);
    _ants.rebuild();
    _decor.rebuild();
    _rooms.rebuild();
    _orders.rebuild();
    _flood.rebuild();
    _mounds.rebuild();
    _fog.rebuild();
    await _buildLevel();
  }

  /// Retries the current level from the start.
  Future<void> reset() async {
    cubit.reset();
    _ants.rebuild();
    _decor.rebuild();
    _rooms.rebuild();
    _orders.rebuild();
    _flood.rebuild();
    _mounds.rebuild();
    _fog.rebuild();
    await _buildLevel();
  }

  @override
  void update(double dt) {
    cubit.advance(dt);
    super.update(dt);
    final amounts = cubit.state.snapshot.nodeAmounts;
    for (final n in _nodes) {
      n.showAmount(amounts[n.node.id] ?? 0);
    }
    _fpsAccum += dt;
    _fpsFrames++;
    if (_fpsAccum >= 0.5) {
      drawCount = world.context.drawCount;
      fps.value = _fpsFrames / _fpsAccum;
      _fpsAccum = 0;
      _fpsFrames = 0;
    }
  }

  /// Sends the cell under [local] (game widget pixels) to the build tool.
  void handleTap(Offset local) {
    final cell = camera.cellAt(local.dx, local.dy);
    final valid = cell != null && cubit.grid.contains(cell) ? cell : null;
    selectedCell.value = valid;
    build.tapCell(valid);
  }

  void _showBuildState(BuildState s) {
    final structure = s.tool.structure;
    final cursor = s.cursor;
    if (structure != null && cursor != null) {
      _highlight.select(null, cubit.grid);
      _footprint.show(
        cursor,
        structure.width,
        structure.height,
        valid: s.issues.isEmpty,
        grid: cubit.grid,
      );
    } else {
      _footprint.hide();
      _highlight.select(cursor, cubit.grid);
    }
  }

  void handleScaleStart() {
    _zoomStartDistance = camera.rig.distance;
  }

  /// One finger pans; two fingers pan and pinch-zoom. [focal] is the
  /// gesture focal point in game widget pixels.
  void handleScaleUpdate(
    Offset focal,
    Offset focalDelta,
    double scale,
    int pointerCount,
  ) {
    final from = focal - focalDelta;
    camera.dragGround(from.dx, from.dy, focal.dx, focal.dy);
    if (pointerCount > 1 && scale > 0) {
      camera.rig.zoomTo(_zoomStartDistance / scale);
    }
  }

  /// Mouse wheel / trackpad zoom (web and desktop debugging).
  void handleScroll(double dy) {
    camera.rig.zoomTo(camera.rig.distance * (1 + dy * 0.001));
  }

  @override
  void onRemove() {
    unawaited(_buildSub?.cancel());
    selectedCell.dispose();
    fps.dispose();
    super.onRemove();
  }
}

/// Plain container so level pieces can be swapped as one group.
class _Group extends Component3D;
