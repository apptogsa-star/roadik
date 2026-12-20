import 'package:flutter/foundation.dart';
import '../../domain/entities/home_vehicle_make.dart';
import '../../domain/repositories/home_vehicle_makes_repository.dart';

class HomeVehicleMakesController extends ChangeNotifier {
  HomeVehicleMakesController({
    required this.repository,
    List<HomeVehicleMake> featured = const [],
  }) : _featured = List.of(featured),
       makes = List.of(featured);

  final HomeVehicleMakesRepository repository;
  final List<HomeVehicleMake> _featured;
  List<HomeVehicleMake> makes;
  bool loading = false;
  bool failed = false;
  bool _disposed = false;

  Future<void> load(String locale) async {
    if (loading || _disposed) return;
    loading = true;
    failed = false;
    notifyListeners();
    try {
      final catalog = await repository.getMakes(locale: locale);
      if (_disposed) return;
      final seen = <String>{};
      makes = [
        for (final make in catalog)
          if (make.slug.isNotEmpty &&
              make.name.isNotEmpty &&
              seen.add(make.slug.toLowerCase()))
            make.withImage(_imageFor(make)),
      ];
    } catch (_) {
      if (_disposed) return;
      failed = true;
    } finally {
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  String? _imageFor(HomeVehicleMake make) {
    for (final item in _featured) {
      if ((make.id > 0 && item.id == make.id) ||
          item.slug.toLowerCase() == make.slug.toLowerCase()) {
        if (item.imageUrl?.isNotEmpty == true) return item.imageUrl;
      }
    }
    return make.imageUrl;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
