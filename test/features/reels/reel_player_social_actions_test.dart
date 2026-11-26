import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

void main() {
  testWidgets('reel follow control can follow and unfollow the creator', (
    tester,
  ) async {
    await _pumpPlayer(tester);
    final follow = find.byKey(const ValueKey('follow-author-Roadik Demo'));

    expect(
      find.descendant(of: follow, matching: find.byIcon(Icons.add)),
      findsOneWidget,
    );
    await tester.tap(follow);
    await tester.pump();
    expect(
      find.descendant(of: follow, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
    await tester.tap(follow);
    await tester.pump();
    expect(
      find.descendant(of: follow, matching: find.byIcon(Icons.add)),
      findsOneWidget,
    );
  });

  testWidgets('reel menu opens the report form and completes a demo report', (
    tester,
  ) async {
    await _pumpPlayer(tester);

    await tester.tap(find.byKey(const ValueKey('reel-more-menu')));
    await tester.pumpAndSettle();
    final reportOption = find.text('Report reel');
    if (reportOption.evaluate().isNotEmpty) {
      await tester.tap(reportOption);
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.byKey(const ValueKey('reel-report-reason-policyViolation')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('reel-report-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Demo report submitted'), findsOneWidget);
  });

  testWidgets('share action offers a reel link to copy', (tester) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText =
              (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pumpPlayer(tester);

    await tester.tap(find.byKey(const ValueKey('reel-share-button')));
    await tester.pumpAndSettle();

    expect(find.text('Share reel'), findsOneWidget);
    expect(find.text('Copy reel link'), findsOneWidget);
    expect(
      find.textContaining('https://www.goroadik.com/feed?reel=demo-reel'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('copy-reel-link')));
    await tester.pumpAndSettle();
    expect(copiedText, 'https://www.goroadik.com/feed?reel=demo-reel');
    expect(find.text('Reel link copied'), findsOneWidget);
  });
}

Future<void> _pumpPlayer(WidgetTester tester) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        locale: const Locale('en'),
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: TikTokStyleReelPlayer(
          reels: const [
            ReelVideoItem(
              id: 'demo-reel',
              videoUrl: 'assets/missing-demo-video.mp4',
              thumbnailUrl: 'assets/missing-demo-thumbnail.webp',
              authorName: 'Roadik Demo',
              authorCategory: 'Workshop',
              title: 'Demo reel',
              isDemoData: true,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
}
