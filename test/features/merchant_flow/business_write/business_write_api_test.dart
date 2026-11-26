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
    await api.createProfile({'name': 'Workshop'}, logoPath: file.path);
    expect(sent.data, isA<FormData>());
    final form = sent.data as FormData;
    expect(form.files.single.key, 'logo');
    expect(form.fields.single.value, 'Workshop');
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
