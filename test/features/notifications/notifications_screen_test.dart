import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/notifications/data/notification_api.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/pages/notifications_screen.dart';

class _FakeNotificationApi extends NotificationApi
    implements NotificationRepository {
  _FakeNotificationApi({required this.inbox, required this.unread})
    : super(apiClient: ApiClient(dio: Dio()));

  final NotificationInbox inbox;
  final NotificationUnreadCount unread;
  final List<String> markedRead = [];
  int markAllReadCalls = 0;
  final List<String> filters = [];

  @override
  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  }) async {
    filters.add(filter);
    return inbox;
  }

  @override
  Future<NotificationUnreadCount> getUnreadCount() async => unread;

  @override
  Future<void> markRead(String id) async {
    markedRead.add(id);
  }

  @override
  Future<void> markAllRead() async {
    markAllReadCalls++;
  }
}

Widget _buildTestApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, _) => MaterialApp(
      // Use the legacy test-safe ink splash; Flutter's bundled Material 3
      // shader in this test backend only supports Vulkan.
      theme: ThemeData(useMaterial3: false),
      onGenerateRoute: (settings) => MaterialPageRoute(
        builder: (_) =>
            Scaffold(body: Center(child: Text(settings.name ?? ''))),
        settings: settings,
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('en')],
      locale: const Locale('ar'),
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('notifications screen renders API items and marks tap as read', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final api = _FakeNotificationApi(
      inbox: NotificationInbox(
        available: true,
        unreadCount: 1,
        notifications: const [
          NotificationEntry(
            id: 'f2e9d73e-7797-4908-a980-d0461da249c0',
            notificationType: 'support_ticket_admin_reply',
            title: 'رد جديد من الدعم',
            body: 'افتح التذكرة لمراجعة الرد.',
          ),
        ],
      ),
      unread: const NotificationUnreadCount(available: true, count: 1),
    );

    await tester.pumpWidget(
      _buildTestApp(NotificationsScreen(repository: api)),
    );
    await tester.pumpAndSettle();

    expect(find.text('رد جديد من الدعم'), findsOneWidget);
    expect(find.text('افتح التذكرة لمراجعة الرد.'), findsOneWidget);
    expect(api.filters, ['all']);

    await tester.tap(find.text('رد جديد من الدعم'));
    await tester.pumpAndSettle();
    expect(api.markedRead, ['f2e9d73e-7797-4908-a980-d0461da249c0']);
  });

  testWidgets(
    'notifications remain visible when only unread count is unavailable',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final api = _FakeNotificationApi(
        inbox: NotificationInbox(
          available: true,
          unreadCount: 2,
          notifications: const [
            NotificationEntry(
              id: 'support-available',
              notificationType: 'support_ticket_admin_reply',
              title: 'Support update',
              body: 'Your ticket has a reply.',
            ),
          ],
        ),
        unread: const NotificationUnreadCount(available: false, count: 0),
      );

      await tester.pumpWidget(
        _buildTestApp(NotificationsScreen(repository: api)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Support update'), findsOneWidget);
      expect(
        find.text(
          AppStringsCatalog10.notificationsUnavailable.tr(
            tester.element(find.byType(NotificationsScreen)),
          ),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'notifications screen shows API unavailable state without mock rows',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final api = _FakeNotificationApi(
        inbox: const NotificationInbox(available: false),
        unread: const NotificationUnreadCount(available: false, count: 0),
      );
      await tester.pumpWidget(
        _buildTestApp(NotificationsScreen(repository: api)),
      );
      await tester.pumpAndSettle();

      expect(find.text('الإشعارات غير متاحة مؤقتًا'), findsOneWidget);
      expect(find.text('رد جديد من الدعم'), findsNothing);
      expect(find.text('الونش تحرك وفي الطريق إليك'), findsNothing);
    },
  );

  testWidgets(
    'tapping backend filter pills triggers getNotifications with correct filter parameter',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final api = _FakeNotificationApi(
        inbox: NotificationInbox(
          available: true,
          unreadCount: 3,
          filters: const [
            'all',
            'unread',
            'leads',
            'billing',
            'activity',
            'support',
            'marketing',
          ],
          notifications: const [
            NotificationEntry(
              id: 'billing-1',
              notificationType: 'billing_invoice',
              title: 'فاتورة جديدة',
              body: 'تم إصدار فاتورة اشتراكك بنجاح',
            ),
            NotificationEntry(
              id: 'support-1',
              notificationType: 'support_ticket',
              title: 'تذكرة دعم فني',
              body: 'تم استلام تذكرتك وسيقوم الفريق بمتابعتها',
            ),
          ],
        ),
        unread: const NotificationUnreadCount(available: true, count: 3),
      );

      await tester.pumpWidget(
        _buildTestApp(NotificationsScreen(repository: api)),
      );
      await tester.pumpAndSettle();

      // Initial load filter is 'all'
      expect(api.filters, ['all']);
      expect(find.text('الفوترة'), findsWidgets);
      expect(find.text('الدعم الفني'), findsWidgets);

      // Tap unread filter
      await tester.ensureVisible(
        find.byKey(const Key('notification_filter_unread')),
      );
      await tester.tap(find.byKey(const Key('notification_filter_unread')));
      await tester.pumpAndSettle();
      expect(api.filters.last, 'unread');

      // Tap leads filter
      await tester.ensureVisible(
        find.byKey(const Key('notification_filter_leads')),
      );
      await tester.tap(find.byKey(const Key('notification_filter_leads')));
      await tester.pumpAndSettle();
      expect(api.filters.last, 'leads');

      // Tap billing filter
      await tester.ensureVisible(
        find.byKey(const Key('notification_filter_billing')),
      );
      await tester.tap(find.byKey(const Key('notification_filter_billing')));
      await tester.pumpAndSettle();
      expect(api.filters.last, 'billing');

      // Tap activity filter
      await tester.ensureVisible(
        find.byKey(const Key('notification_filter_activity')),
      );
      await tester.tap(find.byKey(const Key('notification_filter_activity')));
      await tester.pumpAndSettle();
      expect(api.filters.last, 'activity');

      // Tap support filter
      await tester.ensureVisible(
        find.byKey(const Key('notification_filter_support')),
      );
      await tester.tap(find.byKey(const Key('notification_filter_support')));
      await tester.pumpAndSettle();
      expect(api.filters.last, 'support');

      // Tap marketing filter
      await tester.ensureVisible(
        find.byKey(const Key('notification_filter_marketing')),
      );
      await tester.tap(find.byKey(const Key('notification_filter_marketing')));
      await tester.pumpAndSettle();
      expect(api.filters.last, 'marketing');
    },
  );
}
