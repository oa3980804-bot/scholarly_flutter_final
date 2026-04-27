import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserEmail = 'user_email';
  static const _keyUserId = 'user_id';
  static const _keyUserName = 'user_name';

  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();
  StorageService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    assert(_prefs != null, 'StorageService not initialized. Call init() first.');
    return _prefs!;
  }

  // ── Tokens ──────────────────────────────────────────────────────────

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _p.setString(_keyAccessToken, accessToken);
    await _p.setString(_keyRefreshToken, refreshToken);
  }

  String? get accessToken => _p.getString(_keyAccessToken);
  String? get refreshToken => _p.getString(_keyRefreshToken);

  bool get hasTokens =>
      accessToken != null && accessToken!.isNotEmpty;

  Future<void> clearTokens() async {
    await _p.remove(_keyAccessToken);
    await _p.remove(_keyRefreshToken);
  }

  // ── User info cache ──────────────────────────────────────────────────

  Future<void> saveUserInfo({
    required String userId,
    required String email,
    required String name,
  }) async {
    await _p.setString(_keyUserId, userId);
    await _p.setString(_keyUserEmail, email);
    await _p.setString(_keyUserName, name);
  }

  String? get userId => _p.getString(_keyUserId);
  String? get userEmail => _p.getString(_keyUserEmail);
  String? get userName => _p.getString(_keyUserName);

  // ── Full clear (logout) ──────────────────────────────────────────────

  Future<void> clearAll() async {
    await _p.clear();
  }
}
