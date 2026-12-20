import 'package:flutter/foundation.dart';

/// Incoming shares wait until onboarding/splash have reached the app shell.
class MapShareReadiness {
  static final ready = ValueNotifier<bool>(false);
  static bool returnAfterLogin = false;
}
