import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// App theme (ADR-0004): dark warm soil with leaf-green actions and amber
/// highlights, bold text, rounded chunky controls.
ThemeData gameTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: GameColors.leaf,
        brightness: Brightness.dark,
      ).copyWith(
        primary: GameColors.leaf,
        onPrimary: Colors.white,
        secondary: GameColors.amber,
        onSecondary: GameColors.soilDeepest,
        surface: GameColors.soilDeepest,
        onSurface: GameColors.cream,
        surfaceContainerHighest: GameColors.soilDeep,
        error: GameColors.berry,
      );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme.apply(
    bodyColor: GameColors.cream,
    displayColor: GameColors.cream,
  );
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(14)),
  );
  return base.copyWith(
    scaffoldBackgroundColor: GameColors.soilDeepest,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: text.titleSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: GameColors.amber,
      ),
    ),
    cardTheme: const CardThemeData(
      color: GameColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: GameColors.wood, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GameColors.leaf,
        foregroundColor: Colors.white,
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
        elevation: 3,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: GameColors.cream,
        backgroundColor: GameColors.panel,
        side: const BorderSide(color: GameColors.wood, width: 2),
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: GameColors.creamDim,
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: GameColors.soilDeep,
      selectedColor: GameColors.leafDark,
      side: const BorderSide(color: GameColors.woodDark),
      labelStyle: const TextStyle(
        color: GameColors.cream,
        fontWeight: FontWeight.w700,
      ),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: GameColors.amber,
      thumbColor: GameColors.amber,
      inactiveTrackColor: GameColors.woodDark,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? GameColors.amber
            : GameColors.creamDim,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? GameColors.leafDark
            : GameColors.soilDeep,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: GameColors.cream,
      elevation: 0,
      centerTitle: true,
      // Built on the text theme so the title gets its font family: a bare
      // TextStyle has none, which rendered as blocks in the goldens.
      titleTextStyle: text.titleLarge?.copyWith(
        color: GameColors.cream,
        fontSize: 24,
        fontWeight: FontWeight.w900,
        shadows: const [Shadow(blurRadius: 4)],
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: GameColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: GameColors.wood, width: 3),
      ),
    ),
    // Floating and narrow: a full-width bar covered the build tools and
    // Pulse button (seen on the emulator).
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      width: 460,
      backgroundColor: GameColors.woodDark,
      contentTextStyle: TextStyle(color: GameColors.cream),
    ),
  );
}
