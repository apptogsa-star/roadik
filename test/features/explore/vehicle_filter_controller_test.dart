import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/domain/vehicle_filter_selection.dart';
import 'package:roadik/features/explore/presentation/controllers/vehicle_filter_controller.dart';
import 'vehicle_filter_test_api.dart';

void main() {
  late VehicleFilterTestApi api;
  late VehicleFilterController state;

  setUp(() async {
    api = VehicleFilterTestApi();
    state = VehicleFilterController(api: api, locale: 'ar');
    await state.initialize();
  });
  tearDown(() => state.dispose());

  test(
    'model selection loads generations with model_id before choosing a year',
    () async {
      await state.selectMake('bmw');
      await state.selectModel('3-series');
      expect(
        api.calls
            .where((call) => call['kind'] == 'generations')
            .single['model_id'],
        72,
      );
      expect(state.generations, hasLength(2));
      expect(state.selection.year, isNull);
    },
  );

  test(
    'duplicate generation slugs retain separate IDs and trims use the selected one',
    () async {
      await state.selectMake('bmw');
      await state.selectModel('3-series');
      await state.selectGeneration('80');
      state.selectTrim('121');
      expect(state.selection.generationId, 80);
      expect(state.generationKey, '80');
      expect(
        api.calls
            .where((call) => call['kind'] == 'trims')
            .single['generation_id'],
        80,
      );
      expect(state.selection.trimId, 121);
    },
  );

  test('changing a model clears its year, generation, and trim', () async {
    await state.selectMake('bmw');
    await state.selectModel('3-series');
    await state.selectGeneration('79');
    state.selectTrim('121');
    state.selectYear(2018);
    await state.selectModel('5-series');
    expect(state.selection.modelId, 73);
    expect(state.selection.year, isNull);
    expect(state.selection.generationId, isNull);
    expect(state.selection.trimId, isNull);
    expect(state.trims, isEmpty);
  });

  test(
    'generation years clear an incompatible year and clearing generation restores model years',
    () async {
      await state.selectMake('bmw');
      await state.selectModel('3-series');
      state.selectYear(2024);
      await state.selectGeneration('79');
      expect(state.selection.year, isNull);
      expect(state.years.map((item) => item.value), [2018]);
      await state.selectGeneration(null);
      expect(state.years.map((item) => item.value), [2018, 2024]);
    },
  );

  test(
    'a slow response for a previous make cannot overwrite the current models',
    () async {
      final slow = Completer<List<VehicleModelItem>>();
      api.modelRequests['bmw'] = slow.future;
      final previous = state.selectMake('bmw');
      await state.selectMake('Toyota');
      slow.complete(const [
        VehicleModelItem(id: 999, slug: 'stale', name: 'Old'),
      ]);
      await previous;
      expect(state.selection.make, 'Toyota');
      expect(state.models.any((item) => item.id == 999), isFalse);
      expect(state.isLoading(VehicleLookupStage.models), isFalse);
    },
  );

  test(
    'slow generation and trim responses are discarded after the parent changes',
    () async {
      final slow = Completer<List<VehicleLookupItem>>();
      await state.selectMake('bmw');
      api.generationRequests[72] = slow.future;
      final previous = state.selectModel('3-series');
      await state.selectModel('5-series');
      slow.complete(const [
        VehicleLookupItem(id: 999, slug: 'old', name: 'Old'),
      ]);
      await previous;
      expect(state.generations.any((item) => item.id == 999), isFalse);
      final trims = Completer<List<VehicleLookupItem>>();
      api.trimRequest = trims.future;
      final previousGeneration = state.selectGeneration('79');
      await state.selectMake(null);
      trims.complete(const [
        VehicleLookupItem(id: 999, slug: 'old', name: 'Old'),
      ]);
      await previousGeneration;
      expect(state.trims, isEmpty);
      expect(state.selection.make, isNull);
    },
  );

  test(
    'a network failure remains retryable instead of masquerading as an empty catalog',
    () async {
      await state.selectMake('bmw');
      api.failGenerations = true;
      await state.selectModel('3-series');
      expect(state.hasError, isTrue);
      api.failGenerations = false;
      await state.retry();
      expect(state.hasError, isFalse);
      expect(state.generations, hasLength(2));
    },
  );

  test(
    'reopening restores make, model, generation, year, and trim IDs',
    () async {
      final restored = VehicleFilterController(
        api: api,
        locale: 'en',
        initial: const VehicleFilterSelection(
          make: 'bmw',
          model: '3-series',
          modelId: 72,
          generation: 'shared-slug',
          generationId: 80,
          year: 2018,
          trim: '320i',
          trimId: 121,
        ),
      );
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.selection.modelId, 72);
      expect(restored.selection.generationId, 80);
      expect(restored.selection.year, 2018);
      expect(restored.selection.trimId, 121);
    },
  );

  test(
    'closing the sheet while loading cannot notify a disposed controller',
    () async {
      final pending = Completer<List<VehicleModelItem>>();
      api.modelRequests['bmw'] = pending.future;
      final closed = VehicleFilterController(
        api: api,
        locale: 'ar',
        makes: state.makes,
      );
      final request = closed.selectMake('bmw');
      closed.dispose();
      pending.complete([]);
      await expectLater(request, completes);
    },
  );
}
