import 'package:flutter/foundation.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/domain/vehicle_filter_selection.dart';

enum VehicleLookupStage { makes, models, years, generations, trims }

class VehicleFilterController extends ChangeNotifier {
  VehicleFilterController({
    required this.api,
    required this.locale,
    VehicleFilterSelection initial = const VehicleFilterSelection(),
    List<VehicleMakeItem> makes = const [],
  }) : _initial = initial,
       selection = initial,
       makes = List.of(makes);

  final DiscoveryApi api;
  final String locale;
  final VehicleFilterSelection _initial;
  VehicleFilterSelection selection;
  List<VehicleMakeItem> makes;
  List<VehicleModelItem> models = [];
  List<VehicleYearItem> years = [];
  List<VehicleLookupItem> generations = [];
  List<VehicleLookupItem> trims = [];
  List<VehicleYearItem> _modelYears = [];
  final _loading = <VehicleLookupStage>{};
  final _errors = <VehicleLookupStage>{};
  int _revision = 0;
  bool _disposed = false;

  bool isLoading(VehicleLookupStage stage) => _loading.contains(stage);
  bool get hasError => _errors.isNotEmpty;
  bool get isBusy => _loading.isNotEmpty;
  String? get generationKey =>
      selection.generationId?.toString() ?? selection.generation;
  String? get trimKey => selection.trimId?.toString() ?? selection.trim;

  bool _current(int revision) => !_disposed && revision == _revision;
  void _emit() {
    if (!_disposed) notifyListeners();
  }

  int _begin() {
    _loading.clear();
    _errors.clear();
    return ++_revision;
  }

  Future<void> initialize() async {
    var revision = _revision;
    if (makes.isEmpty) {
      await _load(
        VehicleLookupStage.makes,
        revision,
        () => api.getVehicleMakes(locale: locale),
        (items) => makes = items,
      );
    }
    if (!_current(revision) || _initial.make == null) return;
    var request = selectMake(_initial.make);
    revision = _revision;
    await request;
    if (!_current(revision) || _initial.model == null) return;
    request = selectModel(_initial.model);
    revision = _revision;
    await request;
    if (!_current(revision)) return;
    final key = _initial.generationId?.toString() ?? _initial.generation;
    if (key != null) {
      request = selectGeneration(key);
      revision = _revision;
      await request;
    }
    if (!_current(revision)) return;
    selectYear(_initial.year);
    selectTrim(_initial.trimId?.toString() ?? _initial.trim);
  }

  Future<void> selectMake(String? key) async {
    final revision = _begin();
    final make = makes
        .where((item) => item.slug.toLowerCase() == key?.toLowerCase())
        .firstOrNull;
    selection = VehicleFilterSelection(make: make?.slug);
    models = [];
    years = [];
    _modelYears = [];
    generations = [];
    trims = [];
    _emit();
    if (make == null) return;
    await _load(
      VehicleLookupStage.models,
      revision,
      () => api.getVehicleModels(make: make.slug, locale: locale),
      (items) => models = items,
    );
  }

  Future<void> selectModel(String? key) async {
    final revision = _begin();
    final make = selection.make;
    final model = models
        .where((item) => item.slug == key || item.id.toString() == key)
        .firstOrNull;
    selection = VehicleFilterSelection(
      make: make,
      model: model?.slug,
      modelId: model?.id,
    );
    years = [];
    _modelYears = [];
    generations = [];
    trims = [];
    _emit();
    if (make == null || model == null) return;
    await Future.wait([
      _load(
        VehicleLookupStage.years,
        revision,
        () => api.getVehicleYears(
          make: make,
          model: model.slug,
          modelId: model.id,
        ),
        _setModelYears,
      ),
      _load(
        VehicleLookupStage.generations,
        revision,
        () => api.getVehicleGenerations(
          make: make,
          model: model.slug,
          modelId: model.id,
          year: 0,
        ),
        (items) => generations = items,
      ),
    ]);
  }

  Future<void> selectGeneration(String? key) async {
    final revision = _begin();
    final generation =
        generations
            .where((item) => (item.id?.toString() ?? item.slug) == key)
            .firstOrNull ??
        generations.where((item) => item.slug == key).firstOrNull;
    final previous = selection;
    selection = VehicleFilterSelection(
      make: previous.make,
      model: previous.model,
      modelId: previous.modelId,
      year: generation == null ? previous.year : null,
      generation: generation?.slug,
      generationId: generation?.id,
    );
    trims = [];
    years = _modelYears;
    _emit();
    if (generation == null) {
      if (_modelYears.isEmpty && previous.modelId != null) {
        await _load(
          VehicleLookupStage.years,
          revision,
          () => api.getVehicleYears(
            make: previous.make!,
            model: previous.model!,
            modelId: previous.modelId,
          ),
          _setModelYears,
        );
      }
      return;
    }
    await Future.wait([
      _load(
        VehicleLookupStage.trims,
        revision,
        () => api.getVehicleTrimsByGeneration(
          generation: generation.slug,
          generationId: generation.id,
        ),
        (items) => trims = items,
      ),
      if (generation.id != null)
        _load(
          VehicleLookupStage.years,
          revision,
          () => api.getVehicleYears(
            make: previous.make!,
            model: previous.model!,
            generationId: generation.id,
          ),
          (items) {
            years = items;
            selectYear(previous.year);
          },
        ),
    ]);
  }

  void selectYear(int? year) {
    final previous = selection;
    selection = VehicleFilterSelection(
      make: previous.make,
      model: previous.model,
      modelId: previous.modelId,
      generation: previous.generation,
      generationId: previous.generationId,
      trim: previous.trim,
      trimId: previous.trimId,
      year: years.any((item) => item.value == year) ? year : null,
    );
    _emit();
  }

  void _setModelYears(List<VehicleYearItem> items) {
    years = items;
    _modelYears = items;
  }

  void selectTrim(String? key) {
    final trim =
        trims
            .where((item) => (item.id?.toString() ?? item.slug) == key)
            .firstOrNull ??
        trims.where((item) => item.slug == key).firstOrNull;
    final previous = selection;
    selection = VehicleFilterSelection(
      make: previous.make,
      model: previous.model,
      modelId: previous.modelId,
      year: previous.year,
      generation: previous.generation,
      generationId: previous.generationId,
      trim: trim?.slug,
      trimId: trim?.id,
    );
    _emit();
  }

  Future<void> retry() async {
    final previous = selection;
    if (_errors.contains(VehicleLookupStage.makes)) {
      await initialize();
    } else if (_errors.contains(VehicleLookupStage.models)) {
      await selectMake(previous.make);
    } else if (_errors.contains(VehicleLookupStage.generations)) {
      await selectModel(previous.model);
    } else if (previous.generation != null) {
      await selectGeneration(generationKey);
    } else {
      await selectModel(previous.model);
    }
  }

  Future<void> _load<T>(
    VehicleLookupStage stage,
    int revision,
    Future<List<T>> Function() request,
    ValueChanged<List<T>> apply,
  ) async {
    if (!_current(revision)) return;
    _errors.remove(stage);
    _loading.add(stage);
    _emit();
    try {
      final items = await request();
      if (_current(revision)) apply(items);
    } catch (_) {
      if (_current(revision)) _errors.add(stage);
    } finally {
      if (_current(revision)) {
        _loading.remove(stage);
        _emit();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
