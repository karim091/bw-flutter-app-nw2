// ─────────────────────────────────────────────────────────────────
// AppTheme — builds night/day ThemeData.
// All widgets read from Theme.of(context), never hardcode colors.
// Per Flutter guide: "Share styles with themes"
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

// Custom extension for Plan B-specific tokens not in Material spec
@immutable
class BwThemeExtension extends ThemeExtension<BwThemeExtension> {
  final Color canvas;        // Page background
  final Color panel;         // Card/panel surface
  final Color glass1;        // Primary glass fill
  final Color glass2;        // Strong glass fill
  final Color border1;       // Subtle border
  final Color border2;       // Standard border
  final Color t1;            // Primary text
  final Color t2;            // Secondary text
  final Color t3;            // Muted/disabled text
  final Color accent;        // Primary accent (cyan/inkBlue)
  final Color accentViolet;  // Secondary accent
  final Color accentAmber;   // Warning accent
  final Color upColor;       // Positive delta
  final Color downColor;     // Negative delta

  const BwThemeExtension({
    required this.canvas, required this.panel, required this.glass1,
    required this.glass2, required this.border1, required this.border2,
    required this.t1, required this.t2, required this.t3,
    required this.accent, required this.accentViolet, required this.accentAmber,
    required this.upColor, required this.downColor,
  });

  @override
  BwThemeExtension copyWith({
    Color? canvas, Color? panel, Color? glass1, Color? glass2,
    Color? border1, Color? border2, Color? t1, Color? t2, Color? t3,
    Color? accent, Color? accentViolet, Color? accentAmber,
    Color? upColor, Color? downColor,
  }) => BwThemeExtension(
    canvas: canvas ?? this.canvas, panel: panel ?? this.panel,
    glass1: glass1 ?? this.glass1, glass2: glass2 ?? this.glass2,
    border1: border1 ?? this.border1, border2: border2 ?? this.border2,
    t1: t1 ?? this.t1, t2: t2 ?? this.t2, t3: t3 ?? this.t3,
    accent: accent ?? this.accent, accentViolet: accentViolet ?? this.accentViolet,
    accentAmber: accentAmber ?? this.accentAmber,
    upColor: upColor ?? this.upColor, downColor: downColor ?? this.downColor,
  );

  @override
  BwThemeExtension lerp(BwThemeExtension? other, double t) {
    if (other == null) return this;
    return BwThemeExtension(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      glass1: Color.lerp(glass1, other.glass1, t)!,
      glass2: Color.lerp(glass2, other.glass2, t)!,
      border1: Color.lerp(border1, other.border1, t)!,
      border2: Color.lerp(border2, other.border2, t)!,
      t1: Color.lerp(t1, other.t1, t)!, t2: Color.lerp(t2, other.t2, t)!,
      t3: Color.lerp(t3, other.t3, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentViolet: Color.lerp(accentViolet, other.accentViolet, t)!,
      accentAmber: Color.lerp(accentAmber, other.accentAmber, t)!,
      upColor: Color.lerp(upColor, other.upColor, t)!,
      downColor: Color.lerp(downColor, other.downColor, t)!,
    );
  }

  // Helper: access from any BuildContext
  static BwThemeExtension of(BuildContext context) =>
      Theme.of(context).extension<BwThemeExtension>()!;
}

abstract class AppTheme {
  // ── NIGHT ──────────────────────────────────────────────────────
  static ThemeData get night => _build(
    brightness: Brightness.dark,
    scaffold: AppColors.nightBg1,
    surface: AppColors.nightBg2,
    ext: const BwThemeExtension(
      canvas: AppColors.nightBg1, panel: AppColors.nightBg2,
      glass1: AppColors.nightGlass1, glass2: AppColors.nightGlass2,
      border1: AppColors.nightBord1, border2: AppColors.nightBord2,
      t1: AppColors.nightT1, t2: AppColors.nightT2, t3: AppColors.nightT3,
      accent: AppColors.neonCyan, accentViolet: AppColors.neonViolet,
      accentAmber: AppColors.neonAmber,
      upColor: AppColors.upNight, downColor: AppColors.downNight,
    ),
    statusStyle: SystemUiOverlayStyle.light,
    navBg: Color(0xFF090C18),
    primary: AppColors.neonCyan,
  );

  // ── DAY ────────────────────────────────────────────────────────
  static ThemeData get day => _build(
    brightness: Brightness.light,
    scaffold: AppColors.dayCanvas,
    surface: AppColors.dayPanel,
    ext: const BwThemeExtension(
      canvas: AppColors.dayCanvas, panel: AppColors.dayPanel,
      glass1: AppColors.dayGlass1, glass2: AppColors.dayGlass2,
      border1: AppColors.dayBord1, border2: AppColors.dayBord2,
      t1: AppColors.dayT1, t2: AppColors.dayT2, t3: AppColors.dayT3,
      accent: AppColors.inkBlue, accentViolet: AppColors.inkViolet,
      accentAmber: AppColors.inkAmber,
      upColor: AppColors.upDay, downColor: AppColors.downDay,
    ),
    statusStyle: SystemUiOverlayStyle.dark,
    navBg: Color(0xFFFFFDF8),
    primary: AppColors.inkBlue,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color scaffold,
    required Color surface,
    required BwThemeExtension ext,
    required SystemUiOverlayStyle statusStyle,
    required Color navBg,
    required Color primary,
  }) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffold,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: isDark ? AppColors.nightBg1 : Colors.white,
        primaryContainer: primary.withOpacity(0.12),
        onPrimaryContainer: primary,
        secondary: ext.accentViolet,
        onSecondary: Colors.white,
        secondaryContainer: ext.accentViolet.withOpacity(0.12),
        onSecondaryContainer: ext.accentViolet,
        error: isDark ? AppColors.downNight : AppColors.downDay,
        onError: Colors.white,
        surface: surface,
        onSurface: ext.t1,
        outline: ext.border2,
        outlineVariant: ext.border1,
        shadow: Colors.black.withOpacity(isDark ? 0.5 : 0.08),
        inverseSurface: isDark ? AppColors.dayPanel : AppColors.nightBg2,
        onInverseSurface: isDark ? AppColors.dayT1 : AppColors.nightT1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: statusStyle.copyWith(
          statusBarColor: Colors.transparent,
        ),
        titleTextStyle: AppTextStyles.display3(ext.t1),
        foregroundColor: ext.t1,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.display1(ext.t1),
        displayMedium: AppTextStyles.display2(ext.t1),
        displaySmall: AppTextStyles.display3(ext.t1),
        bodyLarge: AppTextStyles.body1(ext.t1),
        bodyMedium: AppTextStyles.body2(ext.t1),
        labelSmall: AppTextStyles.monoSm(ext.t3),
        labelMedium: AppTextStyles.monoMd(ext.t2),
        labelLarge: AppTextStyles.monoLg(ext.t2),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: isDark ? 0 : 2,
        shadowColor: Colors.black.withOpacity(0.07),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: ext.border2, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: ext.border1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: ext.border1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        hintStyle: AppTextStyles.mono(ext.t3),
      ),
      dividerTheme: DividerThemeData(color: ext.border1, space: 1, thickness: 1),
      extensions: [ext],
    );
  }
}