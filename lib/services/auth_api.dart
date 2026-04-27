import '../models/models.dart';
import 'api_client.dart';
import 'storage_service.dart';

class AuthApi {
  static AuthApi? _instance;
  static AuthApi get instance => _instance ??= AuthApi._();
  AuthApi._();

  // ── Register ────────────────────────────────────────────────────────

  Future<UserModel> register({
    required String email,
    required String fullName,
    required String password,
  }) async {
    final data = await api.post(
      '/auth/register',
      body: {'email': email, 'full_name': fullName, 'password': password},
      auth: false,
    );
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  // ── Login ────────────────────────────────────────────────────────────

  Future<TokenModel> login({
    required String email,
    required String password,
  }) async {
    final data = await api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
      auth: false,
    );
    final token = TokenModel.fromJson(data as Map<String, dynamic>);
    await StorageService.instance.saveTokens(
      accessToken: token.accessToken,
      refreshToken: token.refreshToken,
    );
    return token;
  }

  // ── Logout ───────────────────────────────────────────────────────────

  Future<void> logout() async {
    final refresh = StorageService.instance.refreshToken;
    if (refresh != null) {
      try {
        await api.post('/auth/logout', body: {'refresh_token': refresh});
      } catch (_) {}
    }
    await StorageService.instance.clearAll();
  }

  // ── Verify email OTP ─────────────────────────────────────────────────

  Future<UserModel> verifyEmail({
    required String email,
    required String code,
  }) async {
    final data = await api.post(
      '/auth/verify-email',
      body: {'email': email, 'code': code, 'purpose': 'email_verify'},
      auth: false,
    );
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  // ── Forgot password ──────────────────────────────────────────────────

  Future<void> forgotPassword(String email) async {
    await api.post(
      '/auth/forgot-password',
      body: {'email': email},
      auth: false,
    );
  }

  // ── Reset password ───────────────────────────────────────────────────

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await api.post(
      '/auth/reset-password',
      body: {'email': email, 'code': code, 'new_password': newPassword},
      auth: false,
    );
  }

  // ── Get current user ─────────────────────────────────────────────────

  Future<UserModel> getMe() async {
    final data = await api.get('/auth/me');
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  // ── Resend OTP ───────────────────────────────────────────────────────

  /// For email verification (no token yet) use the public endpoint.
  /// For password reset, just re-call forgotPassword.
  Future<void> resendVerification(String email) async {
    await api.post('/auth/resend-verification',
        body: {'email': email}, auth: false);
  }

  Future<void> resendOtp() async {
    await api.post('/auth/resend-otp');
  }
}

final authApi = AuthApi.instance;
