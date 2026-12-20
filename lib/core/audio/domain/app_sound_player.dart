enum AppSound {
  chat('audio/roadik_chat.wav'),
  splash('audio/roadik_splash.wav');

  const AppSound(this.asset);
  final String asset;
}

abstract interface class AppSoundPlayer {
  /// Completes when playback ends, and throws on an unavailable player/asset.
  Future<void> playToCompletion(AppSound sound);
  Future<void> dispose();
}
