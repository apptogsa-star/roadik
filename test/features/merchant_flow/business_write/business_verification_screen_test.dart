import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/business_write/business_document_image_cropper.dart';
import 'package:roadik/features/merchant_flow/business_write/business_verification_screen.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('DocumentCropPresetSpec resolves backend preset ratios accurately', () {
    final idCard = DocumentCropPresetSpec.resolve('id_card');
    expect(idCard.aspectRatio, closeTo(1.5, 0.001));
    expect(idCard.targetWidth, 1200);
    expect(idCard.targetHeight, 800);
    expect(idCard.isFree, isFalse);

    final a4 = DocumentCropPresetSpec.resolve('document_a4');
    expect(a4.aspectRatio, closeTo(0.75, 0.001));
    expect(a4.isFree, isFalse);

    final logo = DocumentCropPresetSpec.resolve('logo');
    expect(logo.aspectRatio, 1.0);
    expect(logo.targetWidth, 512);
    expect(logo.targetHeight, 512);

    final cover = DocumentCropPresetSpec.resolve('cover');
    expect(cover.aspectRatio, closeTo(9 / 4, 0.001));
    expect(cover.targetWidth, 900);
    expect(cover.targetHeight, 400);

    final free = DocumentCropPresetSpec.resolve('document_free');
    expect(free.isFree, isTrue);
    expect(free.aspectRatio, isNull);
  });

  testWidgets(
    'verification screen renders multi-file PDF policy, uploads file, deletes media, and enforces max files',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final tempPdf = File('${Directory.systemTemp.path}/roadik_verify_doc.pdf');
      tempPdf.writeAsBytesSync(List<int>.filled(512, 1));
      addTearDown(() {
        if (tempPdf.existsSync()) tempPdf.deleteSync();
      });

      final requests = <String>[];
      var regFiles = <Map<String, dynamic>>[
        {
          'id': 201,
          'url': 'https://example.com/reg-1.pdf',
          'name': 'reg-1.pdf',
          'mime_type': 'application/pdf',
          'is_pdf': true,
          'size': 20480,
        },
      ];

      Map<String, dynamic> buildPayload() => {
        'verification': {
          'status': null,
          'can_upload_documents': true,
          'progress': {
            'required_count': 1,
            'uploaded_count': 1,
            'complete': true,
            'can_submit': true,
          },
          'documents': [
            {
              'type': {
                'id': 1,
                'slug': 'id-front',
                'name': 'National ID',
                'is_required': true,
                'upload_mode': 'cropped_image',
                'upload_mode_label': 'Cropped photo',
                'crop_preset': 'id_card',
                'max_files': 1,
                'max_filesize_kb': 8192,
                'accepts_images': true,
                'accepts_pdf': false,
                'requires_crop': true,
              },
              'uploaded': true,
              'locked': false,
              'can_manage': true,
              'can_add': true,
              'can_replace': true,
              'file_count': 1,
              'remaining_slots': 0,
              'files': [
                {
                  'id': 101,
                  'url': null,
                  'name': 'id-front.jpg',
                  'mime_type': 'image/jpeg',
                  'is_pdf': false,
                  'size': 102400,
                },
              ],
            },
            {
              'type': {
                'id': 3,
                'slug': 'commercial-register',
                'name': 'Commercial registration',
                'is_required': false,
                'upload_mode': 'image_or_pdf',
                'upload_mode_label': 'Photo or PDF',
                'crop_preset': null,
                'max_files': 2,
                'max_filesize_kb': 8192,
                'accepts_images': true,
                'accepts_pdf': true,
                'requires_crop': false,
              },
              'uploaded': regFiles.isNotEmpty,
              'locked': false,
              'can_manage': true,
              'can_add': regFiles.length < 2,
              'can_replace': false,
              'file_count': regFiles.length,
              'remaining_slots': 2 - regFiles.length,
              'files': regFiles,
            },
          ],
        },
      };

      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add('${request.method} ${request.path}');
            if (request.method == 'POST' &&
                request.path.endsWith('/commercial-register')) {
              regFiles = [
                ...regFiles,
                {
                  'id': 202,
                  'url': 'https://example.com/reg-2.pdf',
                  'name': 'reg-2.pdf',
                  'mime_type': 'application/pdf',
                  'is_pdf': true,
                  'size': 40960,
                },
              ];
            } else if (request.method == 'DELETE' &&
                request.path.endsWith('/media/202')) {
              regFiles = regFiles.where((f) => f['id'] != 202).toList();
            }
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {'status': true, 'data': buildPayload()},
              ),
            );
          },
        ),
      );

      final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: BusinessVerificationDocumentsScreen(
              api: api,
              filePickerOverride: (_) async => tempPdf.path,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Single-file card shows Replace; uploaded cards show Uploaded pill once (no duplicate Required/Optional)
      // Image files render thumbnail only without leaking raw image filename text
      expect(find.text('Replace'), findsOneWidget);
      expect(find.text('Uploaded'), findsNWidgets(2));
      expect(find.text('Required'), findsNothing);
      expect(find.text('Optional'), findsNothing);
      expect(find.text('id-front.jpg'), findsNothing);
      expect(find.text('Files: 1 of 2'), findsOneWidget);
      expect(find.text('reg-1.pdf'), findsOneWidget);
      expect(find.text('Add file'), findsOneWidget);

      // Upload second file -> reaches max 2 of 2 and hides Add file button
      await tester.tap(find.byKey(const ValueKey('doc-upload-commercial-register')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      expect(find.text('reg-2.pdf'), findsOneWidget);
      expect(find.byKey(const ValueKey('doc-upload-commercial-register')), findsNothing);
      expect(
        find.text('Maximum files reached — remove a file to add another.'),
        findsOneWidget,
      );

      // Delete second file -> returns to Files: 1 of 2 and re-enables Add file
      await tester.tap(
        find.byKey(const ValueKey('doc-delete-commercial-register-202')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Files: 1 of 2'), findsOneWidget);
      expect(find.text('reg-2.pdf'), findsNothing);
      expect(find.byKey(const ValueKey('doc-upload-commercial-register')), findsOneWidget);

      // Submit verification succeeds cleanly
      await tester.tap(find.byKey(const ValueKey('business-verification-submit')));
      await tester.pumpAndSettle();

      expect(requests, [
        'GET business-portal/verification',
        'POST business-portal/verification/documents/commercial-register',
        'DELETE business-portal/verification/documents/commercial-register/media/202',
        'POST business-portal/verification/submit',
        'GET business-portal/verification',
      ]);
    },
  );

  testWidgets(
    'rejects files exceeding max_filesize_kb locally before calling POST',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bigFile = File('${Directory.systemTemp.path}/roadik_too_big.pdf');
      bigFile.writeAsBytesSync(List<int>.filled(3072, 1)); // 3 KB > 1 KB max
      addTearDown(() {
        if (bigFile.existsSync()) bigFile.deleteSync();
      });

      final requests = <String>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add('${request.method} ${request.path}');
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': {
                    'verification': {
                      'status': null,
                      'can_upload_documents': true,
                      'progress': {'required_count': 1, 'uploaded_count': 0, 'can_submit': false},
                      'documents': [
                        {
                          'type': {
                            'id': 3,
                            'slug': 'pdf-only',
                            'name': 'Tax PDF',
                            'is_required': true,
                            'upload_mode': 'pdf',
                            'max_files': 1,
                            'max_filesize_kb': 1,
                            'accepts_images': false,
                            'accepts_pdf': true,
                            'requires_crop': false,
                          },
                          'uploaded': false,
                          'locked': false,
                          'can_manage': true,
                          'can_add': true,
                          'can_replace': true,
                          'file_count': 0,
                          'remaining_slots': 1,
                          'files': [],
                        },
                      ],
                    },
                  },
                },
              ),
            );
          },
        ),
      );

      final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: BusinessVerificationDocumentsScreen(
              api: api,
              filePickerOverride: (_) async => bigFile.path,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('doc-upload-pdf-only')));
      await tester.pumpAndSettle();

      expect(
        find.text('Selected file exceeds the maximum allowed size (1 KB).'),
        findsOneWidget,
      );
      expect(requests, ['GET business-portal/verification']);
    },
  );

  testWidgets(
    'Arabic verification screen localizes specs, avoids duplicate pills, and uses distinct document icons',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': {
                    'verification': {
                      'status': null,
                      'can_upload_documents': true,
                      'progress': {'required_count': 2, 'uploaded_count': 0, 'can_submit': false},
                      'documents': [
                        {
                          'type': {
                            'id': 1,
                            'slug': 'id-front',
                            'name': 'بطاقة الهوية — الوجه',
                            'is_required': true,
                            'upload_mode': 'cropped_image',
                            'upload_mode_label': 'Cropped photo',
                            'crop_preset': 'id_card',
                            'max_files': 1,
                            'max_filesize_kb': 8192,
                            'accepts_images': true,
                            'accepts_pdf': false,
                            'requires_crop': true,
                          },
                          'uploaded': false,
                          'locked': false,
                          'can_manage': true,
                          'can_add': true,
                          'can_replace': true,
                          'file_count': 0,
                          'remaining_slots': 1,
                          'files': [],
                        },
                        {
                          'type': {
                            'id': 3,
                            'slug': 'commercial-register',
                            'name': 'السجل التجاري',
                            'is_required': false,
                            'upload_mode': 'cropped_image',
                            'upload_mode_label': 'Cropped photo',
                            'crop_preset': 'id_card',
                            'max_files': 1,
                            'max_filesize_kb': 8192,
                            'accepts_images': true,
                            'accepts_pdf': false,
                            'requires_crop': true,
                          },
                          'uploaded': false,
                          'locked': false,
                          'can_manage': true,
                          'can_add': true,
                          'can_replace': true,
                          'file_count': 0,
                          'remaining_slots': 1,
                          'files': [],
                        },
                      ],
                    },
                  },
                },
              ),
            );
          },
        ),
      );

      final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: BusinessVerificationDocumentsScreen(api: api),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Single Required / Optional pills (not duplicated)
      expect(find.text('مطلوب'), findsOneWidget);
      expect(find.text('اختياري'), findsOneWidget);
      expect(find.text('0 من 2'), findsOneWidget);
      // English "Cropped photo" and "MB" are never leaked in Arabic UI
      expect(find.textContaining('Cropped photo'), findsNothing);
      expect(find.textContaining('8 MB'), findsNothing);
      expect(
        find.text('3:2 · 1200×800 · حتى 8 ميجابايت'),
        findsNWidgets(2),
      );
      // Distinct document icons instead of uniform crop icons
      expect(find.byIcon(Icons.badge_outlined), findsOneWidget);
      expect(find.byIcon(Icons.business_center_outlined), findsOneWidget);
      expect(find.byIcon(Icons.crop_rounded), findsNothing);
    },
  );

  testWidgets(
    'staged cropped photo allows re-cropping from original, discarding, and saving before upload',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Minimal valid 1x1 PNG so Image.file loads cleanly in tests.
      const tinyPng = <int>[
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
        0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82,
      ];
      final tempDir = Directory.systemTemp.createTempSync('roadik_verify_stage_');
      final origFile = File('${tempDir.path}/roadik_orig.png')
        ..writeAsBytesSync(tinyPng);
      final crop1File = File('${tempDir.path}/roadik_crop_1.png')
        ..writeAsBytesSync(tinyPng);
      final crop2File = File('${tempDir.path}/roadik_crop_2.png')
        ..writeAsBytesSync(tinyPng);
      addTearDown(() {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
        try {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        } catch (_) {
          // Windows FileImage mmap handles may release asynchronously after GC.
        }
      });

      final requests = <String>[];
      final cropCalls = <String>[];
      var uploaded = false;

      Map<String, dynamic> buildPayload() => {
        'verification': {
          'status': null,
          'can_upload_documents': true,
          'progress': {
            'required_count': 1,
            'uploaded_count': uploaded ? 1 : 0,
            'can_submit': uploaded,
          },
          'documents': [
            {
              'type': {
                'id': 1,
                'slug': 'id-front',
                'name': 'بطاقة الهوية — الوجه',
                'is_required': true,
                'upload_mode': 'cropped_image',
                'crop_preset': 'id_card',
                'max_files': 1,
                'max_filesize_kb': 8192,
                'accepts_images': true,
                'accepts_pdf': false,
                'requires_crop': true,
              },
              'uploaded': uploaded,
              'locked': false,
              'can_manage': true,
              'can_add': true,
              'can_replace': true,
              'file_count': uploaded ? 1 : 0,
              'remaining_slots': uploaded ? 0 : 1,
              'files': uploaded
                  ? [
                      {
                        'id': 301,
                        'url': null,
                        'name': 'roadik_crop_2.png',
                        'mime_type': 'image/png',
                        'is_pdf': false,
                        'size': tinyPng.length,
                      },
                    ]
                  : [],
            },
          ],
        },
      };

      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add('${request.method} ${request.path}');
            if (request.method == 'POST' && request.path.endsWith('/id-front')) {
              uploaded = true;
            }
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {'status': true, 'data': buildPayload()},
              ),
            );
          },
        ),
      );

      final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 900),
          builder: (_, _) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: BusinessVerificationDocumentsScreen(
              api: api,
              filePickerOverride: (_) async => origFile.path,
              cropperOverride: (_, originalPath) async {
                cropCalls.add(originalPath);
                return cropCalls.length == 1 ? crop1File.path : crop2File.path;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Pick + first crop -> staged locally without calling POST yet.
      await tester.tap(find.byKey(const ValueKey('doc-upload-id-front')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('doc-staged-id-front')), findsOneWidget);
      expect(find.text('تعديل القص'), findsOneWidget);
      expect(find.text('حفظ ورفع'), findsOneWidget);
      expect(requests, ['GET business-portal/verification']);
      expect(cropCalls, [origFile.path]);

      // 2. Re-crop uses original uncropped photo and still does not POST.
      await tester.tap(find.byKey(const ValueKey('doc-staged-recrop-id-front')));
      await tester.pumpAndSettle();

      expect(cropCalls, [origFile.path, origFile.path]);
      expect(requests, ['GET business-portal/verification']);

      // 3. Discard staged clears it and restores upload button without POST.
      await tester.tap(find.byKey(const ValueKey('doc-staged-discard-id-front')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('doc-staged-id-front')), findsNothing);
      expect(find.byKey(const ValueKey('doc-upload-id-front')), findsOneWidget);
      expect(requests, ['GET business-portal/verification']);

      // 4. Pick again -> stage -> tap Save & upload -> fires POST and clears staged UI.
      await tester.tap(find.byKey(const ValueKey('doc-upload-id-front')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('doc-staged-id-front')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('doc-staged-upload-id-front')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('doc-staged-id-front')), findsNothing);
      expect(requests, [
        'GET business-portal/verification',
        'POST business-portal/verification/documents/id-front',
      ]);
      expect(find.text('مرفوع'), findsOneWidget);
    },
  );
}
