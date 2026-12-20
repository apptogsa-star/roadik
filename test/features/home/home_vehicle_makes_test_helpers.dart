import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/home/domain/entities/home_vehicle_make.dart';
import 'package:roadik/features/home/domain/repositories/home_vehicle_makes_repository.dart';

List<HomeVehicleMake> catalogMakes() => [
  const HomeVehicleMake(id: 19, slug: 'Audi', name: 'Audi'),
  const HomeVehicleMake(id: 17, slug: 'bmw', name: 'BMW'),
  const HomeVehicleMake(id: 1, slug: 'Toyota', name: 'Toyota'),
  for (int i = 3; i < 70; i++)
    HomeVehicleMake(id: 100 + i, slug: 'make-$i', name: 'Make $i'),
];

class TestHomeMakesRepository implements HomeVehicleMakesRepository {
  int calls = 0;
  String? locale;
  Future<List<HomeVehicleMake>> Function()? respond;
  @override
  Future<List<HomeVehicleMake>> getMakes({required String locale}) async {
    calls++;
    this.locale = locale;
    return respond == null ? catalogMakes() : respond!();
  }
}

Widget homeMakesTestApp(
  Widget child, {
  Locale locale = const Locale('en'),
  RouteFactory? onGenerateRoute,
  ThemeData? theme,
  ThemeData Function()? themeBuilder,
}) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder: (_, _) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: themeBuilder?.call() ?? theme,
    onGenerateRoute: onGenerateRoute,
    home: child,
  ),
);
