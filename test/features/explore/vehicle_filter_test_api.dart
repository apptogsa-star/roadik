import 'package:dio/dio.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

class VehicleFilterTestApi extends DiscoveryApi {
  VehicleFilterTestApi() : super(apiClient: ApiClient(dio: Dio()));

  final calls = <Map<String, Object?>>[];
  final modelRequests = <String, Future<List<VehicleModelItem>>>{};
  final generationRequests = <int, Future<List<VehicleLookupItem>>>{};
  Future<List<VehicleLookupItem>>? trimRequest;
  FeedQuery? lastQuery;
  bool failGenerations = false;

  @override
  Future<List<VehicleMakeItem>> getVehicleMakes({String? locale}) async =>
      const [
        VehicleMakeItem(id: 17, slug: 'bmw', name: 'BMW'),
        VehicleMakeItem(id: 1, slug: 'Toyota', name: 'Toyota'),
      ];

  @override
  Future<List<VehicleModelItem>> getVehicleModels({
    required String make,
    String? locale,
  }) {
    calls.add({'kind': 'models', 'make': make});
    return modelRequests[make] ??
        Future.value(const [
          VehicleModelItem(id: 72, slug: '3-series', name: '3 Series'),
          VehicleModelItem(id: 73, slug: '5-series', name: '5 Series'),
        ]);
  }

  @override
  Future<List<VehicleYearItem>> getVehicleYears({
    required String make,
    required String model,
    int? modelId,
    int? generationId,
  }) async {
    calls.add({
      'kind': 'years',
      'model_id': modelId,
      'generation_id': generationId,
    });
    return [
      const VehicleYearItem(value: 2018, label: '2018'),
      if (generationId == null)
        const VehicleYearItem(value: 2024, label: '2024'),
    ];
  }

  @override
  Future<List<VehicleLookupItem>> getVehicleGenerations({
    required String make,
    required String model,
    required int year,
    int? modelId,
  }) {
    calls.add({'kind': 'generations', 'model_id': modelId});
    if (failGenerations) return Future.error(StateError('Unavailable'));
    return generationRequests[modelId] ??
        Future.value(const [
          VehicleLookupItem(id: 79, slug: 'shared-slug', name: 'F30'),
          VehicleLookupItem(id: 80, slug: 'shared-slug', name: 'G20'),
        ]);
  }

  @override
  Future<List<VehicleLookupItem>> getVehicleTrimsByGeneration({
    required String generation,
    int? generationId,
  }) {
    calls.add({'kind': 'trims', 'generation_id': generationId});
    return trimRequest ??
        Future.value(const [
          VehicleLookupItem(id: 121, slug: '320i', name: '320i'),
        ]);
  }

  @override
  Future<List<DiscoveryCategory>> getCategories({
    required String locale,
  }) async => [];

  @override
  Future<DiscoveryPage<FeedReel>> getReels(
    FeedQuery filters, {
    int page = 1,
    int perPage = 20,
  }) async {
    lastQuery = filters;
    return const DiscoveryPage(
      items: [],
      currentPage: 1,
      lastPage: 1,
      total: 0,
    );
  }

  @override
  Future<DiscoveryPage<BusinessSummary>> getBusinesses(
    FeedQuery filters, {
    int page = 1,
    int perPage = 12,
  }) async {
    lastQuery = filters;
    return const DiscoveryPage(
      items: [],
      currentPage: 1,
      lastPage: 1,
      total: 0,
    );
  }
}
