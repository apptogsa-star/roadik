class VehicleFilterSelection {
  const VehicleFilterSelection({
    this.make,
    this.model,
    this.year,
    this.generation,
    this.trim,
    this.modelId,
    this.generationId,
    this.trimId,
  });

  final String? make;
  final String? model;
  final int? year;
  final String? generation;
  final String? trim;
  final int? modelId;
  final int? generationId;
  final int? trimId;
}
