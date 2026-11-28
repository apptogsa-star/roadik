import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/stores/data/models/shop_details_model.dart';
import 'package:roadik/features/stores/presentation/pages/store_details/widgets/store_header.dart';

Widget _buildTestApp(ShopDetails store) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, child) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar'), Locale('en')],
        locale: const Locale('ar'),
        theme: ThemeData(
          useMaterial3: false,
          splashFactory: NoSplash.splashFactory,
        ),
        home: Scaffold(body: StoreHeader(store: store)),
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mockStore = ShopDetails(
    id: 42,
    providerId: 10,
    categoryId: 2,
    name: 'ط§ظ„ط£ظ‡ط±ط§ظ… ظ„ظ„ط³ظٹط§ط±ط§طھ',
    views: 120,
    slug: 'al-ahram-auto',
    description: 'ظ…ط¹ط±ط¶ ط³ظٹط§ط±ط§طھ ظˆطµظٹط§ظ†ط© ظ…ط¹طھظ…ط¯ط©',
    status: 'active',
    isActive: true,
    deliveryPrice: '0',
    reviewsCount: 15,
    productsCount: 8,
    isFavorite: false,
    isFollowing: false,
  );

  testWidgets(
    'store header share button opens share sheet and copies store URL',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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

      await tester.pumpWidget(_buildTestApp(mockStore));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byKey(const ValueKey('store-share-button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('store-share-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('مشاركة النشاط التجاري'), findsOneWidget);
      expect(find.text('نسخ الرابط'), findsOneWidget);
      expect(
        find.text('https://www.goroadik.com/stores/al-ahram-auto'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('copy-store-link')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(copiedText, 'https://www.goroadik.com/stores/al-ahram-auto');
      expect(find.text('تم نسخ رابط النشاط التجاري'), findsOneWidget);
    },
  );
}
