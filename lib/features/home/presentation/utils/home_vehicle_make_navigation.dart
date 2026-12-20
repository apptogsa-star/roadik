import 'package:flutter/material.dart';
import '../../domain/entities/home_vehicle_make.dart';
import '../../domain/repositories/home_vehicle_makes_repository.dart';
import '../widgets/home_vehicle_makes_sheet.dart';
import 'home_navigation.dart';

Future<void> openHomeVehicleMake(BuildContext context, String slug) =>
    handleHomeDeepLink(context, {
      'type': 'screen',
      'screen': 'explore',
      'params': {'make': slug, 'intent': 'vehicle', 'focus': 'reels'},
    });

Future<void> showHomeVehicleMakes(
  BuildContext context, {
  List<HomeVehicleMake> featured = const [],
  HomeVehicleMakesRepository? repository,
}) async {
  final selected = await HomeVehicleMakesSheet.show(
    context,
    featured: featured,
    repository: repository,
  );
  if (!context.mounted || selected == null) return;
  await openHomeVehicleMake(context, selected.slug);
}
