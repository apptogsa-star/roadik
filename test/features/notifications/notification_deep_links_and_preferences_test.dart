import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/notification_interactions.dart';
import 'package:roadik/features/notifications/presentation/pages/notification_preferences_sheet.dart';
import 'package:roadik/features/notifications/presentation/pages/notifications_screen.dart';

class _CapabilitiesPreferencesRepository implements NotificationRepository {
  _CapabilitiesPreferencesRepository(this.initial);

  final NotificationPreferences initial;
  NotificationPreferences? saved;

  @override
  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  }) async => const NotificationInbox(available: true);

  @override
  Future<NotificationUnreadCount> getUnreadCount() async =>
      const NotificationUnreadCount(available: true, count: 0);

  @override
  Future<void> markAllRead() async {}

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<NotificationPreferences> getPreferences() async => initial;

  @override
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) async {
    saved = preferences;
    return preferences;
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
    await AppPreferences().setLoggedIn(false);
    AppNavigator.clearPendingDeepLinkAfterLogin();
  });
  group('FCM deep link payload parsing (§4)', () {
    test(
      'decodes stringified JSON deep_link and distinguishes chat vs portal_lead',
      () {
        final chatLink = FcmService.parseDeepLinkPayload({
          'type': 'lead_message_received',
          'lead_reference': 'LED-FALLBACK',
          'channel': 'phone',
          'deep_link': jsonEncode({
            'type': 'screen',
            'screen': 'chat',
            'params': {'reference': 'LED-ABC123'},
          }),
        });
        expect(chatLink, {
          'type': 'screen',
          'screen': 'chat',
          'params': {'reference': 'LED-ABC123'},
        });

        final portalLink = FcmService.parseDeepLinkPayload({
          'type': 'lead_received',
          'lead_reference': 'LED-XYZ789',
          'channel': 'phone',
          'deep_link': jsonEncode({
            'type': 'screen',
            'screen': 'portal_lead',
            'params': {'reference': 'LED-XYZ789'},
          }),
        });
        expect(portalLink?['screen'], 'portal_lead');
        expect(portalLink?['params']?['reference'], 'LED-XYZ789');
      },
    );

    test(
      'returns null safely when deep_link JSON is malformed or non-screen',
      () {
        expect(
          FcmService.parseDeepLinkPayload({
            'lead_reference': 'LED-123',
            'channel': 'chat',
            'deep_link': '{not-valid-json',
          }),
          isNull,
        );
        expect(
          FcmService.parseDeepLinkPayload({
            'lead_reference': 'LED-123',
            'deep_link': jsonEncode({'type': 'url', 'url': '/leads/LED-123'}),
          }),
          isNull,
        );
      },
    );
  });

  group('Inbox tap routing via unified DeepLinkRouter (§1-§5)', () {
    testWidgets(
      'routes every documented notification screen and ignores data.url / unknown screens',
      (tester) async {
        final routes = <String?>[];
        final args = <Object?>[];
        final markedIds = <String>[];

        final entries = <String, NotificationEntry>{
          'chat': const NotificationEntry(
            id: 'n-chat',
            notificationType: 'lead_message_received',
            title: 'Chat',
            body: 'Body',
            data: {'url': '/business-portal/leads/LED-ABC123'},
            deepLink: {
              'type': 'screen',
              'screen': 'chat',
              'params': {'reference': 'LED-ABC123'},
            },
          ),
          'portal_lead': const NotificationEntry(
            id: 'n-lead',
            notificationType: 'lead_received',
            title: 'Lead',
            body: 'Body',
            deepLink: {
              'type': 'screen',
              'screen': 'portal_lead',
              'params': {'reference': 'LED-XYZ789'},
            },
          ),
          'feed': const NotificationEntry(
            id: 'n-feed',
            notificationType: 'reel_liked',
            title: 'Reel',
            body: 'Body',
            deepLink: {
              'type': 'screen',
              'screen': 'feed',
              'params': {'reel': 'summer-sale'},
            },
          ),
          'billing': const NotificationEntry(
            id: 'n-billing',
            notificationType: 'subscription_activated',
            title: 'Billing',
            body: 'Body',
            deepLink: {
              'type': 'screen',
              'screen': 'billing_subscription',
              'params': {},
            },
          ),
          'verification': const NotificationEntry(
            id: 'n-verify',
            notificationType: 'business_verification_approved',
            title: 'Verify',
            body: 'Body',
            deepLink: {
              'type': 'screen',
              'screen': 'business_verification',
              'params': {},
            },
          ),
          'ticket': const NotificationEntry(
            id: 'n-ticket',
            notificationType: 'support_ticket_admin_reply',
            title: 'Ticket',
            body: 'Body',
            deepLink: {
              'type': 'screen',
              'screen': 'support_ticket',
              'params': {'reference': 'SUP-1001'},
            },
          ),
          'support': const NotificationEntry(
            id: 'n-support',
            notificationType: 'support_ticket_opened',
            title: 'Support',
            body: 'Body',
            deepLink: {'type': 'screen', 'screen': 'support', 'params': {}},
          ),
          'home': const NotificationEntry(
            id: 'n-home',
            notificationType: 'welcome_new_user',
            title: 'Welcome',
            body: 'Body',
            deepLink: {'type': 'screen', 'screen': 'home', 'params': {}},
          ),
          'notifications': const NotificationEntry(
            id: 'n-self',
            notificationType: 'something_new',
            title: 'Inbox',
            body: 'Body',
            deepLink: {
              'type': 'screen',
              'screen': 'notifications',
              'params': {},
            },
          ),
          'unknown': const NotificationEntry(
            id: 'n-unknown',
            notificationType: 'lead_received',
            title: 'Unknown',
            body: 'Body',
            data: {'url': '/business-portal/leads/LED-NOPE'},
            deepLink: {
              'type': 'screen',
              'screen': 'future_unimplemented_screen',
              'params': {},
            },
          ),
        };

        await AppPreferences().setLoggedIn(true);
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(splashFactory: NoSplash.splashFactory),
            onGenerateRoute: (settings) {
              routes.add(settings.name);
              args.add(settings.arguments);
              return MaterialPageRoute(builder: (_) => const Scaffold());
            },
            home: Scaffold(
              body: Builder(
                builder: (context) => SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final entry in entries.entries)
                        TextButton(
                          onPressed: () =>
                              NotificationInteractions.openNotification(
                                context,
                                entry.value,
                                markRead: (item) => markedIds.add(item.id),
                              ),
                          child: Text(entry.key),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        Future<void> tapAndPop(String key) async {
          await tester.ensureVisible(find.text(key));
          await tester.tap(find.text(key));
          await tester.pumpAndSettle();
          final nav = tester.state<NavigatorState>(find.byType(Navigator));
          if (nav.canPop()) {
            nav.pop();
            await tester.pumpAndSettle();
          }
        }

        await tapAndPop('chat');
        expect(routes.last, AppRoutes.chatDetail);
        expect((args.last as Map)['reference'], 'LED-ABC123');

        await tapAndPop('portal_lead');
        expect(routes.last, AppRoutes.leads);
        expect((args.last as Map)['reference'], 'LED-XYZ789');

        await tapAndPop('feed');
        expect(routes.last, AppRoutes.main);
        expect((args.last as Map)['initialIndex'], 3);
        expect((args.last as Map)['initialReelSlug'], 'summer-sale');

        await tapAndPop('billing');
        expect(routes.last, AppRoutes.planAndLimits);

        await tapAndPop('verification');
        expect(routes.last, AppRoutes.businessVerification);

        await tapAndPop('ticket');
        expect(routes.last, AppRoutes.supportTicketDetail);
        expect(args.last, 'SUP-1001');

        await tapAndPop('support');
        expect(routes.last, AppRoutes.supportCenter);

        await tapAndPop('home');
        expect(routes.last, AppRoutes.main);
        expect((args.last as Map)['initialIndex'], 0);

        final countBeforeNoOps = routes.length;
        await tapAndPop('notifications');
        await tapAndPop('unknown');
        expect(routes.length, countBeforeNoOps);
        expect(markedIds, containsAll(['n-self', 'n-unknown']));
      },
    );

    testWidgets(
      'AppNavigator.openDeepLink routes FCM support_ticket and feed via navigatorKey',
      (tester) async {
        await AppPreferences().setLoggedIn(true);
        final routes = <String?>[];
        final args = <Object?>[];

        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: AppNavigator.navigatorKey,
            onGenerateRoute: (settings) {
              routes.add(settings.name);
              args.add(settings.arguments);
              return MaterialPageRoute(builder: (_) => const Scaffold());
            },
            home: const Scaffold(),
          ),
        );

        expect(
          AppNavigator.openDeepLink({
            'type': 'screen',
            'screen': 'support_ticket',
            'params': {'reference': 'SUP-555'},
          }),
          isTrue,
        );
        expect(routes.last, AppRoutes.supportTicketDetail);
        expect(args.last, 'SUP-555');

        expect(
          AppNavigator.openDeepLink({
            'type': 'screen',
            'screen': 'feed',
            'params': {'reel': 'promo-reel'},
          }),
          isTrue,
        );
        expect(routes.last, AppRoutes.main);
        expect((args.last as Map)['initialReelSlug'], 'promo-reel');

        expect(
          AppNavigator.openDeepLink({
            'type': 'screen',
            'screen': 'review_invite',
            'params': {'lead_reference': 'LED-REV01'},
          }),
          isFalse,
        );
      },
    );
  });

  group('NotificationPreferencesSheet capabilities & categories (§6)', () {
    testWidgets(
      'disables unavailable channels, displays server category titles, and saves all 8 keys',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _CapabilitiesPreferencesRepository(
          const NotificationPreferences(
            // Deliberately partial map to verify defaults merge cleanly before PUT
            values: {
              'notify_leads_in_app': true,
              'notify_leads_email': true,
              'notify_leads_whatsapp': true,
              'notify_leads_push': true,
            },
            capabilities: {
              'has_email': false,
              'has_phone': false,
              'fcm_enabled': false,
              'whatsapp_leads_available': true,
            },
            categories: {
              'leads': 'Customer Leads',
              'billing': 'Subscriptions & Invoices',
            },
          ),
        );

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(
              locale: const Locale('en'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: Scaffold(
                body: NotificationPreferencesSheet(repository: repo),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Server category titles are honored
        expect(find.text('Customer Leads'), findsOneWidget);
        expect(find.text('Subscriptions & Invoices'), findsOneWidget);

        // Capability hints shown for disabled channels
        expect(
          find.text('Add an email address to enable this channel'),
          findsNWidgets(2),
        );
        expect(
          find.text('Add a phone number to enable WhatsApp'),
          findsNWidgets(2),
        );
        expect(
          find.text(
            'Push notifications are currently unavailable on the server',
          ),
          findsOneWidget,
        );

        // The independent sound switch is merged into Leads without a standalone section or hint.
        final switches = tester
            .widgetList<Switch>(find.byType(Switch))
            .toList();
        expect(switches.length, 9);
        expect(switches.where((s) => s.onChanged == null).length, 5);
        expect(switches.where((s) => s.onChanged != null).length, 4);
        expect(find.text('App notification sound'), findsOneWidget);
        expect(find.text('Sounds'), findsNothing);
        expect(
          find.text(
            'Play a sound for new notifications. Message sounds are independent.',
          ),
          findsNothing,
        );
        final soundTile = find.byKey(
          const ValueKey('general-notification-sound'),
        );
        await tester.ensureVisible(soundTile);
        await tester.tap(soundTile);
        await tester.pumpAndSettle();
        final localPreferences = await SharedPreferences.getInstance();
        expect(localPreferences.getBool('notification_sound_enabled'), isFalse);

        // Saving sends the 8 existing keys and the optional sound preference.
        await tester.ensureVisible(find.text('Save Settings'));
        await tester.tap(find.text('Save Settings'));
        await tester.pumpAndSettle();

        expect(repo.saved, isNotNull);
        expect(repo.saved!.values.length, 9);
        expect(repo.saved!.values['notification_sound_enabled'], isFalse);
        expect(repo.saved!.values['notify_leads_email'], isFalse);
        expect(repo.saved!.values['notify_billing_email'], isFalse);
        expect(repo.saved!.values['notify_leads_whatsapp'], isFalse);
        expect(repo.saved!.values['notify_billing_whatsapp'], isFalse);
        expect(repo.saved!.values['notify_leads_in_app'], isTrue);
      },
    );

    testWidgets(
      '401 unauthorized shows RoadikGuestPlaceholder on Inbox and friendly message on Preferences',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final unauthRepo = _UnauthorizedNotificationRepository();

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
              home: NotificationsScreen(repository: unauthRepo),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RoadikGuestPlaceholder), findsOneWidget);
        expect(
          find.byKey(const Key('notification_preferences_btn')),
          findsNothing,
        );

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
                body: NotificationPreferencesSheet(repository: unauthRepo),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('DioException'), findsNothing);
        expect(find.textContaining('يرجى تسجيل الدخول'), findsOneWidget);
      },
    );

    testWidgets(
      'reel_liked falls back to data.reel_slug when deep_link.params omits reel',
      (tester) async {
        final args = <Object?>[];
        await tester.pumpWidget(
          MaterialApp(
            onGenerateRoute: (settings) {
              args.add(settings.arguments);
              return MaterialPageRoute(builder: (_) => const Scaffold());
            },
            home: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  NotificationInteractions.openNotification(
                    context,
                    const NotificationEntry(
                      id: 'n-like',
                      notificationType: 'reel_liked',
                      title: 'إعجاب جديد',
                      body: 'أعجب أحدهم بالريل الخاص بك',
                      data: {'reel_slug': 'my-own-reel'},
                      deepLink: {
                        'type': 'screen',
                        'screen': 'feed',
                        'params': {},
                      },
                    ),
                    markRead: (_) {},
                  );
                },
                child: const Text('tap'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('tap'));
        await tester.pumpAndSettle();

        expect((args.last as Map)['initialIndex'], 3);
        expect((args.last as Map)['initialReelSlug'], 'my-own-reel');
      },
    );
  });
}

class _UnauthorizedNotificationRepository implements NotificationRepository {
  DioException _dio401(String path) => DioException(
    requestOptions: RequestOptions(path: path),
    response: Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 401,
    ),
    type: DioExceptionType.badResponse,
  );

  @override
  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  }) async => throw _dio401('notifications');

  @override
  Future<NotificationUnreadCount> getUnreadCount() async =>
      throw _dio401('notifications/unread-count');

  @override
  Future<void> markAllRead() async {}

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<NotificationPreferences> getPreferences() async =>
      throw _dio401('notification-preferences');

  @override
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) async => throw _dio401('notification-preferences');
}
