import 'package:flutter/material.dart';
export 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../app_config/app_bootstrap_service.dart';
import '../utils/app_colors.dart';

extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get text => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  RoadikThemeColors get colors => RoadikThemeColors.of(this);
  bool get isDark => theme.brightness == Brightness.dark;
  AppColorsExtension get customColors => theme.extension<AppColorsExtension>()!;
  double get horizontalPadding => 10.0.w;
}

class AppTheme {
  static Color get _lightPrimary =>
      AppBootstrapService.instance.settings.lightTheme?.primaryColor ??
      AppBootstrapService.instance.settings.primaryColor ??
      AppColors.roadikRed;
  static Color get _lightSecondary =>
      AppBootstrapService.instance.settings.lightTheme?.secondaryColor ??
      AppBootstrapService.instance.settings.secondaryColor ??
      AppColors.roadikYellow;
  static Color get _lightBackground =>
      AppBootstrapService.instance.settings.lightTheme?.backgroundColor ??
      AppBootstrapService.instance.settings.backgroundColor ??
      const Color(0xFFF8F9FA);
  static Color get _lightSurface =>
      AppBootstrapService.instance.settings.lightTheme?.surfaceColor ??
      AppBootstrapService.instance.settings.surfaceColor ??
      Colors.white;
  static Color get _lightAppBar =>
      AppBootstrapService.instance.settings.lightTheme?.appBarColor ??
      AppBootstrapService.instance.settings.appBarColor ??
      const Color(0xFFF8F9FA);
  static Color get _lightText =>
      AppBootstrapService.instance.settings.lightTheme?.textColor ?? const Color(0xFF111827);

