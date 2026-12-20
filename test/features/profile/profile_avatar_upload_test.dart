import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/auth/domain/entities/user.dart';
import 'package:roadik/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:roadik/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:roadik/features/profile/domain/repositories/profile_repository.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';
import 'package:roadik/features/profile/presentation/widgets/edit_profile_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _FailingProfileRemoteDataSource implements ProfileRemoteDataSource {
  @override
  Future<UserModel> getProfile() =>
      throw const ValidationFailure('Profile validation error');

  @override
  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  }) => throw const ValidationFailure('Update validation error');

  @override
  Future<UserModel> uploadAvatar(File imageFile) =>
      throw const ValidationFailure('Avatar must be an image under 2MB');
}

class _FakeImagePicker extends ImagePicker {
  _FakeImagePicker(this.fileToReturn);

  final XFile? fileToReturn;
  double? capturedMaxWidth;
  double? capturedMaxHeight;
  int? capturedImageQuality;
  ImageSource? capturedSource;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    capturedSource = source;
    capturedMaxWidth = maxWidth;
    capturedMaxHeight = maxHeight;
    capturedImageQuality = imageQuality;
    return fileToReturn;
  }
}

class _FakeProfileRepository implements ProfileRepository {
  UserModel serverUser;
  UserModel? uploadResponseUser;
  String? cachedImageAtGetProfileCall;

  _FakeProfileRepository({required this.serverUser, this.uploadResponseUser});

  @override
  Future<Either<Failure, UserModel>> getProfile() async {
    cachedImageAtGetProfileCall = AppPreferences().image;
    return Right(serverUser);
  }

  @override
  Future<Either<Failure, UserModel>> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  }) async {
    return Right(serverUser);
  }

  @override
  Future<Either<Failure, UserModel>> uploadAvatar(File imageFile) async {
    final updated = uploadResponseUser ?? serverUser;
    serverUser = updated;
    return Right(updated);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  setUp(() async {
    await AppPreferences().clearAuthSession();
  });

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

  test(
    'ProfileRepositoryImpl preserves ValidationFailure messages instead of wrapping them',
    () async {
      final repo = ProfileRepositoryImpl(
        remoteDataSource: _FailingProfileRemoteDataSource(),
      );

      final result = await repo.uploadAvatar(File('dummy.png'));

      result.fold((failure) {
        expect(failure, isA<ValidationFailure>());
        expect(failure.message, 'Avatar must be an image under 2MB');
      }, (_) => fail('Expected Left(ValidationFailure)'));
    },
  );

  test(
    'ProfileCubit.uploadAvatar resizes to 512x512@85 and saves cache before loadProfile',
    () async {
      await AppPreferences().setLoggedIn(true);
      await AppPreferences().saveUserData(
        name: 'Khaled',
        email: 'khaled@example.com',
        phone: '01000000000',
        image: 'https://www.goroadik.com/storage/user/old.jpg',
        role: 'user',
      );

      final picker = _FakeImagePicker(XFile('picked_avatar.jpg'));
      final repo = _FakeProfileRepository(
        serverUser: const UserModel(
          name: 'Khaled',
          email: 'khaled@example.com',
          phone: '01000000000',
          role: 'user',
          image: 'https://www.goroadik.com/storage/user/old.jpg',
        ),
        uploadResponseUser: const UserModel(
          name: 'Khaled',
          email: 'khaled@example.com',
          phone: '01000000000',
          role: 'user',
          image: '/storage/user/new.jpg',
        ),
      );
      final cubit = ProfileCubit(repository: repo, picker: picker);
      addTearDown(cubit.close);

      await cubit.loadProfile();
      await cubit.uploadAvatar();

      expect(picker.capturedSource, ImageSource.gallery);
      expect(picker.capturedMaxWidth, 512);
      expect(picker.capturedMaxHeight, 512);
      expect(picker.capturedImageQuality, 85);
      expect(
        repo.cachedImageAtGetProfileCall,
        'https://www.goroadik.com/storage/user/new.jpg',
      );
      expect(
        AppPreferences().image,
        'https://www.goroadik.com/storage/user/new.jpg',
      );
      expect(cubit.state, isA<ProfileLoaded>());
      expect(
        (cubit.state as ProfileLoaded).user.image,
        'https://www.goroadik.com/storage/user/new.jpg',
      );
    },
  );

  test(
    'ProfileCubit.loadProfile keeps cached Google photo when server avatar is empty',
    () async {
      const googlePhoto = 'https://lh3.googleusercontent.com/a/user-photo=s96-c';
      await AppPreferences().setLoggedIn(true);
      await AppPreferences().saveUserData(
        name: 'Google User',
        email: 'g@example.com',
        phone: '',
        image: googlePhoto,
        role: 'user',
      );

      final repo = _FakeProfileRepository(
        serverUser: const UserModel(
          name: 'Google User',
          email: 'g@example.com',
          phone: '',
          role: 'user',
          image: null,
        ),
      );
      final cubit = ProfileCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.loadProfile();

      expect(cubit.state, isA<ProfileLoaded>());
      expect((cubit.state as ProfileLoaded).user.image, googlePhoto);
      expect(AppPreferences().image, googlePhoto);
    },
  );

  testWidgets('EditProfileAvatarSection triggers upload when tapping the avatar circle', (
    tester,
  ) async {
    var tapCount = 0;
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: EditProfileAvatarSection(
              imageUrl: null,
              isLoading: false,
              onUploadTap: () => tapCount++,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('edit-profile-avatar-tap')));
    await tester.pump();

    expect(tapCount, 1);
  });
}
