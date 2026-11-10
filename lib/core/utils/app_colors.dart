import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:flutter/material.dart';

class AppColors {
  // Roadik Brand Identity Colors
  static const Color roadikRed = Color(0xFFE52E2E);
  static const Color roadikYellow = Color(0xFFF8C22D);
  static const Color roadikDark = Color(0xFF0E1116);
  static const Color roadikCardDark = Color(0xFF1B1E26);
  static const Color roadikSurfaceDark = Color(0xFF161920);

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

  static const Color accentYellow = roadikYellow;
  static const Color barby = Color.fromRGBO(229, 46, 46, 0.1);
  static const Color lightBarby = roadikYellow;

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
