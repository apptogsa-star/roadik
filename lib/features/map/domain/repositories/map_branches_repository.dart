import '../entities/map_branch.dart';

abstract class MapBranchesRepository {
  Future<List<MapBranch>> getBranches({required String locale});
}
