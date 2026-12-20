import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import '../domain/device_location.dart';
import '../domain/device_location_repository.dart';

/// Foreground location shared by Home, discovery, chat, business creation and
/// map. Never tracks in the background and never opens settings without an
/// explicit UI action.
class GeolocatorLocationRepository implements DeviceLocationRepository {
  GeolocatorLocationRepository({
    GeolocatorPlatform? platform,
    bool Function()? hasPrompted,
    Future<void> Function()? markPrompted,
    DateTime Function()? now,
    bool? canResolveLocationServiceInApp,
  }) : _platform = platform ?? GeolocatorPlatform.instance,
       _hasPrompted =
           hasPrompted ??
           (() => AppPreferences().getBool(homePromptKey) ?? false),
       _markPrompted =
           markPrompted ??
           (() async {
             await AppPreferences().setBool(homePromptKey, true);
           }),
       _now = now ?? DateTime.now,
       _canResolveLocationServiceInApp =
           canResolveLocationServiceInApp ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  static final shared = GeolocatorLocationRepository();
  static const homePromptKey = 'home_location_permission_requested';

  final GeolocatorPlatform _platform;
  final bool Function() _hasPrompted;
  final Future<void> Function() _markPrompted;
  final DateTime Function() _now;
  final bool _canResolveLocationServiceInApp;
  DeviceLocation? _cached;
  Future<LocationAccess>? _pending;
  LocationRequest? _pendingRequest;
  bool _promptedThisRun = false;
  bool _needsSettings = false;

  @override
  Future<LocationAccess> readCached() async {
    final pending = _pending;
    if (pending != null) return pending;
    try {
      if (!await _serviceEnabled()) {
        return _withoutLocation(LocationAccessStatus.serviceDisabled);
      }
      final permission = await _checkPermission();
      if (!_allowed(permission)) {
        return _withoutLocation(
          permission == LocationPermission.deniedForever || _needsSettings
              ? LocationAccessStatus.settingsRequired
              : LocationAccessStatus.denied,
        );
      }
      _needsSettings = false;
      final fix = _cached;
      if (fix != null && fix.isFresh(_now())) {
        return LocationAccess.available(fix);
      }
    } catch (_) {}
    return _withoutLocation(LocationAccessStatus.unavailable);
  }

  @override
  Future<LocationAccess> locate({
    LocationRequest request = LocationRequest.passive,
  }) async {
    final pending = _pending;
    if (pending != null) {
      final wasPassive = _pendingRequest == LocationRequest.passive;
      final result = await pending;
      // An explicit tap must not be swallowed by a concurrent passive lookup.
      if (wasPassive &&
          request != LocationRequest.passive &&
          (result.status == LocationAccessStatus.denied ||
              result.status == LocationAccessStatus.serviceDisabled ||
              request == LocationRequest.userRefresh)) {
        return locate(request: request);
      }
      return result;
    }
    _pendingRequest = request;
    final operation = _locate(request);
    _pending = operation;
    try {
      return await operation;
    } finally {
      _pending = null;
      _pendingRequest = null;
    }
  }

