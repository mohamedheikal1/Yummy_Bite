import 'package:flutter/material.dart';

/// Design tokens extracted from the Yummy Bite style guide and screens.
@immutable
class YummyColors extends ThemeExtension<YummyColors> {
  const YummyColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.mintSurface,
    required this.mintPill,
    required this.primary,
    required this.ctaFill,
    required this.onCtaFill,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.track,
    required this.accentOrange,
    required this.macroProtein,
    required this.macroCarbs,
    required this.macroFat,
    required this.skeleton,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color mintSurface;
  final Color mintPill;
  final Color primary;
  final Color ctaFill;
  final Color onCtaFill;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color track;
  final Color accentOrange;
  final Color macroProtein;
  final Color macroCarbs;
  final Color macroFat;
  final Color skeleton;

  static const light = YummyColors(
    background: Color(0xFFFBF9F5),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF3F1EC),
    mintSurface: Color(0xFFECF5F0),
    mintPill: Color(0xFFE3F2EA),
    primary: Color(0xFF0C946D),
    ctaFill: Color(0xFF0C946D),
    onCtaFill: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1B2420),
    textSecondary: Color(0xFF6B7470),
    border: Color(0xFFE5E2DC),
    track: Color(0xFFE7E4DD),
    accentOrange: Color(0xFFFF9D4D),
    macroProtein: Color(0xFF3E8CCB),
    macroCarbs: Color(0xFFF47B38),
    macroFat: Color(0xFFE6AC00),
    skeleton: Color(0xFFE4E0D8),
  );

  static const dark = YummyColors(
    background: Color(0xFF171F1D),
    surface: Color(0xFF24302B),
    surfaceMuted: Color(0xFF1D2723),
    mintSurface: Color(0xFF283E34),
    mintPill: Color(0xFF324B3F),
    primary: Color(0xFF47C79D),
    ctaFill: Color(0xFF227E5F),
    onCtaFill: Color(0xFFF5F7F5),
    textPrimary: Color(0xFFF5F7F5),
    textSecondary: Color(0xFFB0B5B2),
    border: Color(0xFF36453E),
    track: Color(0xFF3E4E46),
    accentOrange: Color(0xFFFF9D4D),
    macroProtein: Color(0xFF4996CF),
    macroCarbs: Color(0xFFFF9D4D),
    macroFat: Color(0xFFE7AF00),
    skeleton: Color(0xFF33413B),
  );

  @override
  YummyColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? mintSurface,
    Color? mintPill,
    Color? primary,
    Color? ctaFill,
    Color? onCtaFill,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? track,
    Color? accentOrange,
    Color? macroProtein,
    Color? macroCarbs,
    Color? macroFat,
    Color? skeleton,
  }) => YummyColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    mintSurface: mintSurface ?? this.mintSurface,
    mintPill: mintPill ?? this.mintPill,
    primary: primary ?? this.primary,
    ctaFill: ctaFill ?? this.ctaFill,
    onCtaFill: onCtaFill ?? this.onCtaFill,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    border: border ?? this.border,
    track: track ?? this.track,
    accentOrange: accentOrange ?? this.accentOrange,
    macroProtein: macroProtein ?? this.macroProtein,
    macroCarbs: macroCarbs ?? this.macroCarbs,
    macroFat: macroFat ?? this.macroFat,
    skeleton: skeleton ?? this.skeleton,
  );

  @override
  YummyColors lerp(ThemeExtension<YummyColors>? other, double t) {
    if (other is! YummyColors) return this;
    return YummyColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      mintSurface: Color.lerp(mintSurface, other.mintSurface, t)!,
      mintPill: Color.lerp(mintPill, other.mintPill, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      ctaFill: Color.lerp(ctaFill, other.ctaFill, t)!,
      onCtaFill: Color.lerp(onCtaFill, other.onCtaFill, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      track: Color.lerp(track, other.track, t)!,
      accentOrange: Color.lerp(accentOrange, other.accentOrange, t)!,
      macroProtein: Color.lerp(macroProtein, other.macroProtein, t)!,
      macroCarbs: Color.lerp(macroCarbs, other.macroCarbs, t)!,
      macroFat: Color.lerp(macroFat, other.macroFat, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
    );
  }
}

extension YummyThemeContext on BuildContext {
  YummyColors get yummy =>
      Theme.of(this).extension<YummyColors>() ?? YummyColors.light;
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light, YummyColors.light);
  static ThemeData dark() => _build(Brightness.dark, YummyColors.dark);

  static ThemeData _build(Brightness brightness, YummyColors c) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamilyFallback: const ['YummyArabic'],
    );
    return base.copyWith(
      scaffoldBackgroundColor: c.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: brightness,
      ).copyWith(
        primary: c.primary,
        surface: c.surface,
        onSurface: c.textPrimary,
        outline: c.border,
        secondaryContainer: c.mintSurface,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
          fontFamilyFallback: const ['YummyArabic'],
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.ctaFill,
          foregroundColor: c.onCtaFill,
          minimumSize: const Size(double.infinity, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamilyFallback: ['YummyArabic'],
          ),
        ),
      ),
      extensions: [c],
    );
  }
}
