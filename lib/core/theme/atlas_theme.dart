import 'package:material_ui/material_ui.dart';

import 'atlas_palette.dart';

/// 全局主题。Phase 2 会在此基础上补全排版、玻璃材质与等宽数字规范。
abstract final class AtlasTheme {
  static ThemeData light() {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: AtlasPalette.accent,
          brightness: Brightness.light,
        ).copyWith(
          primary: AtlasPalette.accent,
          onPrimary: Colors.white,
          secondary: AtlasPalette.mint,
          surface: AtlasPalette.canvas,
          onSurface: AtlasPalette.ink,
          error: AtlasPalette.danger,
        );

    final TextTheme textTheme = Typography.material2021().black.apply(
      bodyColor: AtlasPalette.ink,
      displayColor: AtlasPalette.ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AtlasPalette.canvas,
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.86),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: AtlasPalette.rimIce.withValues(alpha: 0.9),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: AtlasPalette.rimIce.withValues(alpha: 0.9),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AtlasPalette.accent, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          backgroundColor: AtlasPalette.accent,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
