import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/domain/device_location_repository.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/business_write/business_branches_screen.dart';
import 'package:roadik/features/merchant_flow/business_write/business_create_step_location_contact.dart';
import 'package:roadik/features/merchant_flow/business_write/business_create_step_type.dart';
import 'package:roadik/features/merchant_flow/business_write/business_map_pin_picker.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_common_widgets.dart';

class _FakeLocationRepository implements DeviceLocationRepository {
  _FakeLocationRepository(this.result);

  LocationAccess result;

  @override
  Future<LocationAccess> locate({
    LocationRequest request = LocationRequest.passive,
  }) async => result;

  @override
  Future<LocationAccess> readCached() async => result;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

Future<void> _scrollTo(
  WidgetTester tester,
  Finder target, {
  double delta = 200,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

Widget _localizedApp(Widget home, {Locale locale = const Locale('ar')}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(splashFactory: NoSplash.splashFactory),
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BusinessCreateStepType 3-column grid', () {
    final sampleGroups = <BusinessTypeGroup>[
      const BusinessTypeGroup(
        id: '1',
        slug: 'service-centers',
        name: 'مراكز صيانة وإصلاح السيارات',
        children: [
          BusinessOption(id: '11', name: 'مركز صيانة شامل'),
          BusinessOption(id: '12', name: 'كهرباء وتكييف سيارات'),
        ],
      ),
      const BusinessTypeGroup(
        id: '2',
        slug: 'dealerships',
        name: 'معارض السيارات الجديدة والمستعملة',
      ),
      const BusinessTypeGroup(
        id: '3',
        slug: 'spare-parts',
        name: 'قطع الغيار والإكسسوارات',
      ),
      const BusinessTypeGroup(
        id: '4',
        slug: 'tires-batteries',
        name: 'الإطارات والبطاريات',
      ),
      const BusinessTypeGroup(
        id: '5',
        slug: 'car-care',
        name: 'العناية والغسيل والتلميع',
      ),
      const BusinessTypeGroup(
        id: '6',
        slug: 'roadside',
        name: 'خدمات الطريق والإنقاذ',
      ),
    ];

    testWidgets(
      'renders 3 columns per row on 360x690 Arabic RTL with zero overflow and preserves selection',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final taglineController = TextEditingController();
        addTearDown(taglineController.dispose);

        String? selectedGroupId;
        String? selectedTypeId;

        await tester.pumpWidget(
          _localizedApp(
            StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(16.w),
                  child: BusinessCreateStepType(
                    groups: sampleGroups,
                    flatTypes: const [],
                    selectedGroupId: selectedGroupId,
                    selectedTypeId: selectedTypeId,
                    taglineController: taglineController,
                    onSelectGroup: (group) => setState(() {
                      selectedGroupId = group.id;
                      selectedTypeId = null;
                    }),
                    onSelectType: (type) => setState(() {
                      selectedTypeId = type.id;
                    }),
                    inputDecoration: ({required label, icon, hint}) =>
                        InputDecoration(labelText: label, hintText: hint),
                  ),
                ),
              ),
            ),
            locale: const Locale('ar'),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        final gridView = tester.widget<GridView>(find.byType(GridView));
        final delegate =
            gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, 3);

        // First 3 items share the first row; 4th item starts the second row.
        final rect0 = tester.getRect(find.byKey(const ValueKey('business-group-1')));
        final rect1 = tester.getRect(find.byKey(const ValueKey('business-group-2')));
        final rect2 = tester.getRect(find.byKey(const ValueKey('business-group-3')));
        final rect3 = tester.getRect(find.byKey(const ValueKey('business-group-4')));

        expect(rect0.top, closeTo(rect1.top, 0.5));
        expect(rect1.top, closeTo(rect2.top, 0.5));
        expect(rect3.top, greaterThan(rect0.bottom));

        // Selecting group reveals sub-types without breaking keys or layout.
        await tester.tap(find.byKey(const ValueKey('business-group-1')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('business-type-child-11')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('business-type-child-11')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('business-tagline-input')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'renders 3 columns cleanly on 360x690 English LTR with zero overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final taglineController = TextEditingController();
        addTearDown(taglineController.dispose);

        await tester.pumpWidget(
          _localizedApp(
            Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: BusinessCreateStepType(
                  groups: const [
                    BusinessTypeGroup(id: '1', name: 'Dealerships & Showrooms'),
                    BusinessTypeGroup(id: '2', name: 'Auto Repair & Maintenance'),
                    BusinessTypeGroup(id: '3', name: 'Spare Parts & Accessories'),
                    BusinessTypeGroup(id: '4', name: 'Tires & Battery Centers'),
                  ],
                  flatTypes: const [],
                  selectedGroupId: '1',
                  selectedTypeId: null,
                  taglineController: taglineController,
                  onSelectGroup: (_) {},
                  onSelectType: (_) {},
                  inputDecoration: ({required label, icon, hint}) =>
                      InputDecoration(labelText: label, hintText: hint),
                ),
              ),
            ),
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BranchFormScreen full location & unified phone experience', () {
    testWidgets(
      'supports place search, geocode from address, GPS, map picker, unified phone, and saves on 360x690 Arabic RTL',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Map<String, dynamic>? savedPayload;
        final dio = Dio();
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              if (request.path.endsWith('/geocode')) {
                final suggest = request.queryParameters['suggest'];
                if (suggest == 1 || suggest == '1') {
                  handler.resolve(
                    Response(
                      requestOptions: request,
                      statusCode: 200,
                      data: {
                        'status': true,
                        'data': {
                          'suggestions': [
                            {
                              'label': 'شارع عباس العقاد، مدينة نصر',
                              'latitude': 30.0561,
                              'longitude': 31.3301,
                            },
                          ],
                        },
                      },
                    ),
                  );
                  return;
                }
                handler.resolve(
                  Response(
                    requestOptions: request,
                    statusCode: 200,
                    data: {
                      'status': true,
                      'data': {'latitude': 30.0612, 'longitude': 31.3423},
                    },
                  ),
                );
                return;
              }
              if (request.method == 'POST' &&
                  request.path.endsWith('/branches')) {
                savedPayload = Map<String, dynamic>.from(request.data as Map);
                handler.resolve(
                  Response(
                    requestOptions: request,
                    statusCode: 201,
                    data: {
                      'status': true,
                      'data': {
                        'branch': {
                          'id': 'b-new',
                          'name': savedPayload!['name'],
                          'city_id': savedPayload!['city_id'],
                          'is_primary': savedPayload!['is_primary'],
                        },
                      },
                    },
                  ),
                );
                return;
              }
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {'status': true, 'data': {}},
                ),
              );
            },
          ),
        );

