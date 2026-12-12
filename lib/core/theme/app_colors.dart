import 'package:flutter/material.dart';

abstract final class AppColors {
  // Editorial Dark — Matte Carbon & Bone
  static const Color darkBg = Color(0xFF11100E);
  static const Color darkSurface = Color(0xFF1A1816);
  static const Color darkSurface2 = Color(0xFF24211E);
  static const Color darkSurface3 = Color(0xFF302C28);
  static const Color darkInk = Color(0xFFF3EEE6);
  static const Color darkInk2 = Color(0xFF9B9388);
  static const Color darkInk3 = Color(0xFF696259);
  static const Color darkLine = Color(0x17F3EEE6);
  static const Color darkAccent = Color(0xFFD97757);
  static const Color darkAccentSoft = Color(0x24D97757);

  // Editorial Light — Raw Linen Paper & Charcoal
  static const Color lightBg = Color(0xFFF5F2EB);
  static const Color lightSurface = Color(0xFFFDFBF7);
  static const Color lightSurface2 = Color(0xFFECE7DC);
  static const Color lightSurface3 = Color(0xFFDFD8CA);
  static const Color lightInk = Color(0xFF1A1815);
  static const Color lightInk2 = Color(0xFF6E685F);
  static const Color lightInk3 = Color(0xFF9C958B);
  static const Color lightLine = Color(0x171A1815);
  static const Color lightAccent = Color(0xFFC76140);
  static const Color lightAccentSoft = Color(0x1FC76140);

  // Muted natural data-viz tones
  static const Color ochre = Color(0xFFCCA25A);
  static const Color slate = Color(0xFF7B93AB);
}

@immutable
final class EditorialPalette extends ThemeExtension<EditorialPalette> {
  const EditorialPalette({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.accent,
    required this.accentSoft,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color line;
  final Color accent;
  final Color accentSoft;

  static const EditorialPalette dark = EditorialPalette(
    bg: AppColors.darkBg,
    surface: AppColors.darkSurface,
    surface2: AppColors.darkSurface2,
    surface3: AppColors.darkSurface3,
    ink: AppColors.darkInk,
    ink2: AppColors.darkInk2,
    ink3: AppColors.darkInk3,
    line: AppColors.darkLine,
    accent: AppColors.darkAccent,
    accentSoft: AppColors.darkAccentSoft,
  );

  static const EditorialPalette light = EditorialPalette(
    bg: AppColors.lightBg,
    surface: AppColors.lightSurface,
    surface2: AppColors.lightSurface2,
    surface3: AppColors.lightSurface3,
    ink: AppColors.lightInk,
    ink2: AppColors.lightInk2,
    ink3: AppColors.lightInk3,
    line: AppColors.lightLine,
    accent: AppColors.lightAccent,
    accentSoft: AppColors.lightAccentSoft,
  );

  @override
  EditorialPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? surface3,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? line,
    Color? accent,
    Color? accentSoft,
  }) {
    return EditorialPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      surface3: surface3 ?? this.surface3,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      line: line ?? this.line,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
    );
  }

  @override
  EditorialPalette lerp(ThemeExtension<EditorialPalette>? other, double t) {
    if (other is! EditorialPalette) return this;
    return EditorialPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      surface3: Color.lerp(surface3, other.surface3, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      ink3: Color.lerp(ink3, other.ink3, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
    );
  }
}

extension EditorialThemeX on BuildContext {
  EditorialPalette get palette =>
      Theme.of(this).extension<EditorialPalette>() ?? EditorialPalette.dark;
}
