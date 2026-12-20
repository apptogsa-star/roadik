import 'package:roadik/features/explore/data/discovery_api.dart';
import '../../domain/entities/home_vehicle_make.dart';
import '../../domain/repositories/home_vehicle_makes_repository.dart';

class HomeVehicleMakesRepositoryImpl implements HomeVehicleMakesRepository {
  const HomeVehicleMakesRepositoryImpl(this.api);
  final DiscoveryApi Function() api;

  @override
  Future<List<HomeVehicleMake>> getMakes({required String locale}) async {
    final makes = await api().getVehicleMakes(locale: locale);
    return [
      for (final make in makes)
        HomeVehicleMake(
          id: make.id,
          slug: make.slug,
          name: make.name,
          imageUrl: make.imageUrl,
        ),
    ];
  }
}
