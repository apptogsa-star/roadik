import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/features/categories/domain/entities/category.dart';
import 'package:roadik/features/categories/domain/repositories/category_repository.dart';
import 'package:roadik/features/map/presentation/pages/roadik_map_screen.dart';
import 'package:roadik/features/map/presentation/widgets/map_filter_sheet.dart';
import 'package:roadik/features/map/presentation/widgets/map_place_popup.dart';
import '../../core/location/location_test_fakes.dart';
import 'map_filter_test_app.dart';
import 'map_search_test_repository.dart';

class _Categories implements CategoryRepository {
  @override
  Future<Either<Failure, List<Category>>> getCategories({
    bool flat = false,
  }) async => const Right([
    Category(
      id: 1,
      slug: 'maintenance-repair',
      name: 'Maintenance',
      subCategories: [
        SubCategory(id: 2, slug: 'mechanics', name: 'Mechanic', categoryId: 1),
      ],
    ),
  ]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> mount(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(mapTestApp(child));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'filter search previews server results and selection applies without Apply',
    (tester) async {
      final repository = SearchTestRepository();
      MapFilterResult? result;
      await mount(
        tester,
        MapFilterSheet(
          mapRepository: repository,
          categoryRepository: _Categories(),
          onApply: (value) => result = value,
        ),
      );
      await tester.enterText(
        find.byKey(const Key('map-filter-search')),
        'care',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-search-result-care-1')), findsOneWidget);
      expect(repository.queries.single.search, 'care');
      await tester.tap(find.byKey(const Key('map-search-result-care-1')));
      await tester.pumpAndSettle();
      expect(result?.focusBranch?.id, 'care-1');
      expect(result?.searchQuery, 'care');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'keyboard search applies text and category children come from API',
    (tester) async {
      MapFilterResult? result;
      await mount(
        tester,
        MapFilterSheet(
          categoryRepository: _Categories(),
          onApply: (value) => result = value,
        ),
      );
      expect(find.text('الأكثر شيوعًا'), findsNothing);
      await tester.tap(
        find.byKey(const Key('map-category-maintenance-repair-86')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-subcategory-mechanics')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('map-filter-search')),
        'care',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(result?.selectedCategory, 'mechanics');
      expect(result?.searchQuery, 'care');
    },
  );

  testWidgets(
    'main search reuses one request and selecting a result opens its map popup',
    (tester) async {
      final repository = SearchTestRepository();
      await mount(
        tester,
        RoadikMapScreen(
          mapRepository: repository,
          locationRepository: FakeLocationRepository(),
        ),
      );
      await tester.enterText(find.byType(TextField).first, 'care');
      await tester.pump(const Duration(milliseconds: 360));
      await tester.pumpAndSettle();
      expect(
        repository.queries.length,
        2,
      ); // initial map + search, no extra autocomplete request
      await tester.tap(find.byKey(const Key('map-search-result-care-1')));
      await tester.pumpAndSettle();
      expect(find.byType(MapPlacePopup), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'region and category remain visible on empty results and clear independently',
    (tester) async {
      final repository = SearchTestRepository();
      await mount(
        tester,
        RoadikMapScreen(
          mapRepository: repository,
          locationRepository: FakeLocationRepository(),
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-filters')));
      await tester.pumpAndSettle();
      tester
          .widget<CustomDropdown<String>>(
            find.byKey(const Key('map-governorate')),
          )
          .onChanged!('القاهرة');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('map-category-maintenance-repair-86')),
      );
      repository.response = (_) async => [];
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();
      final region = find.byKey(const Key('map-filter-chip-region'));
      final category = find.byKey(const Key('map-filter-chip-category'));
      expect(region, findsOneWidget);
      expect(category, findsOneWidget);
      tester.widget<InputChip>(category).onDeleted!();
      await tester.pumpAndSettle();
      expect(category, findsNothing);
      expect(region, findsOneWidget);
      expect(repository.queries.last.category, isNull);
      tester.widget<InputChip>(region).onDeleted!();
      await tester.pumpAndSettle();
      expect(region, findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
