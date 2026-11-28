import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/chat/presentation/pages/seller_profile_screen.dart';

void main() {
  test('duplicate Phone lead prefers the server dial URL', () {
    final result = LeadContactResult.fromJson({
      'status': false,
      'message': 'Already recorded',
      'data': {
        'duplicate': true,
        'reference': 'lead-17',
        'contact': {'phone_url': 'tel:+201234567890'},
      },
    });

    expect(result.duplicate, isTrue);
    expect(result.reference, 'lead-17');
    expect(result.preferredPhoneUrl('tel:+201000000000'), 'tel:+201234567890');
  });

  testWidgets('a live profile without a phone number has no Call action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => const MaterialApp(
          home: SellerProfileScreen(
            publicId: 'live-business',
            sellerName: 'Live Business',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('اتصال'), findsNothing);
  });

  testWidgets('a demo profile keeps its Call action', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => const MaterialApp(
          home: SellerProfileScreen(
            publicId: 'demo-business',
            sellerName: 'Demo Business',
            isDemo: true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('اتصال'), findsOneWidget);
  });
}
