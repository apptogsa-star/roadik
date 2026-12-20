import '../entities/map_branch.dart';
import '../entities/map_branch_filters.dart';

abstract class MapBranchesRepository {
  Future<List<MapBranch>> getBranches({
    required String locale,
    MapBranchFilters filters = const MapBranchFilters(),
  });
}
