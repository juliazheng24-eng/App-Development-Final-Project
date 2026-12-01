import 'package:flutter/material.dart';

/// Cookly palette: matcha greens on warm beige. Modern, plain, calm.
class CooklyColors {
  static const matcha = Color(0xFF8FAF72);
  static const matchaDeep = Color(0xFF5E7F4A);
  static const matchaSoft = Color(0xFFDCE8CF);
  static const beige = Color(0xFFF6F1E7);
  static const cream = Color(0xFFFFFDF8);
  static const sand = Color(0xFFE9E0CF);
  static const ink = Color(0xFF2F3A2A);
  static const inkMuted = Color(0xFF6B7563);

  static const darkBg = Color(0xFF1B2019);
  static const darkSurface = Color(0xFF242B21);
  static const darkSurfaceHigh = Color(0xFF2E372A);
  static const darkMatcha = Color(0xFFA9C78E);
  static const darkText = Color(0xFFEDE6D6);
  static const darkMuted = Color(0xFFAEB5A4);

  static const star = Color(0xFFE2B04A);
}

class AppTheme {
  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: CooklyColors.matcha,
          brightness: Brightness.light,
        ).copyWith(
          primary: CooklyColors.matchaDeep,
          onPrimary: Colors.white,
          primaryContainer: CooklyColors.matchaSoft,
          onPrimaryContainer: CooklyColors.ink,
          secondary: CooklyColors.matcha,
          surface: CooklyColors.cream,
          onSurface: CooklyColors.ink,
          onSurfaceVariant: CooklyColors.inkMuted,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: CooklyColors.cream,
          surfaceContainer: CooklyColors.beige,
          surfaceContainerHigh: CooklyColors.sand,
          surfaceContainerHighest: CooklyColors.sand,
          outline: const Color(0xFFCFC6B4),
          outlineVariant: const Color(0xFFE4DCCB),
        );
    return _base(scheme, CooklyColors.beige);
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: CooklyColors.matcha,
          brightness: Brightness.dark,
        ).copyWith(
          primary: CooklyColors.darkMatcha,
          onPrimary: CooklyColors.darkBg,
          primaryContainer: const Color(0xFF3A4A30),
          onPrimaryContainer: CooklyColors.darkText,
          secondary: CooklyColors.darkMatcha,
          surface: CooklyColors.darkSurface,
          onSurface: CooklyColors.darkText,
          onSurfaceVariant: CooklyColors.darkMuted,
          surfaceContainerLowest: CooklyColors.darkBg,
          surfaceContainerLow: CooklyColors.darkSurface,
          surfaceContainer: CooklyColors.darkSurface,
          surfaceContainerHigh: CooklyColors.darkSurfaceHigh,
          surfaceContainerHighest: CooklyColors.darkSurfaceHigh,
          outline: const Color(0xFF4A5543),
          outlineVariant: const Color(0xFF384233),
        );
    return _base(scheme, CooklyColors.darkBg);
  }

  static ThemeData _base(ColorScheme scheme, Color background) {
    final radius = BorderRadius.circular(16);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        labelStyle: TextStyle(color: scheme.onSurface, fontSize: 13),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
