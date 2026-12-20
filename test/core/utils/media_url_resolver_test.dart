import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/utils/media_url_resolver.dart';
import 'package:roadik/features/auth/domain/entities/user.dart';

void main() {
  group('MediaUrlResolver', () {
    test('returns null for null or empty input', () {
      expect(MediaUrlResolver.resolve(null), isNull);
      expect(MediaUrlResolver.resolve(''), isNull);
      expect(MediaUrlResolver.resolve('   '), isNull);
    });

    test('preserves http and https URLs and cleans duplicate schemes', () {
      expect(
        MediaUrlResolver.resolve('https://www.goroadik.com/storage/a.jpg'),
        'https://www.goroadik.com/storage/a.jpg',
      );
      expect(
        MediaUrlResolver.resolve('http://cdn.example.com/pic.png'),
        'http://cdn.example.com/pic.png',
      );
      expect(
        MediaUrlResolver.resolve(
          'https:https://www.goroadik.com/storage/a.jpg',
        ),
        'https://www.goroadik.com/storage/a.jpg',
      );
    });

    test('resolves /storage/ and storage/ relative paths to origin', () {
      expect(
        MediaUrlResolver.resolve('/storage/user/avatar.jpg'),
        'https://www.goroadik.com/storage/user/avatar.jpg',
      );
      expect(
        MediaUrlResolver.resolve('storage/user/avatar.jpg'),
        'https://www.goroadik.com/storage/user/avatar.jpg',
      );
    });

    test('resolves /user/ and user/ relative paths under /storage/', () {
      expect(
        MediaUrlResolver.resolve('/user/avatar.jpg'),
        'https://www.goroadik.com/storage/user/avatar.jpg',
      );
      expect(
        MediaUrlResolver.resolve('user/avatar.jpg'),
        'https://www.goroadik.com/storage/user/avatar.jpg',
      );
    });

    test('preserves local asset paths untouched', () {
      const assetPath = 'assets/images/man_logo.svg';
      final resolved = MediaUrlResolver.resolve(assetPath);
      expect(resolved, assetPath);
      expect(MediaUrlResolver.isLocalAsset(resolved), isTrue);
      expect(MediaUrlResolver.isRemoteUrl(resolved), isFalse);
    });

    test('identifies Google-hosted avatar URLs', () {
      expect(
        MediaUrlResolver.isGoogleAvatarUrl(
          'https://lh3.googleusercontent.com/a/ACg8ocK123=s96-c',
        ),
        isTrue,
      );
      expect(
        MediaUrlResolver.isGoogleAvatarUrl(
          'https://www.goroadik.com/storage/user/avatar.jpg',
        ),
        isFalse,
      );
      expect(MediaUrlResolver.isGoogleAvatarUrl(null), isFalse);
    });

    test('UserModel.fromJson normalizes relative avatar URLs', () {
      final user = UserModel.fromJson({
        'id': 10,
        'name': 'Ali',
        'email': 'ali@example.com',
        'phone': '01000000000',
        'avatar': '/storage/user/10.jpg',
      });
      expect(user.image, 'https://www.goroadik.com/storage/user/10.jpg');

      final userFallback = UserModel.fromJson({
        'id': 11,
        'name': 'Sara',
        'email': 'sara@example.com',
        'phone': '',
        'avatar': '',
        'avatar_url': 'user/11.png',
      });
      expect(
        userFallback.image,
        'https://www.goroadik.com/storage/user/11.png',
      );
    });
  });
}
