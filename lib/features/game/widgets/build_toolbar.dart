import 'package:bug_colony/app/ui/game_chip.dart';
import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/app/ui/hud_panel.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/game/cubit/build_cubit.dart';
import 'package:bug_colony/features/game/cubit/build_tool.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Tool picker plus the last action's feedback (M3.5). Each tool has an
/// icon and a label; room tools show their cost.
class BuildToolbar extends StatelessWidget {
  const BuildToolbar({
    required this.tool,
    required this.onTool,
    this.tools = BuildTool.values,
    this.message,
    this.messageIsError = false,
    this.sealCost,
    super.key,
  });

  final BuildTool tool;
  final ValueChanged<BuildTool> onTool;

  /// Tools this level offers (rooms it does not allow are hidden).
  final List<BuildTool> tools;
  final String? message;
  final bool messageIsError;

  /// Price of one seal order, shown on the Seal tool (flood levels).
  final Inventory? sealCost;

  /// Painted icons for the tools that are not rooms (A5.2).
  static const Map<BuildTool, HudGlyph> glyphs = {
    BuildTool.inspect: HudGlyph.look,
    BuildTool.dig: HudGlyph.dig,
    BuildTool.seal: HudGlyph.seal,
  };

  static const Map<BuildTool, IconData> icons = {
    BuildTool.inspect: Icons.touch_app,
    BuildTool.dig: Icons.hardware,
    BuildTool.seal: Icons.water_drop,
    BuildTool.storage: Icons.inventory_2,
    BuildTool.nursery: Icons.egg,
    BuildTool.barracks: Icons.shield,
    BuildTool.queenChamber: Icons.workspace_premium,
  };

  static String label(BuildTool t) => switch (t) {
    BuildTool.inspect => 'Look',
    BuildTool.dig => 'Dig',
    BuildTool.seal => 'Seal',
    _ => BuildCubit.label(t.structure!),
  };

  static String cost(StructureType type) => costText(type.cost);

  static String costText(Inventory cost) => [
    for (final r in ResourceType.values)
      if (cost[r] > 0) '${cost[r]} ${r.name}',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: HudPanel(
              fill: messageIsError ? GameColors.berryDark : GameColors.panel,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    messageIsError ? Icons.block : Icons.check_circle,
                    size: 18,
                    color: messageIsError ? GameColors.cream : GameColors.leaf,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    message!,
                    key: const Key('build_message'),
                    style: const TextStyle(
                      color: GameColors.cream,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        HudPanel(
          padding: EdgeInsets.zero,
          // Scrolls instead of overflowing on narrow phones; leaves room
          // for the pulse button and priority panel beside it.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final t in tools)
                    Tooltip(
                      message: t == BuildTool.seal && sealCost != null
                          ? '${label(t)}: ${costText(sealCost!)}'
                          : t.structure == null
                          ? label(t)
                          : '${label(t)}: ${cost(t.structure!)}',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: GameChip(
                          key: Key('tool_${t.name}'),
                          // Rooms show their rendered portrait (A5.2).
                          leading: t.structure == null
                              ? HudIcon(glyphs[t]!, size: 22)
                              : Portrait(
                                  id: t.structure!.name,
                                  fallback: icons[t]!,
                                  fallbackGlyph: t == BuildTool.nursery
                                      ? HudGlyph.pupa
                                      : null,
                                  size: 26,
                                  backed: true,
                                ),
                          label: label(t),
                          selected: t == tool,
                          onTap: () => onTool(t),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
