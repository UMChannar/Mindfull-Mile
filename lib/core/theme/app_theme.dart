import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';

abstract final class AppTheme {
  static ThemeData dark() => _build(Brightness.dark, EditorialPalette.dark);
  static ThemeData light() => _build(Brightness.light, EditorialPalette.light);

  static ThemeData _build(Brightness brightness, EditorialPalette p) {
    final baseScheme =
        ColorScheme.fromSeed(
          seedColor: p.accent,
          brightness: brightness,
        ).copyWith(
          primary: p.accent,
          onPrimary: Colors.white,
          surface: p.surface,
          onSurface: p.ink,
          onSurfaceVariant: p.ink2,
          outline: p.line,
          surfaceContainerHighest: p.surface2,
        );

    final sans = GoogleFonts.inter(color: p.ink);
    final serifDisplay = GoogleFonts.newsreader(
      color: p.ink,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.4,
    );

    final textTheme = TextTheme(
      displayLarge: serifDisplay.copyWith(fontSize: 40, height: 1.08),
      displayMedium: serifDisplay.copyWith(fontSize: 32, height: 1.12),
      headlineLarge: serifDisplay.copyWith(fontSize: 28, height: 1.16),
      headlineMedium: serifDisplay.copyWith(fontSize: 22, height: 1.2),
      titleLarge: serifDisplay.copyWith(fontSize: 19, height: 1.25),
      titleMedium: sans.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: p.ink,
      ),
      bodyLarge: sans.copyWith(fontSize: 15, color: p.ink),
      bodyMedium: sans.copyWith(fontSize: 13.5, height: 1.45, color: p.ink2),
      bodySmall: sans.copyWith(fontSize: 12, color: p.ink2),
      labelLarge: sans.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: p.ink,
      ),
      labelSmall: sans.copyWith(
        fontSize: 10.5,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w500,
        color: p.ink3,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: p.bg,
      textTheme: textTheme,
      extensions: [p],
      dividerColor: p.line,
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: p.line),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: textTheme.bodySmall?.copyWith(color: p.bg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}