  static Color get _darkPrimary =>
      AppBootstrapService.instance.settings.darkTheme?.primaryColor ??
      AppBootstrapService.instance.settings.secondaryColor ??
      AppColors.roadikYellow;
  static Color get _darkSecondary =>
      AppBootstrapService.instance.settings.darkTheme?.secondaryColor ??
      AppBootstrapService.instance.settings.primaryColor ??
      AppColors.roadikRed;
  static Color get _darkBackground =>
      AppBootstrapService.instance.settings.darkTheme?.backgroundColor ?? const Color(0xFF0E1116);
  static Color get _darkSurface =>
      AppBootstrapService.instance.settings.darkTheme?.surfaceColor ??
      AppBootstrapService.instance.settings.surfaceColor ??
      const Color(0xFF161922);
  static Color get _darkAppBar =>
      AppBootstrapService.instance.settings.darkTheme?.appBarColor ??
      AppBootstrapService.instance.settings.appBarColor ??
      const Color(0xFF0E1116);
  static Color get _darkText =>
      AppBootstrapService.instance.settings.darkTheme?.textColor ?? Colors.white;

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: 'Tajawal',
        primaryColor: _lightPrimary,
        scaffoldBackgroundColor: _lightBackground,
        cardColor: _lightSurface,
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF141722),
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 12.5.sp,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w500,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: _lightAppBar,
          foregroundColor: _lightText,
          elevation: 0,
          centerTitle: true,
        ),
        dividerTheme: DividerThemeData(
          color: AppColors.grey,
          thickness: 1,
          space: 1,
        ),
        colorScheme: ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.secondary,
          surface: AppColors.surfaceLight,
          error: AppColors.error,
          onSurface: Colors.black,
        ).copyWith(
          primary: _lightPrimary,
          secondary: _lightSecondary,
          surface: _lightSurface,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _lightPrimary,
            foregroundColor: Colors.white,
            elevation: 0,
            enableFeedback: false,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(enableFeedback: false),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(enableFeedback: false),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(enableFeedback: false),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(enableFeedback: false),
        ),
        listTileTheme: const ListTileThemeData(enableFeedback: false),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(enableFeedback: false),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: _lightPrimary,
          selectionColor: _lightPrimary.withValues(alpha: 0.3),
          selectionHandleColor: _lightPrimary,
        ),
        iconTheme: IconThemeData(
          color: _lightPrimary,
        ),
        textTheme: TextTheme(
          // For major headings like product titles in grid
          bodyLarge: TextStyle(color: _lightText, fontSize: 15.sp, fontWeight: FontWeight.bold),
          // Default body text
          bodyMedium: TextStyle(color: _lightText, fontSize: 13.sp, fontWeight: FontWeight.w400),
          // Smaller descriptions
          bodySmall: TextStyle(color: _lightText, fontSize: 11.sp, fontWeight: FontWeight.w400),

          // For labels and secondary info
          labelLarge: TextStyle(color: AppColors.darkGrey, fontSize: 16.sp, fontWeight: FontWeight.w600),
          labelMedium: TextStyle(color: AppColors.darkGrey, fontSize: 14.sp, fontWeight: FontWeight.w400),
          labelSmall: TextStyle(color: AppColors.darkGrey, fontSize: 11.sp, fontWeight: FontWeight.w500),

          // For screen titles and main headings
          headlineMedium: TextStyle(color: _lightText, fontSize: 22.sp, fontWeight: FontWeight.bold),
          headlineLarge: TextStyle(color: _lightText, fontSize: 24.sp, fontWeight: FontWeight.bold),
          headlineSmall: TextStyle(color: _lightText, fontSize: 18.sp, fontWeight: FontWeight.bold),

          // For subtitles and section headers
          titleLarge: TextStyle(color: _lightText, fontSize: 17.sp, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(color: _lightText, fontSize: 14.sp, fontWeight: FontWeight.bold),
          titleSmall: TextStyle(color: _lightText, fontSize: 12.sp, fontWeight: FontWeight.w600),

          displayLarge: TextStyle(color: _lightText, fontSize: 36.sp, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(color: _lightText, fontSize: 28.sp, fontWeight: FontWeight.bold),
          displaySmall: TextStyle(color: _lightText, fontSize: 22.sp, fontWeight: FontWeight.bold),
        ),
        extensions: [
          AppColorsExtension(
            barby: AppColors.barby,
            lightBarby: AppColors.lightBarby,
            lightBrown: AppColors.lightBrown,
            deepOrange: AppColors.deepOrange,
            cardBackground: AppColors.cardBackground,
            brown: AppColors.brown,
            grey: AppColors.grey,
            lightGrey: AppColors.lightGrey,
            mediumGrey: AppColors.mediumGrey,
            darkGrey: AppColors.lightBlack,
            primary: _lightPrimary,
            primaryLight: _lightPrimary.withValues(alpha: 0.15),
            success: AppColors.success,
            error: AppColors.error,
          ),
        ],
      );

  static ThemeData get dark => ThemeData.dark().copyWith(
        primaryColor: _darkPrimary,
        scaffoldBackgroundColor: _darkBackground,

        cardColor: _darkSurface,
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF181C26),
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 12.5.sp,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w500,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: _darkAppBar,
          foregroundColor: _darkText,
          elevation: 0,
          centerTitle: true,
        ),
        colorScheme: ColorScheme.dark(
          primary: _darkPrimary,
          onPrimary: Colors.black,
          secondary: _darkSecondary,
          surface: AppColors.surfaceDark,
          error: AppColors.error,
          onSurface: Colors.white,
        ).copyWith(
          primary: _darkPrimary,
          secondary: _darkSecondary,
          surface: _darkSurface,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _darkPrimary,
            foregroundColor: Colors.black,
            elevation: 0,
            enableFeedback: false,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(enableFeedback: false),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(enableFeedback: false),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(enableFeedback: false),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(enableFeedback: false),
        ),
        listTileTheme: const ListTileThemeData(enableFeedback: false),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(enableFeedback: false),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: _darkPrimary,
          selectionColor: _darkPrimary.withValues(alpha: 0.3),
          selectionHandleColor: _darkPrimary,
        ),
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: _darkText, fontSize: 15.sp, fontWeight: FontWeight.bold),
          bodyMedium: TextStyle(color: _darkText, fontSize: 13.sp),
          bodySmall: TextStyle(color: Colors.white70, fontSize: 11.sp),
          titleLarge: TextStyle(color: _darkText, fontSize: 19.sp, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(color: _darkText, fontSize: 14.sp, fontWeight: FontWeight.bold),
          titleSmall: TextStyle(color: _darkText, fontSize: 12.sp, fontWeight: FontWeight.w600),
          labelLarge: TextStyle(color: Colors.white70, fontSize: 16.sp, fontWeight: FontWeight.w600),
          labelMedium: TextStyle(color: Colors.white70, fontSize: 14.sp, fontWeight: FontWeight.w400),
          labelSmall: TextStyle(color: Colors.white70, fontSize: 11.sp, fontWeight: FontWeight.w500),
        ),
        extensions: [
          AppColorsExtension(
            barby: AppColors.barby, // Can adjust for dark mode if needed
            lightBarby: AppColors.lightBarby,
            lightBrown: Color(0xFF2D2D2D), // Adjusted for dark mode? Or keep original
            deepOrange: AppColors.deepOrange,
            cardBackground: Color(0xFF2D2D2D),
            brown: AppColors.brown,
            grey: Color(0xFF424242), // Darker grey for borders
            lightGrey: Color(0xFF2C2C2C), // Very dark grey for backgrounds
            mediumGrey: Color(0xFF383838), // Medium dark for subtle surfaces
            darkGrey: Colors.white70, // Secondary text
            primary: _darkPrimary,
            primaryLight: _darkPrimary.withValues(alpha: 0.15),
            success: AppColors.success,
            error: AppColors.error,
          ),
        ],
      );
}

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color barby;
  final Color lightBarby;
  final Color lightBrown;
  final Color deepOrange;
  final Color cardBackground;
  final Color brown;
  final Color grey;
  final Color lightGrey;
  final Color mediumGrey;
  final Color darkGrey;
  final Color? primary;
  final Color? primaryLight;
  final Color success;
  final Color error;

  const AppColorsExtension({
    required this.barby,
    required this.lightBarby,
    required this.lightBrown,
    required this.deepOrange,
    required this.cardBackground,
    required this.brown,
    required this.grey,
    required this.lightGrey,
    required this.mediumGrey,
    required this.darkGrey,
    this.primary,
    this.primaryLight,
    required this.success,
    required this.error,
  });

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? barby,
    Color? lightBarby,
    Color? lightBrown,
    Color? deepOrange,
    Color? cardBackground,
    Color? brown,
    Color? grey,
    Color? lightGrey,
    Color? mediumGrey,
    Color? darkGrey,
    Color? primary,
    Color? primaryLight,
    Color? success,
    Color? error,
  }) {
    return AppColorsExtension(
      barby: barby ?? this.barby,
      lightBarby: lightBarby ?? this.lightBarby,
      lightBrown: lightBrown ?? this.lightBrown,
      deepOrange: deepOrange ?? this.deepOrange,
      cardBackground: cardBackground ?? this.cardBackground,
      brown: brown ?? this.brown,
      grey: grey ?? this.grey,
      lightGrey: lightGrey ?? this.lightGrey,
      mediumGrey: mediumGrey ?? this.mediumGrey,
      darkGrey: darkGrey ?? this.darkGrey,
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      success: success ?? this.success,
      error: error ?? this.error,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      barby: Color.lerp(barby, other.barby, t)!,
      lightBarby: Color.lerp(lightBarby, other.lightBarby, t)!,
      lightBrown: Color.lerp(lightBrown, other.lightBrown, t)!,
      deepOrange: Color.lerp(deepOrange, other.deepOrange, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      brown: Color.lerp(brown, other.brown, t)!,
      grey: Color.lerp(grey, other.grey, t)!,
      lightGrey: Color.lerp(lightGrey, other.lightGrey, t)!,
      mediumGrey: Color.lerp(mediumGrey, other.mediumGrey, t)!,
      darkGrey: Color.lerp(darkGrey, other.darkGrey, t)!,
      primary: Color.lerp(primary, other.primary, t),
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t),
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}