        final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
        final fakeLocation = _FakeLocationRepository(
          LocationAccess.available(
            DeviceLocation(
              latitude: 30.075,
              longitude: 31.355,
              measuredAt: DateTime.now(),
            ),
          ),
        );

        await tester.pumpWidget(
          _localizedApp(
            BranchFormScreen(
              api: api,
              branch: null,
              cities: const [
                BusinessOption(id: '8', name: 'مدينة نصر', regionName: 'القاهرة'),
              ],
              locationRepository: fakeLocation,
            ),
            locale: const Locale('ar'),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Unified phone widgets present (+20 pills) and map preview card present.
        expect(find.byType(BusinessPhoneWithCountryPrefix), findsNWidgets(2));
        expect(find.text('+20'), findsNWidgets(2));
        expect(find.byType(BusinessMapPinPreviewCard), findsOneWidget);

        // Enter branch name and attempt save without city -> localized Arabic error.
        await tester.enterText(
          find.byKey(const ValueKey('branch-name-input')),
          'فرع مدينة نصر',
        );
        await _scrollTo(
          tester,
          find.byKey(const ValueKey('branch-save-submit')),
        );
        await tester.tap(find.byKey(const ValueKey('branch-save-submit')));
        await tester.pumpAndSettle();
        await _scrollTo(
          tester,
          find.text('يرجى اختيار المدينة.'),
          delta: -250,
        );
        expect(find.text('يرجى اختيار المدينة.'), findsOneWidget);

        // Select city.
        await _scrollTo(
          tester,
          find.byKey(const ValueKey('branch-city-dropdown')),
          delta: -200,
        );
        await tester.tap(find.byKey(const ValueKey('branch-city-dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(InkWell, 'مدينة نصر'));
        await tester.pumpAndSettle();

        // Enter phone & WhatsApp via BusinessPhoneWithCountryPrefix.
        await _scrollTo(
          tester,
          find.byKey(const ValueKey('branch-phone-input')),
        );
        await tester.enterText(
          find.byKey(const ValueKey('branch-phone-input')),
          '01099887766',
        );
        await _scrollTo(
          tester,
          find.byKey(const ValueKey('branch-whatsapp-input')),
        );
        await tester.enterText(
          find.byKey(const ValueKey('branch-whatsapp-input')),
          '01122334455',
        );

        // 1. Place search suggestions flow.
        final searchField = find.byKey(const ValueKey('branch-place-search'));
        await _scrollTo(tester, searchField);
        await tester.enterText(searchField, 'عباس العقاد');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        await _scrollTo(tester, find.text('شارع عباس العقاد، مدينة نصر'));
        expect(find.text('شارع عباس العقاد، مدينة نصر'), findsOneWidget);
        await tester.tap(find.text('شارع عباس العقاد، مدينة نصر'));
        await tester.pumpAndSettle();
        await _scrollTo(tester, find.text('30.05610, 31.33010'));
        expect(find.text('30.05610, 31.33010'), findsOneWidget);

        // 2. From address geocode button.
        final geocodeBtn = find.byKey(const ValueKey('branch-geocode-address'));
        await _scrollTo(tester, geocodeBtn, delta: -150);
        await tester.tap(geocodeBtn);
        await tester.pumpAndSettle();
        await _scrollTo(tester, find.text('30.06120, 31.34230'));
        expect(find.text('30.06120, 31.34230'), findsOneWidget);

        // 3. Use my location (GPS) button.
        final gpsBtn = find.byKey(const ValueKey('branch-use-my-location'));
        await _scrollTo(tester, gpsBtn, delta: -150);
        await tester.tap(gpsBtn);
        await tester.pumpAndSettle();
        expect(find.text('تم تحديد موقعك على الخريطة.'), findsOneWidget);
        await _scrollTo(tester, find.text('30.07500, 31.35500'));
        expect(find.text('30.07500, 31.35500'), findsOneWidget);

        // 4. Open interactive map picker and confirm coordinates.
        final openMapBtn = find.byKey(const ValueKey('business-open-map-picker'));
        await _scrollTo(tester, openMapBtn);
        await tester.tap(openMapBtn);
        await tester.pumpAndSettle();
        expect(find.text('تحديد موقع الفرع'), findsOneWidget);
        await tester.tap(find.text('تأكيد الموقع'));
        await tester.pumpAndSettle();
        expect(find.text('30.07500, 31.35500'), findsOneWidget);

        // Save branch and verify API payload contract.
        final saveBtn = find.byKey(const ValueKey('branch-save-submit'));
        await _scrollTo(tester, saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(savedPayload, isNotNull);
        expect(savedPayload!['name'], 'فرع مدينة نصر');
        expect(savedPayload!['city_id'], '8');
        expect(savedPayload!['phone'], '01099887766');
        expect(savedPayload!['whatsapp'], '01122334455');
        expect(savedPayload!['country_iso2'], 'EG');
        expect(savedPayload!['latitude'], 30.075);
        expect(savedPayload!['longitude'], 31.355);
      },
    );

    testWidgets(
      'edit mode normalizes Egyptian phone, preserves country_iso2, and localizes GPS/geocode errors',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Map<String, dynamic>? updatedPayload;
        final dio = Dio();
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              if (request.path.endsWith('/geocode')) {
                handler.resolve(
                  Response(
                    requestOptions: request,
                    statusCode: 200,
                    data: {'status': true, 'data': {}},
                  ),
                );
                return;
              }
              if (request.method == 'PUT' &&
                  request.path.endsWith('/branches/b-42')) {
                updatedPayload = Map<String, dynamic>.from(request.data as Map);
                handler.resolve(
                  Response(
                    requestOptions: request,
                    statusCode: 200,
                    data: {
                      'status': true,
                      'data': {
                        'branch': {
                          'id': 'b-42',
                          'name': updatedPayload!['name'],
                          'city_id': updatedPayload!['city_id'],
                          'is_primary': updatedPayload!['is_primary'],
                        },
                      },
                    },
                  ),
                );
                return;
              }
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {'status': true, 'data': {}},
                ),
              );
            },
          ),
        );

