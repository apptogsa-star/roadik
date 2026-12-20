import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../domain/app_sound_player.dart';

class AssetSoundPlayer implements AppSoundPlayer {
  final Map<AudioPlayer, Completer<void>> _players = {};
  bool _disposed = false;

  @override
  Future<void> playToCompletion(AppSound sound) async {
    if (_disposed) throw StateError('Sound player is disposed');
    final player = AudioPlayer();
    final completed = Completer<void>();
    _players[player] = completed;
    final subscription = player.onPlayerComplete.listen(
      (_) {
        if (!completed.isCompleted) completed.complete();
      },
      onError: (Object error, StackTrace trace) {
        if (!completed.isCompleted) completed.completeError(error, trace);
      },
    );
    try {
      // Listen before starting: even a very short sound must signal completion.
      await Future.wait<void>([
        _startAndWait(player, sound, completed.future),
        completed.future,
      ], eagerError: true);
    } finally {
      await subscription.cancel();
      if (_players.remove(player) != null) await _release(player);
    }
  }

  Future<void> _startAndWait(
    AudioPlayer player,
    AppSound sound,
    Future<void> completion,
  ) async {
    await _start(player, sound).timeout(const Duration(seconds: 8));
    final duration = await player.getDuration().timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
    // A watchdog handles a missing native completion event, without shortening
    // the supplied clip (or a longer replacement) to the animation's duration.
    await completion.timeout(
      (duration ?? const Duration(minutes: 10)) + const Duration(seconds: 15),
    );
  }

  Future<void> _start(AudioPlayer player, AppSound sound) async {
    await player.setReleaseMode(ReleaseMode.stop);
    if (_disposed || !_players.containsKey(player)) return;
    await player.play(
      AssetSource(sound.asset),
      ctx: AudioContext(
        android: AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: sound == AppSound.chat
              ? AndroidUsageType.notificationCommunicationInstant
              : AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.none,
        ),
        // Ambient mixes with other audio and respects the iPhone mute switch.
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ),
    );
  }

  Future<void> _release(AudioPlayer player) async {
    try {
      await player.dispose().timeout(const Duration(seconds: 2));
    } catch (_) {
      // Native playback may have failed before the platform player was created.
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    final active = _players.entries.toList();
    _players.clear();
    for (final entry in active) {
      if (!entry.value.isCompleted) {
        entry.value.completeError(StateError('Sound playback cancelled'));
      }
    }
    await Future.wait(active.map((entry) => _release(entry.key)));
  }
}
