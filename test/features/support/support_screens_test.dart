import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/support/data/models/support_ticket_model.dart';
import 'package:roadik/features/support/data/support_api.dart';
import 'package:roadik/features/support/presentation/pages/new_support_request_screen.dart';
import 'package:roadik/features/support/presentation/pages/support_center_screen.dart';
import 'package:roadik/features/support/presentation/pages/support_ticket_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSupportApi extends SupportApi {
  final List<SupportTicket> stubbedTickets;

  _FakeSupportApi({this.stubbedTickets = const []})
      : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<SupportTicket> createTicket({
    required String category,
    required String subject,
    required String body,
  }) async {
    return SupportTicket(
      id: 'test-ticket-id',
      reference: 'TKT-1001',
      category: category,
      subject: subject,
      body: body,
      status: 'open',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<SupportTicketList> getTickets({
    String? status,
    String? category,
    int perPage = 50,
  }) async {
    return SupportTicketList(tickets: stubbedTickets);
  }

  @override
  Future<List<String>> getCategories() async {
    return SupportTicketCategory.values.map((c) => c.value).toList();
  }

  @override
  Future<SupportTicket> getTicket(String reference) async {
    return SupportTicket(
      id: 'test-ticket-id',
      reference: reference,
      category: 'billing',
      subject: 'مشكلة في الاشتراك',
      body: 'لقد قمت بدفع الاشتراك ولم يتم التفعيل.',
      status: 'awaiting_user',
      createdAt: DateTime(2026, 11, 24),
      messages: [
        SupportTicketMessage(
          id: 'msg-1',
          body: 'أهلاً بك، برجاء تزويدنا برقم الإيصال.',
          authorRole: 'admin',
          createdAt: DateTime(2026, 11, 24, 10, 0),
        ),
      ],
    );
  }

  @override
  Future<SupportTicket> replyToTicket({
    required String reference,
    required String body,
  }) async {
    return SupportTicket(
      id: 'test-ticket-id',
      reference: reference,
      category: 'billing',
      subject: 'مشكلة في الاشتراك',
      body: 'لقد قمت بدفع الاشتراك ولم يتم التفعيل.',
      status: 'awaiting_admin',
      createdAt: DateTime(2026, 11, 24),
      messages: [
        SupportTicketMessage(
          id: 'msg-1',
          body: 'أهلاً بك، برجاء تزويدنا برقم الإيصال.',
          authorRole: 'admin',
          createdAt: DateTime(2026, 11, 24, 10, 0),
        ),
        SupportTicketMessage(
          id: 'msg-2',
          body: body,
          authorRole: 'user',
          createdAt: DateTime(2026, 11, 24, 10, 30),
        ),
      ],
    );
  }
}

Widget _buildTestApp({required Widget child}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) {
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
        home: child,
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'is_logged_in': true});
    FlutterSecureStorage.setMockInitialValues({'token': 'mock-jwt-token'});
    await AppPreferences.init();
  });

  testWidgets(
    'SupportCenterScreen renders embedded contact form when user has no tickets',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildTestApp(child: SupportCenterScreen(api: _FakeSupportApi())),
      );
      await tester.pumpAndSettle();

      // Verify Title & Subtitle
      expect(find.text('الدعم'), findsWidgets);
      expect(
        find.text(
          'تواصل مع فريقنا بخصوص الفوترة أو حسابك أو التوثيق أو أي شيء متعلق بالمنصة.',
        ),
        findsOneWidget,
      );

      // Verify Embedded Contact Form inputs and submit button
      expect(find.byKey(const ValueKey('support-subject-input')), findsOneWidget);
      expect(find.byKey(const ValueKey('support-body-input')), findsOneWidget);
      expect(find.byKey(const ValueKey('support-submit-btn')), findsOneWidget);
    },
  );

  testWidgets(
    'SupportCenterScreen renders filter chips and ticket cards when tickets exist',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final sampleTicket = SupportTicket(
        id: 'ticket-1',
        reference: 'SUP-202611-0001',
        category: 'billing',
        subject: 'مشكلة في تفعيل الاشتراك',
        body: 'تم الدفع ولم يتم تفعيل الحساب.',
        status: 'open',
        createdAt: DateTime(2026, 11, 24),
      );

      await tester.pumpWidget(
        _buildTestApp(
          child: SupportCenterScreen(
            api: _FakeSupportApi(stubbedTickets: [sampleTicket]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Action button "+ طلب جديد" exists
      expect(find.byKey(const ValueKey('open-new-request-btn')), findsOneWidget);

      // Status filter chips exist
      expect(find.text('جميع الحالات'), findsOneWidget);
      expect(find.text('مفتوحة'), findsWidgets);

      // Ticket card displayed
      expect(find.text('مشكلة في تفعيل الاشتراك'), findsOneWidget);
      expect(find.text('SUP-202611-0001'), findsOneWidget);
    },
  );

  testWidgets(
    'NewSupportRequestScreen shows web-style contact form, validates inputs and submits',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildTestApp(child: NewSupportRequestScreen(api: _FakeSupportApi())),
      );
      await tester.pumpAndSettle();

      // Verify Title
      expect(find.text('طلب دعم جديد'), findsWidgets);

      // Form validation on empty submit
      await tester.tap(find.byKey(const ValueKey('support-submit-btn')));
      await tester.pumpAndSettle();
      expect(find.text('هذا الحقل مطلوب'), findsWidgets);

      // Fill subject & description
      await tester.enterText(
        find.byKey(const ValueKey('support-subject-input')),
        'مشكلة في تفعيل باقة التاجر',
      );
      await tester.enterText(
        find.byKey(const ValueKey('support-body-input')),
        'تم السداد بنجاح عبر البطاقة ولم يتم تفعيل ميزة النشر حتى الآن.',
      );
      await tester.pumpAndSettle();

      // Tap submit
      await tester.tap(find.byKey(const ValueKey('support-submit-btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('تم إرسال طلب الدعم بنجاح'), findsOneWidget);
    },
  );

  testWidgets(
    'SupportTicketDetailScreen displays ticket header, messages, and allows sending replies',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildTestApp(
          child: SupportTicketDetailScreen(
            ticketReference: 'SUP-202611-0001',
            api: _FakeSupportApi(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('SUP-202611-0001'), findsWidgets);
      expect(find.text('مشكلة في الاشتراك'), findsOneWidget);
      expect(find.text('بانتظار ردك'), findsOneWidget);

      // Verify Initial Message and Admin Reply
      expect(find.text('لقد قمت بدفع الاشتراك ولم يتم التفعيل.'), findsOneWidget);
      expect(find.text('أهلاً بك، برجاء تزويدنا برقم الإيصال.'), findsOneWidget);

      // Type reply
      await tester.enterText(
        find.byKey(const ValueKey('support-reply-input')),
        'رقم الإيصال هو REC-987654321',
      );
      await tester.pumpAndSettle();

      // Tap send reply
      await tester.tap(find.byKey(const ValueKey('support-send-reply-btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      // Verify message added and success toast
      expect(find.text('رقم الإيصال هو REC-987654321'), findsOneWidget);
      expect(find.text('تم إرسال الرد بنجاح'), findsOneWidget);
    },
  );
}
