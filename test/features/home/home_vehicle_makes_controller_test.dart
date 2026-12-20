import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/home/domain/entities/home_vehicle_make.dart';
import 'package:roadik/features/home/presentation/controllers/home_vehicle_makes_controller.dart';
import 'home_vehicle_makes_test_helpers.dart';

void main() {
  test(
    'catalog includes non-featured makes and retains Home images and API slug case',
    () async {
      final repository = TestHomeMakesRepository();
      final controller = HomeVehicleMakesController(
        repository: repository,
        featured: const [
          HomeVehicleMake(
            id: 1,
            slug: 'toyota',
            name: 'Toyota',
            imageUrl: 'https://example.com/toyota.webp',
          ),
        ],
      );
      addTearDown(controller.dispose);
      await controller.load('ar');
      expect(controller.makes, hasLength(70));
      final toyota = controller.makes.singleWhere((make) => make.id == 1);
      expect(toyota.slug, 'Toyota');
      expect(toyota.imageUrl, 'https://example.com/toyota.webp');
      expect(repository.locale, 'ar');
      expect(repository.calls, 1);
    },
  );

  test(
    'failure keeps featured choices and retry loads the complete catalog',
    () async {
      final repository = TestHomeMakesRepository()
        ..respond = () async => throw StateError('offline');
      final controller = HomeVehicleMakesController(
        repository: repository,
        featured: catalogMakes().take(2).toList(),
      );
      addTearDown(controller.dispose);
      await controller.load('en');
      expect(controller.failed, isTrue);
      expect(controller.makes, hasLength(2));
      repository.respond = null;
      await controller.load('en');
      expect(controller.failed, isFalse);
      expect(controller.makes, hasLength(70));
    },
  );

  test(
    'concurrent loads are not duplicated and closing during a load is safe',
    () async {
      final pending = Completer<List<HomeVehicleMake>>();
      final repository = TestHomeMakesRepository()
        ..respond = () => pending.future;
      final controller = HomeVehicleMakesController(repository: repository);
      var notifications = 0;
      controller.addListener(() => notifications++);
      final load = controller.load('en');
      await controller.load('en');
      expect(repository.calls, 1);
      controller.dispose();
      pending.complete(catalogMakes());
      await load;
      expect(notifications, 1);
    },
  );
}
