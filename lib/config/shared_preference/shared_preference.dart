import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:roadik/core/audio/data/sound_preferences.dart';
import 'package:roadik/core/sharing/data/native_map_share_bridge.dart';

class AppPreferences {
  AppPreferences._internal();

  static final AppPreferences _instance = AppPreferences._internal();

  factory AppPreferences() => _instance;

  static SharedPreferences? _prefs;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static String? _secureToken;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    try {
      _secureToken = await _secureStorage.read(key: _tokenKey);
    } catch (_) {
      _secureToken = null;
    }

    // Migrate tokens saved by older app builds from plain preferences.
    final legacyToken = _prefs!.getString(_tokenKey);
    if ((_secureToken == null || _secureToken!.isEmpty) &&
        legacyToken != null &&
        legacyToken.isNotEmpty) {
      try {
        await _secureStorage.write(key: _tokenKey, value: legacyToken);
      } catch (_) {}
      _secureToken = legacyToken;
    }
    await _prefs!.remove(_tokenKey);
    await NativeMapShareBridge.syncSession(_secureToken);
  }

  Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  String? getString(String key) {
    return _prefs?.getString(key);
  }

  Future<bool> setBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }

  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  Future<bool> setInt(String key, int value) async {
    return await _prefs?.setInt(key, value) ?? false;
  }

  int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }

  Future<bool> clear() async {
    return await _prefs?.clear() ?? false;
  }

  static const String _tokenKey = 'token';
  static const String _emailKey = 'email';
  static const String _nameKey = 'name';
  static const String _phoneKey = 'phone';
  static const String _roleKey = 'role';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _defaultDashboardKey = 'default_dashboard';
  static const String _isProviderKey = 'is_provider';
  static const String _imageKey = 'image';
  static const String _isGuestKey = 'is_guest';
  static const String _guestTokenKey = 'guest_token';
  static const String _expiredGuestTokenKey = 'expired_guest_token';
  static const String _isOnboardingCompletedKey = 'is_onboarding_completed';
  static const String notificationPermissionOsRequestedKey =
      'notification_permission_os_requested';
  static const String notificationPermissionDeferredAtMsKey =
      'notification_permission_deferred_at_ms';

  Future<void> saveToken(String token) async {
    if (token.isEmpty) {
      await clearToken();
      return;
    }
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
    } catch (_) {}
    _secureToken = token;
    await remove(_tokenKey);
    await NativeMapShareBridge.syncSession(token);
  }

  String? get token => _secureToken;

  Future<void> clearToken() async {
    try {
      await _secureStorage.delete(key: _tokenKey);
    } catch (_) {}
    _secureToken = null;
    await remove(_tokenKey);
    await NativeMapShareBridge.syncSession(null);
  }

  Future<void> saveEmail(String? email) async {
    if (email == null) return;
    await setString(_emailKey, email);
  }

  String? get email => getString(_emailKey);

  Future<void> saveName(String? name) async {
    if (name == null) return;
    await setString(_nameKey, name);
  }

  String? get name => getString(_nameKey);

  Future<void> savePhone(String? phone) async {
    if (phone == null) return;
    await setString(_phoneKey, phone);
  }

  String? get phone => getString(_phoneKey);

  Future<void> saveImage(String? image) async {
    if (image == null) return;
    await setString(_imageKey, image);
  }

  String? get image => getString(_imageKey);

  Future<void> saveRole(String? role) async {
    if (role == null) return;
    await setString(_roleKey, role);
  }

  static const String _hasBusinessProfileKey = 'has_business_profile';

  String get role => getString(_roleKey) ?? 'user';

  Future<void> saveHasBusinessProfile(bool value) async {
    await setBool(_hasBusinessProfileKey, value);
    await saveIsProvider(value);
  }

  bool get hasBusinessProfile =>
      (getBool(_hasBusinessProfileKey) ?? false) ||
      isProvider ||
      role == 'merchant' ||
      role == 'seller' ||
      role == 'provider';

  Future<void> saveUserData({
    String? name,
    String? email,
    String? phone,
    String? image,
    String? role,
    String? token,
    bool? hasBusinessProfile,
  }) async {
    if (name != null) await saveName(name);
    if (email != null) await saveEmail(email);
    if (phone != null) await savePhone(phone);
    if (image != null) await saveImage(image);
    if (role != null) await saveRole(role);
    if (token != null) await saveToken(token);
    if (hasBusinessProfile != null) {
      await saveHasBusinessProfile(hasBusinessProfile);
    }
  }

  Future<void> saveDefaultDashboard(bool value) async {
    await setBool(_defaultDashboardKey, value);
  }

  bool get defaultDashboard => getBool(_defaultDashboardKey) ?? false;

  Future<void> setLoggedIn(bool value) async {
    await setBool(_isLoggedInKey, value);
  }

  bool get isLoggedIn => getBool(_isLoggedInKey) ?? false;

  Future<void> saveIsProvider(bool value) async {
    await setBool(_isProviderKey, value);
  }

  bool get isProvider =>
      (getBool(_isProviderKey) ?? false) || role == 'provider';

  Future<void> logout() async {
    final guestInfoCandidate = guestToken;
    final expiredGuestInfoCandidate = expiredGuestToken;
    final devicePreferences = {
      for (final key in [
        ...SoundPreferences.deviceKeys,
        _isOnboardingCompletedKey,
        'home_location_permission_requested',
        notificationPermissionOsRequestedKey,
      ])
        if (getBool(key) != null) key: getBool(key)!,
    };
    final deviceInts = {
      for (final key in [notificationPermissionDeferredAtMsKey])
        if (getInt(key) != null) key: getInt(key)!,
    };
    await clearToken();
    await clear();
    for (final entry in devicePreferences.entries) {
      await setBool(entry.key, entry.value);
    }
    for (final entry in deviceInts.entries) {
      await setInt(entry.key, entry.value);
    }
    if (guestInfoCandidate != null) {
      await saveGuestToken(guestInfoCandidate);
    }
    if (expiredGuestInfoCandidate != null) {
      await saveExpiredGuestToken(expiredGuestInfoCandidate);
    }
  }

  Future<void> clearAuthSession() async {
    await clearToken();
    await Future.wait([
      remove(_emailKey),
      remove(_nameKey),
      remove(_phoneKey),
      remove(_roleKey),
      remove(_imageKey),
      remove(_defaultDashboardKey),
      remove(_isProviderKey),
      remove(_hasBusinessProfileKey),
      setLoggedIn(false),
      setGuestMode(false),
    ]);
  }

  /// Clears auth session plus guest tokens and locally cached payloads
  /// (push token, cached home/bootstrap payloads) for local account removal.
  Future<void> clearLocalAccountAndCaches() async {
    await clearAuthSession();
    await Future.wait([
      clearGuestToken(),
      clearExpiredGuestToken(),
      remove('fcm_device_token'),
      remove('cached_home_payload'),
      remove('cached_app_settings'),
      remove('cached_app_languages'),
      remove('business_create_draft_v1'),
    ]);
    await setOnboardingCompleted(true);
  }

  // --- Guest Mode Methods ---

  Future<void> setGuestMode(bool value) async {
    await setBool(_isGuestKey, value);
  }

  bool get isGuest => getBool(_isGuestKey) ?? false;

  Future<void> saveGuestToken(String token) async {
    await setString(_guestTokenKey, token);
  }

  Future<void> clearGuestToken() async {
    await remove(_guestTokenKey);
  }

  Future<void> saveExpiredGuestToken(String token) async {
    await setString(_expiredGuestTokenKey, token);
  }

  Future<void> clearExpiredGuestToken() async {
    await remove(_expiredGuestTokenKey);
  }

  bool get hasGuestToken => guestToken != null && guestToken!.isNotEmpty;

  bool isValidGuestToken([String? token]) {
    final value = token ?? guestToken;
    return value != null && value.isNotEmpty;
  }

  String? get guestToken => getString(_guestTokenKey);

  String? get expiredGuestToken => getString(_expiredGuestTokenKey);

  bool get hasExpiredGuestToken => isValidGuestToken(expiredGuestToken);

  // --- Onboarding ---

  Future<void> setOnboardingCompleted(bool value) async {
    await setBool(_isOnboardingCompletedKey, value);
  }

  bool get isOnboardingCompleted => getBool(_isOnboardingCompletedKey) ?? false;
}
