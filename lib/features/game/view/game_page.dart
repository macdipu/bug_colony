import 'dart:async';
import 'dart:math' as math;

import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_icon_button.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/ads/ads_service.dart';
import 'package:bug_colony/features/ads/widgets/supply_drop_button.dart';
import 'package:bug_colony/features/analytics/analytics_event.dart';
import 'package:bug_colony/features/analytics/analytics_log.dart';
import 'package:bug_colony/features/analytics/analytics_service.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/audio/sound_cues.dart';
import 'package:bug_colony/features/game/cubit/build_cubit.dart';
import 'package:bug_colony/features/game/cubit/build_state.dart';
import 'package:bug_colony/features/game/cubit/build_tool.dart';
import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/cubit/simulation_state.dart';
import 'package:bug_colony/features/game/flame/colony_game.dart';
import 'package:bug_colony/features/game/level/prototype_level.dart';
import 'package:bug_colony/features/game/widgets/advice_banner.dart';
import 'package:bug_colony/features/game/widgets/briefing_card.dart';
import 'package:bug_colony/features/game/widgets/build_toolbar.dart';
import 'package:bug_colony/features/game/widgets/hint_banner.dart';
import 'package:bug_colony/features/game/widgets/objectives_panel.dart';
import 'package:bug_colony/features/game/widgets/priority_panel.dart';
import 'package:bug_colony/features/game/widgets/prototype_hud.dart';
import 'package:bug_colony/features/game/widgets/pulse_button.dart';
import 'package:bug_colony/features/game/widgets/rain_overlay.dart';
import 'package:bug_colony/features/game/widgets/resource_bar.dart';
import 'package:bug_colony/features/game/widgets/result_overlay.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:flame/game.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// One level attempt. [levels] and [index] let the result card offer
/// "Next" without going back to the level list.
class GamePage extends StatelessWidget {
  const GamePage({
    required this.levels,
    required this.index,
    this.sandbox = false,
    super.key,
  });

  /// The sandbox (M1 stress test): worker presets, no objectives card.
  factory GamePage.sandbox({Key? key}) => GamePage(
    levels: [PrototypeLevel.definition()],
    index: 0,
    sandbox: true,
    key: key,
  );

  final List<LevelDefinition> levels;
  final int index;
  final bool sandbox;

  LevelDefinition get level => levels[index];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        // Upgrades apply to campaign levels; the sandbox stays plain.
        final upgrades = sandbox
            ? const <Upgrade, int>{}
            : context.read<ProgressCubit>().state.upgrades;
        return SimulationCubit(() => LevelSession(level, upgrades: upgrades));
      },
      child: BlocProvider(
        create: (context) => BuildCubit(context.read<SimulationCubit>()),
        child: GameView(page: this),
      ),
    );
  }
}

class GameView extends StatefulWidget {
  const GameView({required this.page, super.key});

  final GamePage page;

  @override
  State<GameView> createState() => _GameViewState();
}

/// Height kept free above the bottom edge for the toolbar row (chips plus
/// the build message line), so the top-left stack never covers it.
const double _bottomBar = 104;

/// Under this width the bottom HUD stacks Pulse above the build toolbar.
bool _narrowHud(double width) => width < 720;

/// Extra height the stacked Pulse button takes on narrow phones (button
/// plus gap). 58 cut off the last hint line on a 640 dp phone.
const double _pulseRow = 44;

class _GameViewState extends State<GameView> {
  // Created once so rebuilds never restart the game.
  late final ColonyGame _game = ColonyGame(
    cubit: context.read<SimulationCubit>(),
    build: context.read<BuildCubit>(),
  );

  SimSnapshot? _lastSnapshot;

  /// Campaign levels open paused behind the briefing card.
  late bool _briefing = !widget.page.sandbox;

  @override
  void initState() {
    super.initState();
    context.read<SimulationCubit>().speed = context
        .read<SettingsCubit>()
        .state
        .speed;
    if (_briefing) context.read<SimulationCubit>().togglePause();
    _audio = context.read<AudioService>();
  }

  @override
  void dispose() {
    // Back to calm music when leaving mid-attack.
    _audio.music(MusicTrack.colony);
    super.dispose();
  }

  late final AudioService _audio;

