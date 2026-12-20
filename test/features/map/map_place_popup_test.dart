import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/map/presentation/widgets/map_place_popup_content.dart';

void main() {
  testWidgets(
    'MapPlacePopupContent uses in-app chat instead of WhatsApp and avoids fake phone fallback',
    (tester) async {
      var chatTapped = false;
      String? dialedPhone = 'unset';

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: MapPlacePopupContent(
                place: const {
                  'id': 'branch-1',
                  'name': 'Auto Care Center',
                  'slug': 'auto-care',
                  'category': 'صيانة',
                  'city': 'القاهرة',
                  'branch': 'الفرع الرئيسي',
                  'address': 'مدينة نصر',
                  'phone': null,
                  'latitude': 30.0444,
                  'longitude': 31.2357,
                  'isLive': true,
                },
                onDirections: (_, _) async {},
                onChat: () async {
                  chatTapped = true;
                },
                onPhoneCall: (phone) async {
                  dialedPhone = phone;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('واتساب'), findsNothing);
      expect(find.byKey(const ValueKey('map-place-chat-btn')), findsOneWidget);
      expect(find.byKey(const ValueKey('map-place-call-btn')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('map-place-chat-btn')));
      await tester.pump();
      expect(chatTapped, isTrue);

      await tester.tap(find.byKey(const ValueKey('map-place-call-btn')));
      await tester.pump();
      expect(dialedPhone, isNull);
    },
  );
}
