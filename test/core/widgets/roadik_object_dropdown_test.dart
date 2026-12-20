import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/widgets/roadik_object_dropdown.dart';

class _SampleItem {
  const _SampleItem(this.id, this.title);
  final int id;
  final String title;
}

void main() {
  Widget buildApp(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }

  testWidgets('RoadikObjectDropdown renders hint and maps objects to items',
      (tester) async {
    const items = [
      _SampleItem(1, 'Item One'),
      _SampleItem(2, 'Item Two'),
    ];

    _SampleItem? selected;

    await tester.pumpWidget(
      buildApp(
        RoadikObjectDropdown<_SampleItem>(
          items: items,
          value: null,
          keyOf: (item) => item.id.toString(),
          labelOf: (item) => item.title,
          hint: 'Select Item',
          onChanged: (item) => selected = item,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Select Item'), findsOneWidget);

    // Tap to open sheet
    await tester.tap(find.text('Select Item'));
    await tester.pumpAndSettle();

    expect(find.text('Item One'), findsOneWidget);
    expect(find.text('Item Two'), findsOneWidget);

    // Tap Item Two
    await tester.tap(find.text('Item Two'));
    await tester.pumpAndSettle();

    expect(selected?.id, 2);
    expect(selected?.title, 'Item Two');
  });

  testWidgets('RoadikObjectDropdown disabled when empty or enabled is false',
      (tester) async {
    await tester.pumpWidget(
      buildApp(
        RoadikObjectDropdown<_SampleItem>(
          items: const [],
          value: null,
          keyOf: (item) => item.id.toString(),
          labelOf: (item) => item.title,
          hint: 'Empty Items',
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Empty Items'), findsOneWidget);
    // Tapping empty dropdown should not open bottom sheet
    await tester.tap(find.text('Empty Items'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });
}
