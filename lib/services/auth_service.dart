import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class LoginResult {
  const LoginResult({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
}

class AuthService {
  const AuthService();

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/v1/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'device_info': 'flutter_app',
      }),
    );

    final Map<String, dynamic> payload = _decodeJson(response.body);
    final message = payload['message']?.toString() ?? 'Request failed.';

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(message);
    }

    final data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected login response.');
    }

    return LoginResult(
      accessToken: data['access_token']?.toString() ?? '',
      refreshToken: data['refresh_token']?.toString() ?? '',
      tokenType: data['token_type']?.toString() ?? 'bearer',
      expiresIn: data['expires_in'] is int
          ? data['expires_in'] as int
          : int.tryParse('${data['expires_in']}') ?? 0,
    );
  }

  Map<String, dynamic> _decodeJson(String body) {
    if (body.isEmpty) {
      return const {};
    }

    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw Exception('Unexpected server response.');
  }
}
