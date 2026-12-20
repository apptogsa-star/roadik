import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/merchant_flow/billing/billing_api.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/features/reels/authoring/live_reel_authoring_screen.dart';
import 'package:roadik/features/reels/authoring/reel_authoring_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBillingApi extends BillingApi {
  _FakeBillingApi({required this.subscription, this.nextSubscription})
      : super(apiClient: ApiClient(dio: Dio()));

  final BillingSubscription subscription;
  final BillingSubscription? nextSubscription;
  int calls = 0;

  @override
  Future<BillingSubscription> getSubscription() async {
    calls++;
    if (calls > 1 && nextSubscription != null) return nextSubscription!;
    return subscription;
  }
}

class _FakeDiscoveryApi extends DiscoveryApi {
  _FakeDiscoveryApi({this.categories = const []})
      : super(apiClient: ApiClient(dio: Dio()));

  final List<DiscoveryCategory> categories;

  @override
  Future<List<DiscoveryCategory>> getCategories({String? locale}) async =>
      categories;
}

class _FakeReelAuthoringApi extends ReelAuthoringApi {
  _FakeReelAuthoringApi({
    this.canPublishDraft = true,
    this.vehicleOptionsByResource = const {},
    this.categories = const [],
    this.categoryOptionsError,
    this.managedReelData,
    this.serviceReelsAwaitingVerification = false,
  }) : super(apiClient: ApiClient(dio: Dio()));

  final bool canPublishDraft;
  final Map<String, List<ReelCatalogOption>> vehicleOptionsByResource;
  final List<DiscoveryCategory> categories;
  final Object? categoryOptionsError;
  final Map<String, dynamic>? managedReelData;
  final bool serviceReelsAwaitingVerification;
  final List<String> requestedVehicleResources = [];
  final List<Map<String, dynamic>> updatePayloads = [];
  int categoryOptionsCalls = 0;

  @override
  Future<List<DiscoveryCategory>> categoryOptions({String? locale}) async {
    categoryOptionsCalls++;
    if (categoryOptionsError != null) throw categoryOptionsError!;
    return categories;
  }

  @override
  Future<ReelCategoryOptionsResult> categoryOptionsResult({
    String? locale,
  }) async => ReelCategoryOptionsResult(
    categories: await categoryOptions(locale: locale),
    serviceReelsAwaitingVerification: serviceReelsAwaitingVerification,
  );

  @override
  Future<List<ReelCatalogOption>> vehicleOptions(
    String resource, {
    Map<String, dynamic>? query,
  }) async {
    requestedVehicleResources.add(resource);
    return vehicleOptionsByResource[resource] ?? const [];
  }

  @override
  Future<String> uploadMedia(XFile file, ReelMediaType mediaType) async =>
      'tok-123';

  @override
  Future<ManagedReel> createDraft(ReelDraftInput input) async =>
      ManagedReel.fromData({
        'id': 'reel-new-1',
        'caption': input.caption,
        'actions': {'can_publish': canPublishDraft},
      });

  @override
  Future<ManagedReel> getManage(String id) async => ManagedReel.fromData(
    managedReelData ?? {'id': id, 'caption': 'Existing reel', 'price': '500'},
  );

  @override
  Future<ManagedReel> update(String id, Map<String, dynamic> data) async {
    updatePayloads.add(Map<String, dynamic>.from(data));
    return ManagedReel.fromData({'id': id, ...data});
  }
}

class _FakeOwnerPortalApi extends OwnerPortalApi {
  _FakeOwnerPortalApi() : super(apiClient: ApiClient(dio: Dio()));

  final List<String> publishedIds = [];

