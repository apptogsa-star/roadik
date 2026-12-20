import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/features/categories/domain/repositories/category_repository.dart';
import 'package:roadik/features/home/data/models/home_response_model.dart';
import 'package:roadik/features/home/data/repositories/home_repository.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_location_service.dart';
import 'package:roadik/features/products/domain/repositories/product_repository.dart';
import '../../core/location/location_test_fakes.dart';

class _Home implements HomeRepository {
  final coordinates = <(String?, String?)>[];
  @override
  Future<Either<Failure, HomeResponse>> getHomeData({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  }) async {
    coordinates.add((lat, lng));
    return Right(
      HomeResponse.fromJson({
        'status': true,
        'data': {'sections': []},
      }),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Products implements ProductRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Categories implements CategoryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Home home;
  late FakeLocationRepository location;
  late HomeCubit cubit;
  setUp(() {
    home = _Home();
    location = FakeLocationRepository();
    cubit = HomeCubit(
      repository: home,
      productRepository: _Products(),
      categoryRepository: _Categories(),
      locationService: HomeLocationService(repository: location),
    );
  });
  tearDown(() => cubit.close());

  test(
    'visible Home can request first-visit permission; API still loads on denial',
    () async {
      await cubit.initializeHome(requestLocationPermission: true);
      expect(location.requests, [LocationRequest.firstHomeVisit]);
      expect(home.coordinates.single, (null, null));
      expect(cubit.state.homePayload, isNotNull);
      expect(cubit.state.isLoadingCategories, isFalse);
      expect(cubit.state.homeError, isNull);
    },
  );

  test(
    'background Home load stays passive; granted location reaches repository',
    () async {
      location.result = LocationAccess.available(locationFix());
      await cubit.initializeHome();
      expect(location.requests, [LocationRequest.passive]);
      expect(home.coordinates.single, ('30.0444', '31.2357'));
    },
  );
}
