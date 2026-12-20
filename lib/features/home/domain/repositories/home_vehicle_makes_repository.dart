import '../entities/home_vehicle_make.dart';

abstract interface class HomeVehicleMakesRepository {
  Future<List<HomeVehicleMake>> getMakes({required String locale});
}
