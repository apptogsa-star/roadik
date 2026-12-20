import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/map/presentation/widgets/map_active_filter_chips.dart';
import 'map_filter_test_app.dart';

void main() {
  for (final locale in ['ar', 'en']) {
    testWidgets(
      '$locale chips fit small screens and each filter can be removed',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        final removed = <MapActiveFilter>[];
        var cleared = false;
        await tester.pumpWidget(
          mapTestApp(
            Align(
              alignment: Alignment.topCenter,
              child: MapActiveFilterChips(
                category: locale == 'ar' ? 'ميكانيكا' : 'Mechanic',
                region: 'القاهرة',
                area: 'مدينة نصر',
                radiusKm: 15,
                onRemove: removed.add,
                onClear: () => cleared = true,
              ),
            ),
            locale: Locale(locale),
          ),
        );
        await tester.pumpAndSettle();
        for (final kind in MapActiveFilter.values) {
          final chip = find.byKey(ValueKey('map-filter-chip-${kind.name}'));
          expect(chip, findsOneWidget);
          await tester.tap(
            find.descendant(
              of: chip,
              matching: find.byIcon(Icons.close_rounded),
            ),
          );
        }
        expect(removed, MapActiveFilter.values);
        await tester.tap(
          find.text(locale == 'ar' ? 'مسح الفلاتر' : 'Clear filters'),
        );
        expect(cleared, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
