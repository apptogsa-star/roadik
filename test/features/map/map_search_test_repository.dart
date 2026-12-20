import 'package:roadik/features/map/domain/entities/map_branch.dart';
import 'package:roadik/features/map/domain/entities/map_branch_filters.dart';
import 'package:roadik/features/map/domain/repositories/map_branches_repository.dart';

const searchBranch = MapBranch(
  id: 'care-1',
  name: 'Nasr branch',
  businessName: 'Auto Care',
  businessSlug: 'auto-care',
  category: 'maintenance-repair',
  city: 'القاهرة',
  latitude: 30.05,
  longitude: 31.3,
);

class SearchTestRepository implements MapBranchesRepository {
  final queries = <MapBranchFilters>[];
  Future<List<MapBranch>> Function(MapBranchFilters)? response;
  @override
  Future<List<MapBranch>> getBranches({
    required String locale,
    MapBranchFilters filters = const MapBranchFilters(),
  }) async {
    queries.add(filters);
    return response?.call(filters) ?? [searchBranch];
  }
}