  void _logOutcome(BuildContext context, SimulationState s) {
    if (widget.page.sandbox) return;
    final analytics = context.read<AnalyticsService>();
    final id = widget.page.level.id;
    switch (s.outcome) {
      case LevelWon(:final stars):
        analytics.record(
          AnalyticsKind.levelWin,
          levelId: id,
          seconds: s.seconds,
          stars: stars,
        );
      case LevelLost():
        analytics.record(
          AnalyticsKind.levelFail,
          levelId: id,
          seconds: s.seconds,
        );
      case LevelRunning():
        break;
    }
  }

  void _retry() {
    if (!widget.page.sandbox) {
      context.read<AnalyticsService>().record(
        AnalyticsKind.levelRetry,
        levelId: widget.page.level.id,
        seconds: context.read<SimulationCubit>().state.seconds,
      );
    }
    unawaited(_game.reset());
  }

  /// True while a rewarded ad is loading or on screen.
  bool _adBusy = false;

  void _start() {
    setState(() => _briefing = false);
    if (!widget.page.sandbox) {
      context.read<AnalyticsService>().record(
        AnalyticsKind.levelStart,
        levelId: widget.page.level.id,
      );
    }
    context.read<SimulationCubit>().togglePause();
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioService>();
    return MultiBlocListener(
      listeners: [
        BlocListener<SimulationCubit, SimulationState>(
          // Save on a win only (M5.2); losing or quitting never writes.
          listenWhen: (a, b) => a.outcome is! LevelWon && b.outcome is LevelWon,
          listener: (context, s) {
            if (widget.page.sandbox) return;
            unawaited(
              context.read<ProgressCubit>().recordWin(
                widget.page.level,
                (s.outcome as LevelWon).stars,
              ),
            );
          },
        ),
        BlocListener<SimulationCubit, SimulationState>(
          listenWhen: (a, b) => a.snapshot != b.snapshot,
          listener: (context, s) {
            final prev = _lastSnapshot;
            _lastSnapshot = s.snapshot;
            // A restart rewinds the clock; no cues across attempts.
            if (prev == null || s.snapshot.tick <= prev.tick) return;
            final cues = soundCues(prev, s.snapshot)..forEach(audio.play);
            if (cues.contains(Sfx.bite)) audio.vibrate();
          },
        ),
        BlocListener<SimulationCubit, SimulationState>(
          listenWhen: (a, b) => a.outcome != b.outcome,
          listener: (context, s) {
            _logOutcome(context, s);
            switch (s.outcome) {
              case LevelWon():
                audio.play(Sfx.win);
              case LevelLost():
                audio
                  ..play(Sfx.lose)
                  ..vibrate();
              case LevelRunning():
                break;
            }
          },
        ),
        BlocListener<SimulationCubit, SimulationState>(
          listenWhen: (a, b) =>
              a.snapshot.predators.isEmpty != b.snapshot.predators.isEmpty,
          listener: (context, s) => audio.music(
            s.snapshot.predators.isEmpty
                ? MusicTrack.colony
                : MusicTrack.danger,
          ),
        ),
      ],
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Listener(
            onPointerSignal: (e) {
              if (e is PointerScrollEvent) _game.handleScroll(e.scrollDelta.dy);
            },
            child: GestureDetector(
              onTapUp: (d) => _game.handleTap(d.localPosition),
              onScaleStart: (_) => _game.handleScaleStart(),
              onScaleUpdate: (d) => _game.handleScaleUpdate(
                d.localFocalPoint,
                d.focalPointDelta,
                d.scale,
                d.pointerCount,
              ),
              child: GameWidget(game: _game),
            ),
          ),
          if (widget.page.level.flood != null)
            BlocBuilder<SimulationCubit, SimulationState>(
              buildWhen: (a, b) =>
                  a.snapshot.floodPhase != b.snapshot.floodPhase,
              builder: (context, s) =>
                  RainOverlay(phase: s.snapshot.floodPhase),
            ),
          SafeArea(
            child: Stack(
              children: [
                if (!widget.page.sandbox)
                  LayoutBuilder(
                    builder: (context, box) => Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        // Hints sit under the objectives: centred at the top
                        // they ran under the resource bar (seen on the
                        // emulator). The stack stops above the toolbar row
                        // and scrolls on short phones (seen at 360 dp).
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: math.max(
                              0,
                              box.maxHeight -
                                  _bottomBar -
                                  (_narrowHud(box.maxWidth) ? _pulseRow : 0),
                            ),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BlocBuilder<SimulationCubit, SimulationState>(
                                  buildWhen: (a, b) =>
                                      a.primary != b.primary ||
                                      a.optional != b.optional ||
                                      colonyStage(a.snapshot) !=
                                          colonyStage(b.snapshot) ||
                                      a.seconds.floor() != b.seconds.floor(),
                                  builder: (context, s) => ObjectivesPanel(
                                    level: widget.page.level,
                                    primary: s.primary,
                                    optional: s.optional,
                                    seconds: s.seconds,
                                    stage: colonyStage(s.snapshot),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                BlocBuilder<SimulationCubit, SimulationState>(
                                  buildWhen: (a, b) => a.advice != b.advice,
                                  builder: (context, s) =>
                                      AdviceBanner(advice: s.advice),
                                ),
                                const SizedBox(height: 6),
                                HintBanner(hints: widget.page.level.hints),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (widget.page.sandbox)
                  Align(
                    alignment: Alignment.topLeft,
                    child: ListenableBuilder(
                      listenable: Listenable.merge([
                        _game.fps,
                        _game.selectedCell,
                      ]),
                      builder: (context, _) => PrototypeHud(
                        fps: _game.fps.value,
                        draws: _game.drawCount,
                        stage: colonyStage(
                          context.read<SimulationCubit>().state.snapshot,
                        ).label,
                        antCount: context
                            .read<SimulationCubit>()
                            .state
                            .snapshot
                            .workers
                            .length,
                        selectedCell: _game.selectedCell.value,
                        onAntCount: (n) async {
                          await _game.restart(
                            () => PrototypeLevel.session(workers: n),
                          );
                          setState(() {});
                        },
                        glbAnts: _game.glbAnts,
                        onGlbAnts: (on) =>
                            setState(() => _game.setGlbAnts(enabled: on)),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BlocBuilder<SimulationCubit, SimulationState>(
                          buildWhen: (a, b) =>
                              a.snapshot.inventory != b.snapshot.inventory,
                          builder: (context, s) =>
                              ResourceBar(inventory: s.snapshot.inventory),
                        ),
                        const SizedBox(width: 4),
                        GameIconButton(
                          key: const Key('pause_button'),
                          glyph: HudGlyph.pause,
                          tooltip: 'Pause',
                          onPressed: context
                              .read<SimulationCubit>()
                              .togglePause,
                        ),
                      ],
                    ),
                  ),
                ),
                // Toolbar and Pulse share one row that stops short of the
                // priority panel, so on a 640 dp wide phone the toolbar
                // scrolls instead of sliding under Pulse (seen at 360 dp).
                // Under 720 dp wide Pulse sits above the toolbar instead, or
                // only two chips fit (seen on a 592 dp Android 11 phone).
                LayoutBuilder(
                  builder: (context, box) => Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        8,
                        8,
                        PriorityPanel.outerWidth + 16,
                        8,
                      ),
                      child: Flex(
                        direction: _narrowHud(box.maxWidth)
                            ? Axis.vertical
                            : Axis.horizontal,
                        // Vertical: Pulse (last child) goes on top.
                        verticalDirection: _narrowHud(box.maxWidth)
                            ? VerticalDirection.up
                            : VerticalDirection.down,
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: _narrowHud(box.maxWidth)
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: BlocBuilder<BuildCubit, BuildState>(
                              builder: (context, s) => BuildToolbar(
                                tools: [
                                  for (final t in BuildTool.values)
                                    if (t == BuildTool.seal
                                        ? widget.page.level.flood != null
                                        : t.structure == null ||
                                              widget.page.level.structures
                                                  .contains(t.structure))
                                      t,
                                ],
                                sealCost: widget.page.level.flood?.sealCost,
                                tool: s.tool,
                                message: s.message,
                                messageIsError: s.issues.isNotEmpty,
                                onTool: context.read<BuildCubit>().selectTool,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8, height: 6),
                          BlocBuilder<SimulationCubit, SimulationState>(
                            buildWhen: (a, b) =>
                                _secs(a.snapshot.pulseCooldown) !=
                                    _secs(b.snapshot.pulseCooldown) ||
                                _secs(a.snapshot.boostTicksLeft) !=
                                    _secs(b.snapshot.boostTicksLeft) ||
                                a.supplyUsed != b.supplyUsed ||
                                a.outcome.runtimeType != b.outcome.runtimeType,
                            builder: (context, s) {
                              final cubit = context.read<SimulationCubit>();
                              final offerSupply =
                                  context.read<AdsService>().available &&
                                  !s.supplyUsed &&
                                  s.outcome is LevelRunning;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PulseButton(
                                    cooldownSeconds: _secs(
                                      s.snapshot.pulseCooldown,
                                    ),
                                    boostSeconds: _secs(
                                      s.snapshot.boostTicksLeft,
                                    ),
                                    foodCost: cubit.pulseFoodCost,
                                    onPressed: () => _pulse(cubit),
                                  ),
                                  if (offerSupply) ...[
                                    const SizedBox(width: 8),
                                    SupplyDropButton(
                                      food: cubit.supplyFood,
                                      onPressed: _adBusy
                                          ? null
                                          : () => unawaited(_supply(cubit)),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: BlocBuilder<SimulationCubit, SimulationState>(
                    buildWhen: (a, b) => a.priorities != b.priorities,
                    builder: (context, s) => PriorityPanel(
                      priorities: s.priorities,
                      explore: widget.page.level.fog != null,
                      onChanged: (c, v) =>
                          context.read<SimulationCubit>().setShare(
                            c,
                            v,
                            widget.page.level.fog != null
                                ? PriorityPanel.categoriesWithExplore
                                : PriorityPanel.categories,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          BlocBuilder<SimulationCubit, SimulationState>(
            buildWhen: (a, b) => a.paused != b.paused || a.outcome != b.outcome,
            builder: (context, s) {
              if (s.outcome is! LevelRunning) {
                return ResultOverlay(
                  outcome: s.outcome,
                  onRetry: _retry,
                  onLevels: () => Navigator.of(context).maybePop(),
                  onNext: _hasNext ? _openNext : null,
                );
              }
              if (_briefing) {
                return BriefingCard(level: widget.page.level, onStart: _start);
              }
              if (s.paused) return _PauseOverlay(onLevels: _leave);
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  /// Whole seconds, rounded up, for countdown labels.
  int _secs(int ticks) {
    final tps = context.read<SimulationCubit>().ticksPerSecond;
    return (ticks + tps - 1) ~/ tps;
  }

  /// Plays a rewarded ad with the game paused; food arrives only if the
  /// ad network reports the reward (CLAUDE.md §5).
  Future<void> _supply(SimulationCubit cubit) async {
    final ads = context.read<AdsService>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adBusy = true);
    final pausedHere = !cubit.state.paused;
    if (pausedHere) cubit.togglePause();
    final rewarded = await ads.showRewarded(AdPlacement.supplyDrop);
    if (!mounted) return;
    if (pausedHere && cubit.state.paused) cubit.togglePause();
    setState(() => _adBusy = false);
    final granted = rewarded && cubit.supplyDrop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            granted
                ? '+${cubit.supplyFood} food delivered'
                : 'No reward: the ad did not finish',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _pulse(SimulationCubit cubit) {
    final result = cubit.pulse();
    if (result.ok) context.read<AudioService>().play(Sfx.pulse);
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final report = result.report;
    final text = switch (result.issue) {
      PulseIssue.cannotAfford => 'Pulse needs ${cubit.pulseFoodCost} food',
      PulseIssue.coolingDown => 'Pulse is recharging',
      null =>
        report!.cutOff.isEmpty &&
                report.blockedDigs.isEmpty &&
                report.idleWorkers == 0
            ? 'Colony healthy. Workers boosted!'
            : [
                if (report.cutOff.isNotEmpty)
                  '${report.cutOff.length} room(s) cut off',
                if (report.blockedDigs.isNotEmpty)
                  '${report.blockedDigs.length} dig order(s) unreachable',
                if (report.idleWorkers > 0) '${report.idleWorkers} idle',
              ].join(' · '),
    };
    messenger.showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
    );
  }

  bool get _hasNext => widget.page.index + 1 < widget.page.levels.length;

  void _leave() => Navigator.of(context).maybePop();

  void _openNext() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            GamePage(levels: widget.page.levels, index: widget.page.index + 1),
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({required this.onLevels});

  final VoidCallback onLevels;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SimulationCubit>();
    return ColoredBox(
      color: Colors.black45,
      child: Center(
        child: GamePanel(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Paused', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  GameButton(
                    key: const Key('pause_levels'),
                    style: GameButtonStyle.wood,
                    onPressed: onLevels,
                    label: 'Levels',
                  ),
                  GameButton(
                    key: const Key('pause_resume'),
                    onPressed: cubit.togglePause,
                    label: 'Resume',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
