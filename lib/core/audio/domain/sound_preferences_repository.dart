abstract interface class SoundPreferencesRepository {
  Future<bool> generalSoundEnabled();
  Future<void> setGeneralSoundEnabled(bool enabled);
  Future<bool> acceptServerPreferences(Map<String, dynamic> values);
}
