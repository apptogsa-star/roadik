import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/models/app_settings.dart';
import 'package:flutter/material.dart';

class AppColors {
  // Roadik Brand Identity Colors
  static const Color roadikRed = Color(0xFFE52E2E);
  static const Color roadikYellow = Color(0xFFF5EE3B);
  static const Color roadikDark = Color(0xFF0E1116);
  static const Color roadikCardDark = Color(0xFF1B1E26);
  static const Color roadikSurfaceDark = Color(0xFF161920);

  /// Central Theme Palette Accessor:
  /// Always returns the correct, unified colors for the active theme (light or dark)
  /// matching the web platform.
  static RoadikThemeColors of(BuildContext context) => RoadikThemeColors.of(context);

  static Color get primary => 
      AppBootstrapService.instance.settings.lightTheme?.primaryColor ??
      AppBootstrapService.instance.settings.primaryColor ?? 
      roadikRed;

  static Color get primaryLight => 
      primary.withValues(alpha: 0.12);

  static Color get secondary =>
      AppBootstrapService.instance.settings.lightTheme?.secondaryColor ??
      AppBootstrapService.instance.settings.secondaryColor ??
      roadikYellow;

  static Color get accentYellow => secondary;
  static const Color barby = Color.fromRGBO(229, 46, 46, 0.1);
  static Color get lightBarby => secondary;

  static const Color lightBrown = Color(0xFFFEF7E9);
  static const Color brown = Color(0xFF795548);
  static const Color deepOrange = Color(0xFFFFA451);
  static const Color error = Color(0xFFE50102);
  static const Color success = Color(0xFF2ECC71);
  static const Color blue = Color(0xFF202C79);
  static const Color cardBackground = Color(0xFFF5F6F9);
  static const Color danger = Color(0xFFEB5757);
  static const Color borderColor = Color(0xFFE8EAED);
  static const Color borderDark = Color(0xFF2A2E39);

  static const Color onSecondary = Colors.black;
  static const Color onError = Colors.white;

  // Neutral
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Color(0xFF9AA0A6);
  static const Color lightBlack = Color(0xFF202124);
  static const Color darkWhite = Color(0xFFF8F9FA);

  static const Color lightGrey = Color(0xFFE0E0E0);
  static const Color mediumGrey = Color(0xFFECEFF1);
  static const Color darkGrey = Color(0xFF5F6368);

  // Theme Specific (to be used via Theme.of(context))
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundDark = roadikDark;
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = roadikSurfaceDark;
  
  static const Color textPrimaryLight = Color(0xFF1A1D20);
  static const Color textPrimaryDark = Color(0xFFF1F3F4);
  static const Color onBackgroundLight = Colors.black;
  static const Color onBackgroundDark = Colors.white;
  static const Color onSurfaceLight = Colors.black;
  static const Color onSurfaceDark = Colors.white;
}

/// Central unified theme colors configuration.
/// Matches the official Goroadik web application styles in Light & Dark modes.
class RoadikThemeColors {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceSecondary;
  final Color surfaceHighlight;
  final Color border;
  final Color borderLight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color inputBg;
  final Color inputBorder;
  final Color chipBg;
  final Color chipBorder;
  final Color primary;
  final Color secondary;
  final Color divider;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color shadow;

  // Material Theme compatibility getters
  Color get onSurface => textPrimary;
  Color get onBackground => textPrimary;
  Color get error => const Color(0xFFEF4444);
  Color get onError => Colors.white;
  Color get onPrimary => isDark ? Colors.black : Colors.white;
  Color get onSecondary => isDark ? Colors.white : Colors.black;
  Color get cardBackground => surface;
  Color get surfaceVariant => surfaceSecondary;
  Color get outline => border;

  const RoadikThemeColors({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surfaceSecondary,
    required this.surfaceHighlight,
    required this.border,
    required this.borderLight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.inputBg,
    required this.inputBorder,
    required this.chipBg,
    required this.chipBorder,
    required this.primary,
    required this.secondary,
    required this.divider,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.shadow,
  });

  factory RoadikThemeColors.light([AppThemeConfig? config]) {
    return RoadikThemeColors(
      isDark: false,
      bg: config?.backgroundColor ?? const Color(0xFFF8F9FA),
      surface: config?.surfaceColor ?? Colors.white,
      surfaceSecondary: const Color(0xFFF1F3F5),
      surfaceHighlight: const Color(0xFFE9ECEF),
      border: const Color(0xFFE5E7EB),
      borderLight: const Color(0xFFF3F4F6),
      textPrimary: config?.textColor ?? const Color(0xFF111827),
      textSecondary: const Color(0xFF4B5563),
      textMuted: const Color(0xFF9CA3AF),
      inputBg: Colors.white,
      inputBorder: const Color(0xFFD1D5DB),
      chipBg: const Color(0xFFF3F4F6),
      chipBorder: const Color(0xFFE5E7EB),
      primary: config?.primaryColor ?? AppColors.primary,
      secondary: config?.secondaryColor ?? AppColors.secondary,
      divider: const Color(0xFFE5E7EB),
      iconPrimary: const Color(0xFF111827),
      iconSecondary: const Color(0xFF6B7280),
      shadow: const Color(0x0A000000),
    );
  }

  factory RoadikThemeColors.dark([AppThemeConfig? config]) {
    final bootstrap = AppBootstrapService.instance.settings;
    final primaryYellow = config?.primaryColor ??
        bootstrap.darkTheme?.primaryColor ??
        bootstrap.secondaryColor ??
        AppColors.roadikYellow;
    final secondaryRed = config?.secondaryColor ??
        bootstrap.darkTheme?.secondaryColor ??
        bootstrap.primaryColor ??
        AppColors.roadikRed;

    return RoadikThemeColors(
      isDark: true,
      bg: config?.backgroundColor ?? const Color(0xFF0E1116),
      surface: config?.surfaceColor ?? const Color(0xFF161922),
      surfaceSecondary: const Color(0xFF1E222D),
      surfaceHighlight: const Color(0xFF262A34),
      border: const Color(0xFF262C3A),
      borderLight: const Color(0xFF1F2430),
      textPrimary: config?.textColor ?? Colors.white,
      textSecondary: const Color(0xFF9CA3AF),
      textMuted: const Color(0xFF6B7280),
      inputBg: const Color(0xFF141720),
      inputBorder: const Color(0xFF262C3A),
      chipBg: const Color(0xFF1E222D),
      chipBorder: const Color(0xFF2E3545),
      primary: primaryYellow,
      secondary: secondaryRed,
      divider: const Color(0xFF262C3A),
      iconPrimary: Colors.white,
      iconSecondary: const Color(0xFF9CA3AF),
      shadow: const Color(0x3D000000),
    );
  }

  static RoadikThemeColors of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bootstrap = AppBootstrapService.instance.settings;
    return isDark
        ? RoadikThemeColors.dark(bootstrap.darkTheme)
        : RoadikThemeColors.light(bootstrap.lightTheme);
  }
}
