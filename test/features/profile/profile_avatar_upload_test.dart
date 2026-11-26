import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/profile/data/datasources/profile_remote_data_source.dart';

class _CapturingApiClient extends ApiClient {
  _CapturingApiClient() : super(dio: Dio());

  FormData? sentForm;
  String? sentPath;

  @override
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    ProgressCallback? onSendProgress,
  }) async {
    sentPath = path;
    sentForm = data as FormData;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: {
        'status': true,
        'data': {
          'id': 1,
          'name': 'Test user',
          'email': 'test@example.com',
          'phone': '',
          'type': 'client',
          'avatar': 'https://example.com/avatar.png',
        },
      },
    );
  }
}

void main() {
  test('avatar upload uses the API multipart field named avatar', () async {
    final tempDirectory = await Directory.systemTemp.createTemp(
      'roadik-avatar-',
    );
    final image = File(
      '${tempDirectory.path}${Platform.pathSeparator}avatar.png',
    );
    await image.writeAsBytes([137, 80, 78, 71, 13, 10, 26, 10]);
    addTearDown(() => tempDirectory.delete(recursive: true));
    final client = _CapturingApiClient();
    final source = ProfileRemoteDataSourceImpl(apiClient: client);

    await source.uploadAvatar(image);

    expect(client.sentPath, 'profile/avatar');
    expect(client.sentForm!.files.map((entry) => entry.key), ['avatar']);
    expect(client.sentForm!.files.single.value.filename, 'avatar.png');
  });
}
