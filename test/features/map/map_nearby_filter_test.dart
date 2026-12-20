import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/map/presentation/widgets/map_nearby_filter.dart';
import 'map_filter_test_app.dart';

void main() {
  testWidgets(
    'requests location on tap, avoids duplicate requests, enables radius after success',
    (tester) async {
      var calls = 0;
      var enabled = false;
      final result = Completer<bool>();
      final loading = <bool>[];
      await tester.pumpWidget(
        mapTestApp(
          StatefulBuilder(
            builder: (context, setState) => MapNearbyFilter(
              enabled: enabled,
              radiusKm: 10,
              hasLocation: false,
              requestLocation: () {
                calls++;
                return result.future;
              },
              onChanged: (value) => setState(() => enabled = value),
              onRadiusChanged: (_) {},
              onLoadingChanged: loading.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('map-nearby-toggle')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('map-nearby-toggle')));
      expect(calls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
      result.complete(true);
      await tester.pumpAndSettle();
      expect(enabled, isTrue);
      expect(loading, [true, false]);
      expect(find.byType(Slider), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('map-nearby-toggle')));
      await tester.pumpAndSettle();
      expect(enabled, isFalse);
      expect(find.byType(Slider), findsNothing);
    },
  );

  testWidgets('permission failure leaves nearby off and allows retry', (
    tester,
  ) async {
    var enabled = false;
    var calls = 0;
    await tester.pumpWidget(
      mapTestApp(
        MapNearbyFilter(
          enabled: false,
          radiusKm: 10,
          hasLocation: false,
          requestLocation: () async {
            calls++;
            return false;
          },
          onChanged: (v) => enabled = v,
          onRadiusChanged: (_) {},
          onLoadingChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-nearby-toggle')));
    await tester.pumpAndSettle();
    expect(enabled, isFalse);
    expect(find.byKey(const ValueKey('map-nearby-error')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('map-nearby-toggle')));
    await tester.pumpAndSettle();
    expect(calls, 2);
  });
}