  @override
  Future<void> publishCreatedReel(
    String reelId, {
    required bool canPublish,
  }) async {
    publishedIds.add(reelId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'mock-token'});
    SharedPreferences.setMockInitialValues({
      'is_logged_in': true,
      'token': 'mock-token',
    });
    await AppPreferences.init();
  });

  testWidgets(
      'LiveReelAuthoringScreen displays listing usage card matching web parity',
      (tester) async {
    final fakeSubscription = BillingSubscription.fromJson({
      'on_included_plan': true,
      'effective_plan': {
        'name': 'باقة الأعمال المضمّنة',
        'badge': 'مجاني',
      },
      'usage': {
        'listings_used': 1,
        'listings_limit': null,
      },
    });

    final fakeBilling = _FakeBillingApi(subscription: fakeSubscription);
    final fakeDiscovery = _FakeDiscoveryApi();
    final fakeAuthoring = _FakeReelAuthoringApi();
    final fakePortal = _FakeOwnerPortalApi();

    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool openedLimits = false;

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
          routes: {
            AppRoutes.planAndLimits: (context) {
              openedLimits = true;
              return const Scaffold(body: Text('Plan & Limits'));
            },
          },
          home: LiveReelAuthoringScreen(
            billingApi: fakeBilling,
            discoveryApi: fakeDiscovery,
            api: fakeAuthoring,
            portalApi: fakePortal,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify card is rendered
    expect(find.byKey(const ValueKey('authoring-listing-usage-card')),
        findsOneWidget);

    // Verify usage text (1 / غير محدود)
    expect(find.text('1 / غير محدود'), findsOneWidget);

    // Verify badge text
    expect(find.text('مجاني · باقة الأعمال المضمّنة'), findsOneWidget);

    // Verify "عرض الحدود" button is present and tap navigates
    final viewLimitsBtn =
        find.byKey(const ValueKey('authoring-view-limits-btn'));
    expect(viewLimitsBtn, findsOneWidget);

    await tester.tap(viewLimitsBtn);
    await tester.pumpAndSettle();

    expect(openedLimits, isTrue);
  });

  testWidgets(
      'LiveReelAuthoringScreen does not display listing usage card when editing an existing reel',
      (tester) async {
    final fakeSubscription = BillingSubscription.fromJson({
      'on_included_plan': true,
      'effective_plan': {
        'name': 'باقة الأعمال المضمّنة',
        'badge': 'مجاني',
      },
      'usage': {
        'listings_used': 1,
        'listings_limit': null,
      },
    });

    final fakeBilling = _FakeBillingApi(subscription: fakeSubscription);
    final fakeDiscovery = _FakeDiscoveryApi();
    final fakeAuthoring = _FakeReelAuthoringApi();
    final fakePortal = _FakeOwnerPortalApi();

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
          home: LiveReelAuthoringScreen(
            reelId: 'reel-999',
            billingApi: fakeBilling,
            discoveryApi: fakeDiscovery,
            api: fakeAuthoring,
            portalApi: fakePortal,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify card is NOT rendered when editing
    expect(find.byKey(const ValueKey('authoring-listing-usage-card')),
        findsNothing);
  });

  testWidgets(
    'LiveReelAuthoringScreen renders English media dropzone hints when locale is en',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeSubscription = BillingSubscription.fromJson({
        'on_included_plan': false,
        'effective_plan': {'name': 'Starter', 'badge': 'Free'},
        'usage': {'listings_used': 0, 'listings_limit': 5},
      });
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
            home: LiveReelAuthoringScreen(
              billingApi: _FakeBillingApi(subscription: fakeSubscription),
              discoveryApi: _FakeDiscoveryApi(),
              api: _FakeReelAuthoringApi(),
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Tap to choose a reel video'));
      expect(find.text('Tap to choose a reel video'), findsOneWidget);
      expect(find.text('MP4, MOV (max 60 seconds)'), findsOneWidget);
      expect(find.text('اضغط لاختيار فيديو للريل'), findsNothing);

      await tester.ensureVisible(find.text('Photos'));
      await tester.tap(find.text('Photos'));
      await tester.pumpAndSettle();

      expect(find.text('Tap to choose photos'), findsOneWidget);
      expect(find.text('JPG, PNG (up to 10 photos)'), findsOneWidget);
      expect(find.text('اضغط لاختيار مجموعة صور'), findsNothing);
    },
  );

  testWidgets(
    'Embedded publish shows success toast, refreshes quota to 0 remaining, and offers clean reset',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final beforePublish = BillingSubscription.fromJson({
        'on_included_plan': true,
        'effective_plan': {'name': 'الباقة المجانية', 'badge': 'مجاني'},
        'usage': {'listings_used': 0, 'listings_limit': 1},
      });
      final afterPublish = BillingSubscription.fromJson({
        'on_included_plan': true,
        'effective_plan': {'name': 'الباقة المجانية', 'badge': 'مجاني'},
        'usage': {'listings_used': 1, 'listings_limit': 1},
      });
      final fakePortal = _FakeOwnerPortalApi();
      final sampleFile = XFile.fromData(
        Uint8List.fromList([1, 2, 3]),
        name: 'clip.mp4',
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
            home: LiveReelAuthoringScreen(
              embedded: true,
              initialMedia: [sampleFile],
              billingApi: _FakeBillingApi(
                subscription: beforePublish,
                nextSubscription: afterPublish,
              ),
              discoveryApi: _FakeDiscoveryApi(),
              api: _FakeReelAuthoringApi(canPublishDraft: true),
              portalApi: fakePortal,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Before publish: 0 / 1 with 1 remaining
      expect(find.text('0 / 1'), findsOneWidget);
      expect(find.text('متبقي 1 للنشر في باقتك الحالية'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('انشر الآن'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('انشر الآن'));
      await tester.pumpAndSettle();

      expect(fakePortal.publishedIds, ['reel-new-1']);
      // Toast + compact status banner both show clear publish success
      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('تم نشر الريل بنجاح!'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('authoring-status-banner')), findsOneWidget);

      // Refreshed quota clearly shows 1 / 1 and 0 remaining on free plan
      expect(find.text('1 / 1'), findsOneWidget);
      expect(
        find.text(
          'وصلت للحد المجاني (0 متبقي) — يمكنك الحفظ كمسودة أو الترقية لنشر المزيد',
        ),
        findsOneWidget,
      );
      // Upgrade CTA stays hidden when in_app_billing_checkout is false (default)
      expect(
        find.byKey(const ValueKey('authoring-upgrade-plan-btn')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'When publish hits plan limit (canPublish=false), shows calm warning toast and draft-limit notice',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final atLimit = BillingSubscription.fromJson({
        'on_included_plan': true,
        'effective_plan': {'name': 'Free Plan', 'badge': 'Free'},
        'usage': {'listings_used': 1, 'listings_limit': 1},
      });
      final sampleFile = XFile.fromData(
        Uint8List.fromList([1, 2, 3]),
        name: 'clip.mp4',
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
            home: LiveReelAuthoringScreen(
              embedded: true,
              initialMedia: [sampleFile],
              billingApi: _FakeBillingApi(subscription: atLimit),
              discoveryApi: _FakeDiscoveryApi(),
              api: _FakeReelAuthoringApi(canPublishDraft: false),
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Free limit reached (0 left) — save as draft or upgrade to publish more',
        ),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Publish now'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publish now'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(
            'Saved as draft — you reached your current plan limit',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('authoring-status-banner')), findsOneWidget);
    },
  );

  testWidgets(
    'reel_create deep link params pre-select vehicle category, sale type, and vehicle make',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeSub = BillingSubscription.fromJson({
        'on_included_plan': true,
        'usage': {'listings_used': 0, 'listings_limit': 5},
      });
      final categories = [
        DiscoveryCategory.fromJson({
          'id': 1,
          'slug': 'vehicles',
          'name': 'Vehicles',
          'requires_vehicle_fields': true,
          'children': [
            {'id': 11, 'slug': 'cars-for-rent', 'name': 'For Rent'},
            {'id': 12, 'slug': 'cars-for-sale', 'name': 'Cars For Sale'},
          ],
        }),
        DiscoveryCategory.fromJson({
          'id': 2,
          'slug': 'maintenance',
          'name': 'Maintenance',
          'children': [
            {'id': 21, 'slug': 'oil-change', 'name': 'Oil Change'},
          ],
        }),
      ];
      final fakeAuthoring = _FakeReelAuthoringApi(
        categories: categories,
        vehicleOptionsByResource: const {
          'makes': [
            ReelCatalogOption(id: 5, label: 'Toyota', slug: 'toyota'),
          ],
          'mileage-bands': [
            ReelCatalogOption(id: '0-20k', label: '0 - 20,000 km'),
          ],
          'models': [
            ReelCatalogOption(id: 55, label: 'Corolla', slug: 'corolla'),
          ],
        },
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
            home: LiveReelAuthoringScreen(
              embedded: true,
              initialIntent: 'sale',
              initialMake: 'toyota',
              billingApi: _FakeBillingApi(subscription: fakeSub),
              discoveryApi: _FakeDiscoveryApi(),
              api: fakeAuthoring,
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Loaded user-specific categories from reels/category-options
      expect(fakeAuthoring.categoryOptionsCalls, 1);
      // Vehicle catalogs & models for Toyota were preloaded automatically
      expect(
        fakeAuthoring.requestedVehicleResources,
        containsAll(['makes', 'mileage-bands', 'models']),
      );
      // Sub-category and pre-selected make are rendered in the form without static subtitles
      expect(find.text('Cars For Sale'), findsOneWidget);
      expect(find.text('Toyota'), findsOneWidget);
      expect(
        find.text('Optional. Leave empty for a simple update, or select a topic below.'),
        findsNothing,
      );
      expect(
        find.text('Tell viewers what this reel is about.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'falls back to discovery categories only when category-options returns 404',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuthoring = _FakeReelAuthoringApi(
        categoryOptionsError: DioException(
          requestOptions: RequestOptions(path: 'reels/category-options'),
          response: Response(
            requestOptions: RequestOptions(path: 'reels/category-options'),
            statusCode: 404,
          ),
        ),
      );
      final fallbackCategories = [
        DiscoveryCategory.fromJson({
          'id': 2,
          'slug': 'maintenance',
          'name': 'Maintenance',
        }),
      ];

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
            home: LiveReelAuthoringScreen(
              embedded: true,
              billingApi: _FakeBillingApi(
                subscription: BillingSubscription.fromJson({
                  'on_included_plan': true,
                  'usage': {'listings_used': 0, 'listings_limit': 5},
                }),
              ),
              discoveryApi: _FakeDiscoveryApi(categories: fallbackCategories),
              api: fakeAuthoring,
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(fakeAuthoring.categoryOptionsCalls, 1);
      expect(find.text('Maintenance'), findsOneWidget);
    },
  );

  testWidgets(
    'edit published commercial reel locks topic and media, hydrates vehicle fields, and sends update payload',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuthoring = _FakeReelAuthoringApi(
        categories: [
          DiscoveryCategory.fromJson({
            'id': 10,
            'slug': 'vehicles',
            'name': 'Vehicles',
          }),
        ],
        vehicleOptionsByResource: {
          'makes': [
            const ReelCatalogOption(id: 5, label: 'Toyota', slug: 'toyota'),
          ],
          'models': [
            const ReelCatalogOption(id: 50, label: 'Corolla', slug: 'corolla'),
          ],
          'mileage-bands': [
            const ReelCatalogOption(id: '0_50k', label: '0 - 50k km'),
          ],
        },
        managedReelData: {
          'id': 83,
          'status': 'published',
          'caption': 'Old caption',
          'publish_kind': 'commercial',
          'category_id': 10,
          'category_name': 'Vehicles',
          'vehicle_make_id': 5,
          'vehicle_model_id': 50,
          'mileage_band': '0_50k',
          'price_input': '750000',
          'photos': const [],
          'has_video': false,
          'actions': {'can_edit': true, 'can_publish': false},
        },
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LiveReelAuthoringScreen(
              reelId: '83',
              api: fakeAuthoring,
              discoveryApi: _FakeDiscoveryApi(),
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Topic & media are locked cleanly after publishing; Vehicle Details and Caption are editable
      expect(
        find.byKey(const ValueKey('authoring-locked-topic-badge')),
        findsOneWidget,
      );
      expect(
        find.text('Topic cannot be changed after publishing'),
        findsOneWidget,
      );
      expect(find.text('Media cannot be edited'), findsOneWidget);
      expect(find.text('Vehicle Details'), findsOneWidget);
      expect(find.text('Toyota'), findsOneWidget);
      expect(find.text('Corolla'), findsOneWidget);

      // Update caption and save
      final captionField = find.widgetWithText(TextField, 'Old caption');
      await tester.ensureVisible(captionField);
      await tester.enterText(captionField, 'Updated caption');
      await tester.pump();

      final saveBtn = find.byType(ElevatedButton).last;
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(fakeAuthoring.updatePayloads, hasLength(1));
      expect(fakeAuthoring.updatePayloads.first['caption'], 'Updated caption');
      expect(fakeAuthoring.updatePayloads.first.containsKey('category_id'), isFalse);
      expect(fakeAuthoring.updatePayloads.first['vehicle_make_id'], 5);
      expect(fakeAuthoring.updatePayloads.first['vehicle_model_id'], 50);
      expect(fakeAuthoring.updatePayloads.first['mileage_band'], '0_50k');
      expect(fakeAuthoring.updatePayloads.first['price'], '750000');
    },
  );

  testWidgets(
    'edit published service reel shows locked category name and hides both service dropdown and vehicle toggle',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuthoring = _FakeReelAuthoringApi(
        categories: [
          DiscoveryCategory.fromJson({
            'id': 2,
            'slug': 'car-care',
            'name': 'Car Care',
            'children': [
              {'id': 18, 'slug': 'polishing', 'name': 'Polishing'},
            ],
          }),
        ],
        managedReelData: {
          'id': 81,
          'status': 'published',
          'caption': 'Service test',
          'publish_kind': 'service',
          'category_id': 18,
          'category_name': 'Polishing',
          'vehicle_make_id': null,
          'photos': const [],
          'has_video': false,
          'actions': {'can_edit': true, 'can_publish': false},
        },
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LiveReelAuthoringScreen(
              reelId: '81',
              api: fakeAuthoring,
              discoveryApi: _FakeDiscoveryApi(),
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Shows locked topic with matched parent · sub name, hides service dropdown AND vehicle toggle
      expect(
        find.byKey(const ValueKey('authoring-locked-topic-badge')),
        findsOneWidget,
      );
      expect(find.text('Car Care · Polishing'), findsOneWidget);
      expect(find.text('Service Category'), findsNothing);
      expect(find.text('Does this post relate to a vehicle?'), findsNothing);
    },
  );

  testWidgets(
    'edit published general reel locks topic as General and offers optional vehicle relation toggle',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuthoring = _FakeReelAuthoringApi(
        vehicleOptionsByResource: {
          'makes': [
            const ReelCatalogOption(id: 5, label: 'Toyota', slug: 'toyota'),
          ],
          'mileage-bands': [
            const ReelCatalogOption(id: '0_50k', label: '0 - 50k km'),
          ],
        },
        managedReelData: {
          'id': 83,
          'status': 'published',
          'caption': 'General test',
          'publish_kind': 'general',
          'category_id': null,
          'category_name': null,
          'vehicle_make_id': null,
          'photos': const [],
          'has_video': false,
          'actions': {'can_edit': true, 'can_publish': false},
        },
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LiveReelAuthoringScreen(
              reelId: '83',
              api: fakeAuthoring,
              discoveryApi: _FakeDiscoveryApi(),
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('authoring-locked-topic-badge')),
        findsOneWidget,
      );
      expect(find.text('General'), findsOneWidget);
      expect(find.text('Does this post relate to a vehicle?'), findsOneWidget);

      final toggle = find.byKey(
        const ValueKey('authoring-relates-to-vehicle-toggle'),
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(fakeAuthoring.requestedVehicleResources, contains('makes'));
      expect(find.text('Choose Car Brand'), findsOneWidget);
    },
  );

  testWidgets(
    'shows service verification gate notice in create reel when awaiting verification',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuthoring = _FakeReelAuthoringApi(
        serviceReelsAwaitingVerification: true,
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LiveReelAuthoringScreen(
              embedded: true,
              billingApi: _FakeBillingApi(
                subscription: BillingSubscription.fromJson({
                  'on_included_plan': true,
                  'usage': {'listings_used': 0, 'listings_limit': 5},
                }),
              ),
              discoveryApi: _FakeDiscoveryApi(),
              api: fakeAuthoring,
              portalApi: _FakeOwnerPortalApi(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('authoring-service-verification-gate')),
        findsOneWidget,
      );
      expect(
        find.text('Service topics unlock after business verification.'),
        findsOneWidget,
      );
      expect(find.text('Verify now'), findsOneWidget);
    },
  );
}
