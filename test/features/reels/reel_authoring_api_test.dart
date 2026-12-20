import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/reels/authoring/reel_authoring_api.dart';

void main() {
  test('categoryOptions calls GET reels/category-options and parses nested categories', () async {
    final requests = <String>[];
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requests.add('${options.method} ${options.path}?locale=${options.queryParameters['locale']}');
      handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          'status': true,
          'data': {
            'categories': [
              {
                'id': 1,
                'slug': 'vehicles',
                'name': 'معارض وسيارات',
                'children': [
                  {
                    'id': 3,
                    'slug': 'buy-used-vehicle',
                    'name': 'سيارات مستعملة',
                    'requires_vehicle_fields': true,
                  },
                ],
              },
            ],
          },
        },
      ));
    }));
    final api = ReelAuthoringApi(apiClient: ApiClient(dio: dio));

    final items = await api.categoryOptions(locale: 'ar');
    expect(requests, ['GET reels/category-options?locale=ar']);
    expect(items.length, 1);
    expect(items.single.slug, 'vehicles');
    expect(items.single.children.single.id, 3);
    expect(items.single.children.single.requiresVehicleFields, isTrue);
  });

  test('vehicle catalog reads data.items and keeps server IDs', () async {
    final requests = <String>[];
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requests.add('${options.path}:${options.queryParameters['make_id']}');
      handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': true, 'data': {'items': [{'id': 3, 'name': 'Model'}]}},
      ));
    }));
    final api = ReelAuthoringApi(apiClient: ApiClient(dio: dio));

    final items = await api.vehicleOptions('models', query: {'make_id': 2});
    expect(requests, ['vehicle/models:2']);
    expect(items.single.id, 3);
    expect(items.single.label, 'Model');
  });

  test('draft payload separates service and vehicle fields', () {
    final service = ReelDraftInput(
      kind: ReelContentKind.service,
      mediaType: ReelMediaType.photos,
      photoTokens: const ['photo-token'],
      caption: 'Wash',
      categoryId: 12,
    );
    expect(service.toJson(), {
      'media_type': 'photos',
      'photo_media_tokens': ['photo-token'],
      'caption': 'Wash',
      'category_id': 12,
    });
    expect(service.toJson().containsKey('publish_kind'), isFalse);
    expect(
      () => ReelDraftInput(
        kind: ReelContentKind.service,
        mediaType: ReelMediaType.photos,
        photoTokens: const ['photo-token'],
        categoryId: 12,
        price: '500',
      ).toJson(),
      throwsArgumentError,
    );
  });

  test('photo upload token and draft creation use documented endpoints', () async {
    final requests = <String>[];
    Map<String, dynamic>? draftBody;
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requests.add('${options.method} ${options.path}');
      if (options.path == 'reels/media/upload-chunk') {
        expect(options.data, isA<FormData>());
        final fields = (options.data as FormData).fields;
        expect(fields.any((field) => field.key == 'media_type' && field.value == 'photos'), isTrue);
      } else if (options.path == 'reels') {
        draftBody = Map<String, dynamic>.from(options.data as Map);
      }
      handler.resolve(Response(
        requestOptions: options,
        statusCode: 201,
        data: {
          'status': true,
          'data': options.path == 'reels'
              ? {'reel': {'id': 41, 'status': 'draft', 'actions': {'can_publish': true}}}
              : {'token': 'photo-token'},
        },
      ));
    }));
    final api = ReelAuthoringApi(apiClient: ApiClient(dio: dio));

    final token = await api.uploadMedia(
      XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'photo.jpg', mimeType: 'image/jpeg'),
      ReelMediaType.photos,
    );
    final reel = await api.createDraft(ReelDraftInput(
      kind: ReelContentKind.general,
      mediaType: ReelMediaType.photos,
      photoTokens: [token],
      caption: 'Hello',
    ));
    expect(requests, ['POST reels/media/upload-chunk', 'POST reels']);
    expect(draftBody, {
      'media_type': 'photos',
      'photo_media_tokens': ['photo-token'],
      'caption': 'Hello',
    });
    expect(reel.id, '41');
    expect(reel.canPublish, isTrue);
  });

  test('manage update delete retain reel identity', () async {
    final requests = <String>[];
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requests.add('${options.method} ${options.path}');
      handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': true, 'data': {'reel': {'id': 41, 'status': 'draft'}}},
      ));
    }));
    final api = ReelAuthoringApi(apiClient: ApiClient(dio: dio));

    final reel = await api.getManage('41');
    await api.update('41', {'caption': 'Edited'});
    await api.delete('41');
    expect(reel.id, '41');
    expect(requests, [
      'GET reels/41/manage',
      'PUT reels/41',
      'DELETE reels/41',
    ]);
  });
}