  Future<LocationAccess> _locate(LocationRequest request) async {
    final isExplicitUserRequest =
        request == LocationRequest.userAction ||
        request == LocationRequest.userRefresh;
    final resolveServiceInApp =
        isExplicitUserRequest && _canResolveLocationServiceInApp;
    try {
      // On iOS (where CoreLocation cannot prompt to enable global Location
      // Services or ask permission while global services are off) and on
      // passive / automatic Home reads (which must not pop a GPS prompt),
      // return serviceDisabled before prompting.
      var serviceEnabled = true;
      if (!resolveServiceInApp) {
        if (!await _serviceEnabled()) {
          return _withoutLocation(LocationAccessStatus.serviceDisabled);
        }
      }

      var permission = await _checkPermission();
      if (_allowed(permission)) {
        _needsSettings = false;
      } else {
        _cached = null;
        if (permission == LocationPermission.deniedForever || _needsSettings) {
          return _withoutLocation(LocationAccessStatus.settingsRequired);
        }
        final shouldAsk =
            isExplicitUserRequest ||
            (request == LocationRequest.firstHomeVisit &&
                !_promptedThisRun &&
                !_hasPrompted());
        if (permission == LocationPermission.denied && shouldAsk) {
          _promptedThisRun = true;
          await _markPrompted();
          permission = await _platform.requestPermission();
        }
        if (permission == LocationPermission.deniedForever) {
          _needsSettings = true;
          return _withoutLocation(LocationAccessStatus.settingsRequired);
        }
        if (!_allowed(permission)) {
          return _withoutLocation(LocationAccessStatus.denied);
        }
      }

      if (resolveServiceInApp) {
        serviceEnabled = await _serviceEnabled();
      }

      final cached = _cached;
      if (serviceEnabled &&
          request != LocationRequest.userRefresh &&
          cached != null &&
          cached.isFresh(_now())) {
        return LocationAccess.available(cached);
      }

      // On explicit Android user actions, calling getCurrentPosition directly
      // when GPS is off lets Google Play Services show the native in-app
      // "Turn on device location" dialog (ResolvableApiException) instead of
      // immediately sending the user to phone Settings. If declined or GMS is
      // unavailable, geolocator throws LocationServiceDisabledException.
      final fix = await _readPosition(
        allowResolutionPromptTime: resolveServiceInApp && !serviceEnabled,
      );
      if (fix == null || !fix.isFresh(_now())) {
        return _withoutLocation(LocationAccessStatus.unavailable);
      }
      _cached = fix;
      return LocationAccess.available(fix);
    } on LocationServiceDisabledException {
      return _withoutLocation(LocationAccessStatus.serviceDisabled);
    } on PermissionDeniedException {
      try {
        final current = await _checkPermission();
        if (current == LocationPermission.deniedForever || _needsSettings) {
          _needsSettings = true;
          return _withoutLocation(LocationAccessStatus.settingsRequired);
        }
      } catch (_) {}
      return _withoutLocation(LocationAccessStatus.denied);
    } catch (_) {
      return _withoutLocation(LocationAccessStatus.unavailable);
    }
  }

  Future<DeviceLocation?> _readPosition({
    required bool allowResolutionPromptTime,
  }) async {
    final timeLimit = allowResolutionPromptTime
        ? const Duration(seconds: 25)
        : const Duration(seconds: 12);
    final outerTimeout = allowResolutionPromptTime
        ? const Duration(seconds: 28)
        : const Duration(seconds: 14);
    try {
      final position = await _platform
          .getCurrentPosition(
            locationSettings: LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: timeLimit,
            ),
          )
          .timeout(outerTimeout);
      return _toDeviceLocation(position);
    } on TimeoutException {
      try {
        final lastKnown = await _platform
            .getLastKnownPosition()
            .timeout(const Duration(seconds: 2));
        if (lastKnown != null) {
          final fallback = _toDeviceLocation(lastKnown);
          if (fallback.isFresh(_now())) return fallback;
        }
      } catch (_) {}
      return null;
    }
  }

  DeviceLocation _toDeviceLocation(Position position) => DeviceLocation(
    latitude: position.latitude,
    longitude: position.longitude,
    accuracy: position.accuracy,
    measuredAt: position.timestamp,
  );

  LocationAccess _withoutLocation(LocationAccessStatus status) {
    _cached = null;
    return LocationAccess(status);
  }

  bool _allowed(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;

  Future<bool> _serviceEnabled() =>
      _platform.isLocationServiceEnabled().timeout(const Duration(seconds: 3));

  Future<LocationPermission> _checkPermission() =>
      _platform.checkPermission().timeout(const Duration(seconds: 3));

  @override
  Future<bool> openAppSettings() => _platform.openAppSettings();

  @override
  Future<bool> openLocationSettings() => _platform.openLocationSettings();
}
