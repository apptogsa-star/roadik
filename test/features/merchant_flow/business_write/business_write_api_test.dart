import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('profile null retains server create options and can_create gate', () async {
    final api = fixture((request) => {
      'profile': null,
      'can_create': true,
      'create_options': {
        'business_types': [
          {'id': 4, 'name': 'Workshop'},
        ],
        'cities': [
          {'id': 8, 'name': 'Cairo'},
        ],
      },
    });
    final result = await api.getProfile();
    expect(result.profile, isNull);
    expect(result.canCreate, isTrue);
    expect(result.businessTypes.single.id, '4');
    expect(result.cities.single.id, '8');
  });

  test('parses web-parity business_type_groups, grouped cities, and user contact flags', () async {
    final api = fixture((request) => {
      'profile': null,
      'can_create': true,
      'user': {
        'has_business_profile': false,
        'email': 'owner@example.com',
        'phone': '01012345678',
      },
      'create_options': {
        'business_type_groups': [
          {
            'id': 1,
            'slug': 'vehicles',
            'name': 'Dealerships & Cars',
            'description': 'Showrooms and rental',
            'image_url': 'https://example.com/group.webp',
            'children': [
              {
                'id': 27,
                'slug': 'car-sales',
                'name': 'Car Sales',
                'description': 'New & used cars',
                'type': 'vehicle',
              },
            ],
          },
        ],
        'governorates': [
          {'id': 1, 'name': 'Cairo'},
        ],
        'cities': {
          '1': [
            {
              'id': 1,
              'slug': 'nasr-city',
              'name': 'Nasr City',
              'latitude': 30.0561,
              'longitude': 31.33,
            },
          ],
        },
      },
    });
    final result = await api.getProfile();
    expect(result.businessTypeGroups.length, 1);
    expect(result.businessTypeGroups.single.name, 'Dealerships & Cars');
    expect(result.businessTypeGroups.single.children.single.id, '27');
    expect(result.businessTypes.single.id, '27');
    expect(result.regions.single.id, '1');
    expect(result.regions.single.name, 'Cairo');
    expect(result.cities.single.name, 'Nasr City');
    expect(result.cities.single.latitude, closeTo(30.0561, 0.0001));
    expect(result.userEmail, 'owner@example.com');
    expect(result.userPhone, '01012345678');
  });

  test('invalid profile wrapper is an error rather than an empty profile', () async {
    final api = fixture((request) => {'unexpected': true});
    expect(api.getProfile(), throwsFormatException);
  });

  test('create uses JSON without files and reads the created profile', () async {
    late RequestOptions sent;
    final api = fixture((request) {
      sent = request;
      return {
        'profile': {
          'id': 9,
          'name': 'Workshop',
          'status': 'draft',
          'actions': {'can_publish': false},
        },
        'user': {'has_business_profile': true},
      };
    });
    final result = await api.createProfile({
      'name': 'Workshop',
      'business_type_id': 4,
      'branch_city_id': 8,
      'branch_phone': '123',
    });
    expect(sent.method, 'POST');
    expect(sent.path, 'business-portal/profile');
    expect(sent.data, isA<Map>());
    expect(result.profile?.id, '9');
    expect(result.userHasBusinessProfile, isTrue);
  });

  test('create becomes multipart only when an image is attached', () async {
    final file = File('${Directory.systemTemp.path}/roadik_business_test.png');
    await file.writeAsBytes([1, 2, 3]);
    addTearDown(() => file.delete());
    late RequestOptions sent;
    final api = fixture((request) {
      sent = request;
      return {
        'profile': {'id': 9, 'name': 'Workshop'},
      };
    });
    await api.createProfile(
      {'name': 'Workshop', 'notify_leads_in_app': true},
      logoPath: file.path,
    );
    expect(sent.data, isA<FormData>());
    final form = sent.data as FormData;
    expect(form.files.single.key, 'logo');
    expect(
      form.fields.any((f) => f.key == 'name' && f.value == 'Workshop'),
      isTrue,
    );
    expect(
      form.fields.any((f) => f.key == 'notify_leads_in_app' && f.value == '1'),
      isTrue,
    );
  });

  test('profile update and publish use their distinct endpoints', () async {
    final requests = <String>[];
    final api = fixture((request) {
      requests.add('${request.method} ${request.path}');
      if (request.path.endsWith('/publish')) {
        return {'profile': {'id': 9, 'name': 'Workshop', 'status': 'published'}};
      }
      return {'profile': {'id': 9, 'name': 'Updated'}};
    });
    await api.updateProfile({'name': 'Updated', 'remove_logo': true});
    await api.publish();
    expect(requests, ['PUT business-portal/profile', 'POST business-portal/publish']);
  });

  test('branch list and create update delete carry the server IDs', () async {
    final requests = <String>[];
    final api = fixture((request) {
      requests.add('${request.method} ${request.path}');
      if (request.method == 'GET') {
        return {
          'branches': [
            {'id': 3, 'name': 'Main', 'city_id': 8, 'is_primary': true},
          ],
          'cities': [
            {'id': 8, 'name': 'Cairo'},
          ],
        };
      }
      if (request.method == 'DELETE') return null;
      return {'branch': {'id': 3, 'name': 'Main', 'city_id': 8}};
    });
    final list = await api.getBranches();
    expect(list.branches.single.id, '3');
    expect(list.cities.single.id, '8');
    await api.createBranch({'name': 'Main', 'city_id': 8});
    await api.updateBranch('3', {'name': 'Main', 'city_id': 8});
    await api.deleteBranch('3');
    expect(requests, [
      'GET business-portal/branches',
      'POST business-portal/branches',
      'PUT business-portal/branches/3',
      'DELETE business-portal/branches/3',
    ]);
  });

  test('geocode sends address city and suggest and parses suggestions', () async {
    late RequestOptions sent;
    final api = fixture((request) {
      sent = request;
      return {
        'suggestions': [
          {'label': 'Downtown', 'latitude': 30.1, 'longitude': 31.2},
        ],
      };
    });
    final result = await api.geocode('Down', cityId: '8', suggest: true);
    expect(sent.queryParameters, {'address': 'Down', 'city_id': '8', 'suggest': 1});
    expect(result.suggestions.single.label, 'Downtown');
  });

  test('verification reads checklist and progress, uploads and submits', () async {
    final requests = <String>[];
    final file = File('${Directory.systemTemp.path}/roadik_document_test.png');
    await file.writeAsBytes([1, 2, 3]);
    addTearDown(() => file.delete());
    final api = fixture((request) {
      requests.add('${request.method} ${request.path}');
      if (request.path.endsWith('/verification')) {
        return {
          'status': 'draft',
          'documents': [
            {'slug': 'license', 'label': 'License', 'status': 'missing'},
          ],
          'progress': {'can_submit': false, 'uploaded_count': 0},
          'actions': {'can_upload': true},
        };
      }
      if (request.path.contains('/documents/')) {
        expect((request.data as FormData).files.single.key, 'document');
      }
      return {'status': 'pending'};
    });
    final verification = await api.getVerification();
    expect(verification.canSubmit, isFalse);
    expect(verification.canUpload, isTrue);
    expect(verification.documents.single.slug, 'license');
    await api.uploadDocument('license', file.path);
    await api.submitVerification();
    expect(requests, [
      'GET business-portal/verification',
      'POST business-portal/verification/documents/license',
      'POST business-portal/verification/submit',
    ]);
  });

  test('verification parses live nested verification wrapper and type objects', () async {
    final api = fixture((request) => {
      'verification': {
        'status': null,
        'progress': {'required_count': 2, 'uploaded_count': 1, 'complete': false, 'can_submit': false},
        'can_upload_documents': true,
        'pending_review_notice': null,
        'documents': [
          {
            'type': {'id': 1, 'slug': 'id-front', 'name': 'بطاقة الهوية — الوجه', 'is_required': true},
            'uploaded': false,
            'locked': false,
            'can_replace': true,
            'preview_url': null,
          },
          {
            'type': {'id': 2, 'slug': 'id-back', 'name': 'بطاقة الهوية — الظهر', 'is_required': true},
            'uploaded': true,
            'locked': false,
            'can_replace': true,
            'preview_url': 'https://example.com/back.jpg',
          },
        ],
      },
      'profile': {'id': 35, 'slug': 'agh', 'status': 'draft'},
    });

    final verification = await api.getVerification();
    expect(verification.canUpload, isTrue);
    expect(verification.canSubmit, isFalse);
    expect(verification.documents.length, 2);
    expect(verification.documents[0].slug, 'id-front');
    expect(verification.documents[0].label, 'بطاقة الهوية — الوجه');
    expect(verification.documents[0].isRequired, isTrue);
    expect(verification.documents[0].uploaded, isFalse);
    expect(verification.documents[0].status, 'missing');
    expect(verification.documents[1].slug, 'id-back');
    expect(verification.documents[1].uploaded, isTrue);
    expect(verification.documents[1].status, 'uploaded');
  });

  test('verification parses multi-file upload policy and supports media deletion', () async {
    final requests = <String>[];
    final file = File('${Directory.systemTemp.path}/roadik_reg_test.pdf');
    await file.writeAsBytes([0x25, 0x50, 0x44, 0x46]);
    addTearDown(() => file.delete());

    final api = fixture((request) {
      requests.add('${request.method} ${request.path}');
      if (request.method == 'DELETE') {
        return {
          'removed': true,
          'verification': {
            'status': null,
            'can_upload_documents': true,
            'progress': {'required_count': 1, 'uploaded_count': 0, 'can_submit': false},
            'documents': [
              {
                'type': {
                  'id': 3,
                  'slug': 'commercial-register',
                  'name': 'Commercial registration',
                  'is_required': false,
                  'upload_mode': 'image_or_pdf',
                  'max_files': 3,
                  'max_filesize_kb': 8192,
                  'accepts_images': true,
                  'accepts_pdf': true,
                  'requires_crop': false,
                },
                'uploaded': false,
                'locked': false,
                'can_manage': true,
                'can_add': true,
                'can_replace': false,
                'file_count': 0,
                'remaining_slots': 3,
                'files': [],
              },
            ],
          },
        };
      }
      return {
        'uploaded': true,
        'verification': {
          'status': null,
          'can_upload_documents': true,
          'progress': {'required_count': 1, 'uploaded_count': 1, 'can_submit': true},
          'documents': [
            {
              'type': {
                'id': 1,
                'slug': 'id-front',
                'name': 'National ID — front',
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
                  'url': 'https://example.com/id-front.jpg',
                  'name': 'id-front.jpg',
                  'mime_type': 'image/jpeg',
                  'is_pdf': false,
                  'size': 245760,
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
                'max_files': 3,
                'max_filesize_kb': 8192,
                'accepts_images': true,
                'accepts_pdf': true,
                'requires_crop': false,
              },
              'uploaded': true,
              'locked': false,
              'can_manage': true,
              'can_add': true,
              'can_replace': false,
              'file_count': 1,
              'remaining_slots': 2,
              'files': [
                {
                  'id': 202,
                  'url': 'https://example.com/reg.pdf',
                  'name': 'reg.pdf',
                  'mime_type': 'application/pdf',
                  'is_pdf': true,
                  'size': 102400,
                },
              ],
            },
          ],
        },
      };
    });

    final verification = await api.getVerification();
    expect(verification.documents[0].uploadMode, 'cropped_image');
    expect(verification.documents[0].cropPreset, 'id_card');
    expect(verification.documents[0].requiresCrop, isTrue);
    expect(verification.documents[0].files.single.id, '101');
    expect(verification.documents[1].isMultiFile, isTrue);
    expect(verification.documents[1].acceptsPdf, isTrue);
    expect(verification.documents[1].maxFiles, 3);
    expect(verification.documents[1].remainingSlots, 2);
    expect(verification.documents[1].files.single.isPdf, isTrue);

    final afterUpload = await api.uploadDocument('commercial-register', file.path);
    expect(afterUpload, isNotNull);

    final afterDelete = await api.deleteDocumentMedia('commercial-register', '202');
    expect(afterDelete, isNotNull);
    expect(afterDelete!.documents.single.files, isEmpty);
    expect(requests, [
      'GET business-portal/verification',
      'POST business-portal/verification/documents/commercial-register',
      'DELETE business-portal/verification/documents/commercial-register/media/202',
    ]);
  });
}

BusinessWriteApi fixture(Map<String, dynamic>? Function(RequestOptions) response) {
  final dio = Dio();
  dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
    handler.resolve(Response(
      requestOptions: request,
      statusCode: 200,
      data: {'status': true, 'data': response(request)},
    ));
  }));
  return BusinessWriteApi(apiClient: ApiClient(dio: dio));
}
