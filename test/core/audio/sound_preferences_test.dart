import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/audio/data/sound_preferences.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const sounds = SoundPreferences();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });
  setUp(() => AppPreferences().clear());

  test(
    'default is true; explicit backend false and true are persisted',
    () async {
      expect(await sounds.generalSoundEnabled(), isTrue);
      expect(await sounds.acceptServerPreferences({}), isTrue);
      expect(
        await sounds.acceptServerPreferences({
          SoundPreferences.generalSoundKey: false,
        }),
        isFalse,
      );
      expect(await sounds.generalSoundEnabled(), isFalse);
      expect(
        await sounds.acceptServerPreferences({
          SoundPreferences.generalSoundKey: true,
        }),
        isTrue,
      );
    },
  );

  test('missing/null backend field preserves the local switch', () async {
    await sounds.setGeneralSoundEnabled(false);
    expect(await sounds.acceptServerPreferences({}), isFalse);
    final parsed = NotificationPreferences.fromJson({
      'preferences': {SoundPreferences.generalSoundKey: null},
    });
    expect(parsed.notificationSoundEnabled, isTrue);
    expect(
      parsed.values.containsKey(SoundPreferences.generalSoundKey),
      isFalse,
    );
    expect(await sounds.acceptServerPreferences(parsed.values), isFalse);
  });

  test(
    'logout keeps notification sound choice and onboarding completion',
    () async {
      await sounds.setGeneralSoundEnabled(false);
      await AppPreferences().setOnboardingCompleted(true);
      await AppPreferences().saveToken('test-token');
      await AppPreferences().setLoggedIn(true);
      await AppPreferences().logout();
      expect(AppPreferences().token, isNull);
      expect(AppPreferences().isLoggedIn, isFalse);
      expect(AppPreferences().isOnboardingCompleted, isTrue);
      expect(await sounds.generalSoundEnabled(), isFalse);
    },
  );
}