        final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
        final deniedLocation = _FakeLocationRepository(
          const LocationAccess(LocationAccessStatus.denied),
        );

        const existingBranch = BusinessBranch(
          id: 'b-42',
          name: 'فرع المعادي',
          cityId: '9',
          isPrimary: true,
          fields: {
            'id': 'b-42',
            'name': 'فرع المعادي',
            'city_id': '9',
            'phone': '+201023817658',
            'whatsapp': '201122334455',
            'country_iso2': 'sa',
            'address': 'شارع 9 المعادي',
            'latitude': 29.9602,
            'longitude': 31.2569,
            'is_primary': true,
          },
        );

        await tester.pumpWidget(
          _localizedApp(
            BranchFormScreen(
              api: api,
              branch: existingBranch,
              cities: const [BusinessOption(id: '9', name: 'المعادي')],
              locationRepository: deniedLocation,
            ),
            locale: const Locale('ar'),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final phoneField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('branch-phone-input')),
        );
        final whatsappField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('branch-whatsapp-input')),
        );
        expect(phoneField.controller!.text, '01023817658');
        expect(whatsappField.controller!.text, '01122334455');
        expect(find.text('29.96020, 31.25690'), findsOneWidget);

        // Geocode with no coordinates shows localized Arabic error.
        final geocodeBtn = find.byKey(const ValueKey('branch-geocode-address'));
        await tester.ensureVisible(geocodeBtn);
        await tester.tap(geocodeBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('تعذر العثور على إحداثيات لهذا العنوان.'),
          findsOneWidget,
        );

        // Denied GPS shows localized Arabic fallback message.
        final gpsBtn = find.byKey(const ValueKey('branch-use-my-location'));
        await tester.ensureVisible(gpsBtn);
        await tester.tap(gpsBtn);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'تعذر الوصول لموقعك، يمكنك وضع الدبوس يدويًا على الخريطة.',
          ),
          findsOneWidget,
        );

        // Save preserves country_iso2 ('SA') and existing coordinates.
        await _scrollTo(
          tester,
          find.byKey(const ValueKey('branch-save-submit')),
        );
        await tester.tap(find.byKey(const ValueKey('branch-save-submit')));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(updatedPayload, isNotNull);
        expect(updatedPayload!['country_iso2'], 'SA');
        expect(updatedPayload!['phone'], '01023817658');
        expect(updatedPayload!['whatsapp'], '01122334455');
        expect(updatedPayload!['latitude'], 29.9602);
        expect(updatedPayload!['longitude'], 31.2569);
      },
    );
  });

  group('BusinessCreateStepLocationContact main location notice', () {
    Widget buildStepWidget() {
      final addressCtrl = TextEditingController();
      final searchCtrl = TextEditingController();
      final phoneCtrl = TextEditingController();
      final whatsappCtrl = TextEditingController();
      addTearDown(() {
        addressCtrl.dispose();
        searchCtrl.dispose();
        phoneCtrl.dispose();
        whatsappCtrl.dispose();
      });

      return Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: BusinessCreateStepLocationContact(
            regions: const [],
            citiesForSelectedRegion: const [
              BusinessOption(id: '8', name: 'مدينة نصر'),
            ],
            selectedRegionId: null,
            selectedCityId: null,
            onRegionChanged: (_) {},
            onCityChanged: (_) {},
            addressController: addressCtrl,
            placeSearchController: searchCtrl,
            onSearchChanged: (_) {},
            onSearchSubmit: () {},
            suggestions: const [],
            onSelectSuggestion: (_) {},
            onPlacePinFromAddress: () {},
            onUseMyLocation: () {},
            latitude: null,
            longitude: null,
            onCoordinatesChanged: (_, _) {},
            geocoding: false,
            phoneController: phoneCtrl,
            whatsappController: whatsappCtrl,
            notifyInApp: true,
            notifyEmail: true,
            notifyWhatsapp: false,
            userEmail: 'owner@example.com',
            hasAccountPhone: false,
            onNotifyInAppChanged: (_) {},
            onNotifyEmailChanged: (_) {},
            onNotifyWhatsappChanged: (_) {},
            inputDecoration: ({required label, icon, hint}) =>
                InputDecoration(labelText: label, hintText: hint),
          ),
        ),
      );
    }

    testWidgets(
      'displays compact Arabic main-location notice on 360x690 RTL without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _localizedApp(buildStepWidget(), locale: const Locale('ar')),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final notice = find.byKey(
          const ValueKey('business-main-location-notice'),
        );
        expect(notice, findsOneWidget);
        expect(
          find.text('هذا موقعك الرئيسي. يمكنك إضافة فروع أخرى لاحقًا.'),
          findsOneWidget,
        );
        final textWidget = tester.widget<Text>(
          find.text('هذا موقعك الرئيسي. يمكنك إضافة فروع أخرى لاحقًا.'),
        );
        expect(textWidget.maxLines, 2);
        expect(tester.getSize(notice).height, lessThanOrEqualTo(64));
      },
    );

    testWidgets(
      'displays compact English main-location notice on 360x690 LTR without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _localizedApp(buildStepWidget(), locale: const Locale('en')),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final notice = find.byKey(
          const ValueKey('business-main-location-notice'),
        );
        expect(notice, findsOneWidget);
        expect(
          find.text('This is your main location. You can add more branches later.'),
          findsOneWidget,
        );
        final textWidget = tester.widget<Text>(
          find.text(
            'This is your main location. You can add more branches later.',
          ),
        );
        expect(textWidget.maxLines, 2);
        expect(tester.getSize(notice).height, lessThanOrEqualTo(64));
      },
    );
  });
}
