import 'package:material_ui/material_ui.dart';

/// Palette of the game UI (ADR-0004): soil browns, leaf green, amber.
abstract final class GameColors {
  static const Color sky = Color(0xFF9FD3E8);
  static const Color skyLow = Color(0xFFD9EFD0);
  static const Color grass = Color(0xFF5FA83A);
  static const Color grassDark = Color(0xFF3F7F26);
  static const Color soilTop = Color(0xFF8A5A33);
  static const Color soilMid = Color(0xFF6E4527);
  static const Color soilDeep = Color(0xFF4A2D19);
  static const Color soilDeepest = Color(0xFF2E1B0F);
  static const Color tunnel = Color(0xFF241409);
  static const Color pebble = Color(0xFFA88A6A);
  static const Color root = Color(0xFFB98A55);

  /// Panel wood frame and its dark inner fill.
  static const Color wood = Color(0xFFA8703F);
  static const Color woodLight = Color(0xFFD39A5C);
  static const Color woodDark = Color(0xFF5E3B1E);
  static const Color panel = Color(0xF02A1A0E);

  /// In-game HUD panels: see-through so the colony shows behind them.
  static const Color hud = Color(0xC42A1A0E);

  static const Color leaf = Color(0xFF58B03C);
  static const Color leafDark = Color(0xFF2F6E1E);
  static const Color amber = Color(0xFFF4B630);
  static const Color amberDark = Color(0xFFB57A0A);
  static const Color berry = Color(0xFFD2483A);
  static const Color berryDark = Color(0xFF8C2219);
  static const Color cream = Color(0xFFFFF4DC);
  static const Color creamDim = Color(0xFFD8C7A6);
  static const Color locked = Color(0xFF7A6A58);

  /// Light note paper for hints, with dark [ink] text on it.
  static const Color parchment = Color(0xFFFBEBC4);
  static const Color ink = Color(0xFF2A1A0E);
}
