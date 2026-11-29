import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/main_screen/presentation/widgets/custom_bottom_nav_bar.dart';

void main() {
  testWidgets('Center add button in light theme has primary background and white icon', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            bottomNavigationBar: CustomBottomNavBar(
              selectedIndex: 0,
              onItemTapped: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final faIcons = find.byType(FaIcon);
    expect(faIcons, findsWidgets);

    final plusIconFinder = find.byWidgetPredicate(
      (widget) => widget is FaIcon && widget.icon?.codePoint == FontAwesomeIcons.plus.codePoint,
    );
    expect(plusIconFinder, findsOneWidget);

    final faIcon = tester.widget<FaIcon>(plusIconFinder);
    expect(faIcon.color, equals(Colors.white));

    final container = tester.widget<Container>(
      find.ancestor(of: plusIconFinder, matching: find.byType(Container)).first,
    );
    final boxDecoration = container.decoration as BoxDecoration;
    expect(boxDecoration.color, equals(AppColors.primary));
  });

  testWidgets('Center add button in dark theme has secondary yellow background and black icon', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            bottomNavigationBar: CustomBottomNavBar(
              selectedIndex: 0,
              onItemTapped: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final faIcons = find.byType(FaIcon);
    expect(faIcons, findsWidgets);

    final plusIconFinder = find.byWidgetPredicate(
      (widget) => widget is FaIcon && widget.icon?.codePoint == FontAwesomeIcons.plus.codePoint,
    );
    expect(plusIconFinder, findsOneWidget);

    final faIcon = tester.widget<FaIcon>(plusIconFinder);
    expect(faIcon.color, equals(Colors.black));

    final container = tester.widget<Container>(
      find.ancestor(of: plusIconFinder, matching: find.byType(Container)).first,
    );
    final boxDecoration = container.decoration as BoxDecoration;
    expect(boxDecoration.color, equals(AppColors.secondary));
  });
}
