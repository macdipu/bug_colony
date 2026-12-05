import 'package:bug_colony/features/game/cubit/build_tool.dart';
import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

/// Tool selection and the pending placement preview.
class BuildState extends Equatable {
  const BuildState({
    this.tool = BuildTool.inspect,
    this.cursor,
    this.issues = const {},
    this.message,
  });

  final BuildTool tool;

  /// Last tapped cell: the inspected cell, or the preview origin.
  final GridPos? cursor;

  /// Problems with placing [tool]'s room at [cursor]; empty means valid.
  final Set<PlacementIssue> issues;

  /// Short feedback after an action ("Dig ordered", "Can't dig: ...").
  final String? message;

  bool get previewing => tool.structure != null && cursor != null;

  @override
  List<Object?> get props => [tool, cursor, issues, message];
}
