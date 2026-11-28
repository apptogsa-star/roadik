import '../../domain/entities/map_branch.dart';
import '../../domain/repositories/map_branches_repository.dart';
import '../map_branches_api.dart';

class MapBranchesRepositoryImpl implements MapBranchesRepository {
  const MapBranchesRepositoryImpl({required MapBranchesApi api}) : _api = api;

  final MapBranchesApi _api;

  @override
  Future<List<MapBranch>> getBranches({required String locale}) =>
      _api.getBranches(locale: locale);
}
