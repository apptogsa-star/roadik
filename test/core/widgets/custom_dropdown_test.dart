import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';

void main() {
  Widget buildDropdownApp({
    String? selectedValue,
    required List<String> options,
    ValueChanged<String?>? onChanged,
    String? label,
    String? hint,
    bool isRequired = false,
  }) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomDropdown<String>(
              label: label ?? 'الماركة',
              hint: hint ?? 'اختر الماركة',
              value: selectedValue,
              isRequired: isRequired,
              roadikItems: options
                  .map((e) => RoadikDropdownItem<String>(value: e, label: e))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('CustomDropdown renders field with hint and opens sheet on tap',
      (tester) async {
    String? chosen;
    final brands = ['تويوتا', 'مرسيدس', 'بي إم دبليو', 'هيونداي', 'كيا', 'نيسان', 'أودي', 'هوندا'];

    await tester.pumpWidget(
      buildDropdownApp(
        options: brands,
        onChanged: (val) => chosen = val,
      ),
    );
    await tester.pumpAndSettle();

    // Field is visible
    expect(find.text('الماركة'), findsOneWidget);
    expect(find.text('اختر الماركة'), findsOneWidget);

    // Tap to open selection sheet
    await tester.tap(find.text('اختر الماركة'));
    await tester.pumpAndSettle();

    // Sheet is opened and shows title and search bar (since > 6 items)
    expect(find.text('الماركة'), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('تويوتا'), findsOneWidget);
    expect(find.text('مرسيدس'), findsOneWidget);

    // Search for a specific brand
    await tester.enterText(find.byType(TextField), 'أودي');
    await tester.pumpAndSettle();

    final itemFinder = find.widgetWithText(InkWell, 'أودي');
    expect(itemFinder, findsOneWidget);
    expect(find.widgetWithText(InkWell, 'تويوتا'), findsNothing);

    // Select the filtered brand
    await tester.tap(itemFinder);
    await tester.pumpAndSettle();

    // Sheet closes and value is selected
    expect(chosen, equals('أودي'));
    expect(find.text('أودي'), findsOneWidget);
  });

  testWidgets('CustomDropdown backward compatibility with DropdownMenuItem',
      (tester) async {
    String? selected = 'قاهرة';
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: CustomDropdown<String>(
              hint: 'اختر المحافظة',
              value: selected,
              items: const [
                DropdownMenuItem(value: 'قاهرة', child: Text('القاهرة')),
                DropdownMenuItem(value: 'جيزة', child: Text('الجيزة')),
              ],
              onChanged: (val) => selected = val,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('القاهرة'), findsOneWidget);

    // Tap to change
    await tester.tap(find.text('القاهرة'));
    await tester.pumpAndSettle();

    expect(find.text('الجيزة'), findsOneWidget);
    await tester.tap(find.text('الجيزة'));
    await tester.pumpAndSettle();

    expect(selected, equals('جيزة'));
  });
}
