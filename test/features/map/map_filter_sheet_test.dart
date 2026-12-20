import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/features/categories/domain/entities/category.dart';
import 'package:roadik/features/categories/domain/repositories/category_repository.dart';
import 'package:roadik/features/map/presentation/widgets/map_filter_sheet.dart';
import 'map_filter_test_app.dart';

class _Categories implements CategoryRepository {
  @override
  Future<Either<Failure, List<Category>>> getCategories({
    bool flat = false,
  }) async => const Right([
    Category(id: 100, name: 'Server service', slug: 'server-service'),
  ]);
  @override
  Future<Either<Failure, Category>> getCategoryDetails(String slug) =>
      throw UnimplementedError();
}

void main() {
  Future<void> mount(WidgetTester tester, MapFilterSheet sheet) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(mapTestApp(sheet));
    await tester.pumpAndSettle();
  }

  testWidgets('uses server categories and submits a canonical city slug', (
    tester,
  ) async {
    MapFilterResult? applied;
    await mount(
      tester,
      MapFilterSheet(
        initialGovernorate: 'القاهرة',
        initialArea: 'مدينة نصر',
        categoryRepository: _Categories(),
        onApply: (value) => applied = value,
      ),
    );
    expect(find.text('Server service'), findsOneWidget);
    final city = tester.widget<CustomDropdown<String>>(
      find.byKey(const ValueKey('map-city')),
    );
    expect(city.initialValue, 'nasr-city');
    await tester.ensureVisible(
      find.byKey(const ValueKey('map-category-server-service-86')),
    );
    await tester.tap(
      find.byKey(const ValueKey('map-category-server-service-86')),
    );
    await tester.tap(find.byType(ElevatedButton));
    expect(applied?.selectedCategory, 'server-service');
    expect(applied?.area, 'nasr-city');
  });

  testWidgets('clearing governorate also clears the area', (tester) async {
    MapFilterResult? applied;
    await mount(
      tester,
      MapFilterSheet(
        initialGovernorate: 'القاهرة',
        initialArea: 'nasr-city',
        onApply: (value) => applied = value,
      ),
    );
    final governorate = tester.widget<CustomDropdown<String>>(
      find.byKey(const ValueKey('map-governorate')),
    );
    expect(governorate.allowClear, isTrue);
    governorate.onChanged!(null);
    await tester.pump();
    await tester.tap(find.byType(ElevatedButton));
    expect(applied?.governorate, isNull);
    expect(applied?.area, isNull);
  });

  testWidgets(
    'applying waits for location and submits selected radius after success',
    (tester) async {
      final position = Completer<bool>();
      MapFilterResult? applied;
      await mount(
        tester,
        MapFilterSheet(
          requestUserLocation: () => position.future,
          onApply: (value) => applied = value,
        ),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('map-nearby-toggle')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('map-nearby-toggle')));
      await tester.pump();
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      position.complete(true);
      await tester.pumpAndSettle();
      final slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChanged!(5);
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      expect(applied?.onlyNear, isTrue);
      expect(applied?.nearbyRadiusKm, 5);
      expect(tester.takeException(), isNull);
    },
  );
}
