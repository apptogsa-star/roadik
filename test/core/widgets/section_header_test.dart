import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/widgets/section_header.dart';

void main() {
  testWidgets('SectionHeader renders title in primary color as a single unified Text', (tester) async {
    const primaryColor = Color(0xFFE52E2E);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              primary: primaryColor,
            ),
          ),
          home: Scaffold(
            body: SectionHeader(
              title: 'سيارات مستعملة ومميزة',
              subtitle: 'أفضل العروض الحصرية',
              actionLabel: 'عرض الكل',
              onActionPressed: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Verify title is rendered as a single Text widget with primary color
    final titleFinder = find.text('سيارات مستعملة ومميزة');
    expect(titleFinder, findsOneWidget);

    final textWidget = tester.widget<Text>(titleFinder);
    expect(textWidget.style?.color, equals(primaryColor));
    expect(find.text('عرض الكل'), findsOneWidget);
    expect(find.text('أفضل العروض الحصرية'), findsOneWidget);
  });
}
