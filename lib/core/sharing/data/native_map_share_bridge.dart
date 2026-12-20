import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../constants/end_points.dart';

class NativeMapShareBridge {
  static const channel = MethodChannel('com.goroadik.app/map_sharing');
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> syncSession(String? token, {String? locale}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await channel.invokeMethod<void>('syncSession', {
        'token': token,
        'baseUrl': AppEndPoints.baseUrl,
        'locale': locale,
      });
    } on PlatformException catch (_) {
      debugPrint('Sharing session unavailable; open Roadik before sharing.');
    } on MissingPluginException catch (_) {
      // Unsupported host or an older installed binary.
    }
  }

  static Future<void> prefer(String reference) async {
    if (!supported) return;
    try {
      await channel.invokeMethod<void>('preferChat', {'reference': reference});
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }
}
