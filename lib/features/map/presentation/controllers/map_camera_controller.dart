import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import '../../data/map_view_session.dart';
import '../../domain/entities/map_camera_pose.dart';
import '../../domain/repositories/map_camera_driver.dart';

/// Coordinates GPS, camera readiness and gestures. Having a GPS fix alone
/// never activates the location button; native camera events confirm centering.
class MapCameraController extends ChangeNotifier {
  MapCameraController(this.session, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      _initialFocusPending = session.camera == null;

  final MapViewSession session;
  final DateTime Function() _now;
  MapCameraDriver? _driver;
  DeviceLocation? _location;
  MapCameraPose? _actualPose;
  bool _initialFocusPending;
  bool _locationFocusWanted = false;
  bool _explicitFocusPending = false;
  bool _disposed = false;
  int _revision = 0;
  Timer? _expiryTimer;

  MapCameraPose get initialPose => session.camera ?? MapCameraPose.overview;
  bool get isCenteredOnUser =>
      _driver != null &&
      _locationFocusWanted &&
      _location != null &&
      _location!.isFresh(_now()) &&
      (_actualPose?.isCenteredOn(_location!.latitude, _location!.longitude) ??
          false);

  Future<void> attach(MapCameraDriver driver) async {
    if (_disposed) return;
    _driver = driver;
    if (_explicitFocusPending) {
      await centerOnUser(animate: false);
      return;
    }
    final saved = session.camera;
    if (saved != null) {
      _locationFocusWanted = true;
      await _move(saved, animate: false);
    } else {
      await _tryInitialFocus();
    }
  }

  void detach() {
    if (_disposed) return;
    _driver = null;
    _actualPose = null;
    notifyListeners();
  }

  Future<void> updateLocation(DeviceLocation? location) async {
    if (_disposed) return;
    _location = location?.isFresh(_now()) == true ? location : null;
    _expiryTimer?.cancel();
    if (_location != null) {
      final remaining = _location!.measuredAt
          .add(const Duration(minutes: 5))
          .difference(_now());
      _expiryTimer = Timer(remaining + const Duration(milliseconds: 1), () {
        if (!_disposed) notifyListeners();
      });
    }
    if (_location == null) {
      _locationFocusWanted = false;
      _explicitFocusPending = false;
    }
    notifyListeners();
    await _tryInitialFocus();
  }

  Future<void> _tryInitialFocus() async {
    if (!_initialFocusPending || _driver == null || _location == null) return;
    _initialFocusPending = false;
    await centerOnUser(animate: false);
  }

  // Capture before awaiting permissions/GPS. A gesture or selection makes a
  // late result ineligible to move the camera away from the user's new view.
  int beginLocationAction() {
    _initialFocusPending = false;
    _locationFocusWanted = false;
    _explicitFocusPending = false;
    notifyListeners();
    return ++_revision;
  }

  Future<void> centerOnUser({int? revision, bool animate = true}) async {
    if (_disposed || (revision != null && revision != _revision)) return;
    final fix = _location;
    if (fix == null || !fix.isFresh(_now())) {
      _explicitFocusPending = false;
      return;
    }
    _initialFocusPending = false;
    if (_driver == null) {
      _explicitFocusPending = true;
      return;
    }
    _explicitFocusPending = false;
    _locationFocusWanted = true;
    await _move(
      MapCameraPose(latitude: fix.latitude, longitude: fix.longitude, zoom: 15),
      animate: animate,
    );
  }

  void userGesture() {
    if (_disposed) return;
    _revision++;
    _initialFocusPending = false;
    _locationFocusWanted = false;
    _explicitFocusPending = false;
    unawaited(
      _driver?.cancelAnimation().catchError((Object _) {}) ??
          Future<void>.value(),
    );
    notifyListeners();
  }

  void suspend() {
    _revision++;
    _initialFocusPending = false;
    _explicitFocusPending = false;
    unawaited(
      _driver?.cancelAnimation().catchError((Object _) {}) ??
          Future<void>.value(),
    );
  }

  Future<void> showPlace(MapCameraPose pose) async {
    userGesture();
    await _move(pose, animate: true);
  }

  void cameraChanged(MapCameraPose pose) {
    if (_disposed) return;
    final wasCentered = isCenteredOnUser;
    _actualPose = pose;
    // Initial overview callbacks may arrive before GPS. They must not prevent
    // the first automatic focus once the map and a valid fix are both ready.
    if (!_initialFocusPending) session.camera = pose;
    if (wasCentered != isCenteredOnUser) notifyListeners();
  }

  Future<void> _move(MapCameraPose pose, {required bool animate}) async {
    try {
      await _driver?.moveTo(pose, animate: animate);
    } catch (_) {
      if (_disposed) return;
      _locationFocusWanted = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _expiryTimer?.cancel();
    _driver = null;
    super.dispose();
  }
}
