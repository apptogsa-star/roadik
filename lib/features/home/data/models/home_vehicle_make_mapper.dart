import 'package:roadik/core/app_config/models/home_contract.dart';
import '../../domain/entities/home_vehicle_make.dart';

class HomeVehicleMakeMapper {
  static List<HomeVehicleMake> fromSection(HomeSection section) => [
    for (final item in section.items)
      HomeVehicleMake(
        id: int.tryParse('${item.raw['id']}') ?? 0,
        slug: (item.raw['slug'] ?? item.raw['name'] ?? '').toString(),
        name: (item.raw['name'] ?? item.raw['slug'] ?? '').toString(),
        imageUrl: (item.raw['image_url'] ?? item.raw['image'])?.toString(),
      ),
  ];
}
