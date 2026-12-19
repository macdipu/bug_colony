import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:flutter_test/flutter_test.dart';

/// Finds painted [HudIcon]s showing [glyph], the way `find.byIcon` finds
/// Material icons.
Finder findGlyph(HudGlyph glyph) => find.byWidgetPredicate(
  (w) => w is HudIcon && w.glyph == glyph,
  description: 'HudIcon($glyph)',
);
