import 'package:dio/dio.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/notifications/data/notification_api.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/pages/notification_preferences_sheet.dart';
import 'package:roadik/features/notifications/presentation/pages/notifications_screen.dart';

class _FakePreferencesRepo extends NotificationApi
    implements NotificationRepository {
  _FakePreferencesRepo() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  }) async => const NotificationInbox(
    available: true,
    unreadCount: 1,
    notifications: [
      NotificationEntry(
        id: 'notif-1',
        notificationType: 'general',
        title: 'تنبيه تجريبي',
        body: 'تفاصيل التنبيه',
      ),
    ],
  );

  @override
  Future<NotificationUnreadCount> getUnreadCount() async =>
      const NotificationUnreadCount(available: true, count: 1);

  @override
  Future<void> markAllRead() async {}

  @override
  Future<NotificationPreferences> getPreferences() async =>
      const NotificationPreferences(
        values: {
          'notify_leads_in_app': true,
          'notify_leads_email': true,
          'notify_leads_whatsapp': false,
          'notify_leads_live_alert': true,
          'notify_leads_push': true,
          'notify_billing_in_app': true,
          'notify_billing_email': true,
          'notify_billing_whatsapp': false,
        },
        capabilities: {},
        categories: {},
      );

  @override
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) async => preferences;
}

Widget _wrapWithTheme({
  required ThemeData Function() buildTheme,
  required Widget home,
  Locale locale = const Locale('ar'),
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, _) => MaterialApp(
      theme: buildTheme().copyWith(splashFactory: NoSplash.splashFactory),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('en')],
      locale: locale,
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'AppTheme sets white snackBar contentTextStyle in light and dark',
    (tester) async {
      ThemeData? lightTheme;
      ThemeData? darkTheme;
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, _) {
            lightTheme = AppTheme.light;
            darkTheme = AppTheme.dark;
            return const SizedBox.shrink();
          },
        ),
      );
      expect(lightTheme?.snackBarTheme.contentTextStyle?.color, Colors.white);
      expect(darkTheme?.snackBarTheme.contentTextStyle?.color, Colors.white);
    },
  );

  testWidgets('AppToast renders high-contrast text in dark and light modes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.88;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    BuildContext? capturedContext;
    await tester.pumpWidget(
      _wrapWithTheme(
        buildTheme: () => AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AppToast.showSuccess(capturedContext!, 'تم حفظ الإعدادات');
    await tester.pump();

    final darkSnackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(darkSnackBar.padding, EdgeInsets.zero);
    expect(darkSnackBar.dismissDirection, DismissDirection.horizontal);
    final darkText = tester.widget<Text>(find.text('تم حفظ الإعدادات'));
    expect(darkText.style?.color, Colors.white);

    await tester.pumpWidget(
      _wrapWithTheme(
        buildTheme: () => AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AppToast.showWarning(capturedContext!, 'تنبيه وضع فاتح');
    await tester.pump();

    final lightText = tester.widget<Text>(find.text('تنبيه وضع فاتح'));
    expect(lightText.style?.color, const Color(0xFF111827));
    final warningIcon = tester.widget<Icon>(
      find.byIcon(Icons.warning_amber_rounded),
    );
    expect(warningIcon.color, const Color(0xFFD97706));
  });

  testWidgets(
    'NotificationPreferencesSheet uses AppToast with white text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.88;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = _FakePreferencesRepo();
      await tester.pumpWidget(
        _wrapWithTheme(
          buildTheme: () => AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) =>
                        NotificationPreferencesSheet(repository: repo),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('إعدادات الإشعارات'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NotificationPreferencesSheet),
          matching: find.byIcon(Icons.tune_rounded),
        ),
        findsNothing,
      );

      await tester.tap(find.text('حفظ الإعدادات'));
      await tester.pumpAndSettle();

      final toastText = tester.widget<Text>(
        find.text('تم حفظ إعدادات الإشعارات بنجاح'),
      );
      expect(toastText.style?.color, Colors.white);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    },
  );

  testWidgets('NotificationsScreen mark-all-read uses legible AppToast', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.88;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = _FakePreferencesRepo();
    await tester.pumpWidget(
      _wrapWithTheme(
        buildTheme: () => AppTheme.dark,
        home: NotificationsScreen(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    final screenContext = tester.element(find.byType(NotificationsScreen));

    expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    await tester.tap(find.byKey(const Key('notification_mark_all_read_btn')));
    await tester.pumpAndSettle();

    final expectedMessage = AppStringsCatalog07.allNotificationsMarkedRead.tr(
      screenContext,
    );
    final toastText = tester.widget<Text>(find.text(expectedMessage));
    expect(toastText.style?.color, Colors.white);
  });

  testWidgets(
    'NotificationsScreen and NotificationPreferencesSheet follow English locale',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.88;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = _FakePreferencesRepo();
      await tester.pumpWidget(
        _wrapWithTheme(
          buildTheme: () => AppTheme.dark,
          locale: const Locale('en'),
          home: NotificationsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 new'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Unread'), findsOneWidget);
      expect(find.text('1 جديدة'), findsNothing);

      await tester.tap(find.byKey(const Key('notification_preferences_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Notification Settings'), findsOneWidget);
      expect(find.text('Leads & CRM Alerts'), findsOneWidget);
      expect(find.text('Billing & Subscription Alerts'), findsOneWidget);
      expect(find.text('Save Settings'), findsOneWidget);
      expect(find.text('حفظ الإعدادات'), findsNothing);

      await tester.tap(find.text('Save Settings'));
      await tester.pumpAndSettle();

      expect(
        find.text('Notification settings saved successfully'),
        findsOneWidget,
      );
    },
  );
}
