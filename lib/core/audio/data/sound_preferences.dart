import 'package:shared_preferences/shared_preferences.dart';
import '../domain/sound_preferences_repository.dart';

/// Device preferences are also read by Firebase's background isolate.
class SoundPreferences implements SoundPreferencesRepository {
  const SoundPreferences();

  static const generalSoundKey = 'notification_sound_enabled';
  static const deviceKeys = [generalSoundKey];

  Future<SharedPreferences> _freshPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    // SharedPreferences keeps an isolate-local cache; FCM must see UI changes.
    await preferences.reload();
    return preferences;
  }

  @override
  Future<bool> generalSoundEnabled() async =>
      (await _freshPreferences()).getBool(generalSoundKey) ?? true;

  @override
  Future<void> setGeneralSoundEnabled(bool enabled) async {
    final preferences = await _freshPreferences();
    await preferences.setBool(generalSoundKey, enabled);
  }

  /// Missing fields from an older backend never erase the user's local choice.
  @override
  Future<bool> acceptServerPreferences(Map<String, dynamic> values) async {
    final enabled = values[generalSoundKey];
    if (enabled is bool) await setGeneralSoundEnabled(enabled);
    return generalSoundEnabled();
  }
}
