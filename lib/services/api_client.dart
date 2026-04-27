import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/models.dart';
import 'storage_service.dart';

/// Central HTTP client.
/// 
/// Handles:
///   • Auth header injection
///   • Automatic token refresh on 401
///   • Redirect to login when refresh token is also expired
///   • Paginated + standard response parsing

// Global navigator callback — set by main.dart so we can redirect to login
typedef NavigateToLogin = void Function();
NavigateToLogin? onSessionExpired;

class ApiClient {
  static ApiClient? _instance;
  static ApiClient get instance => _instance ??= ApiClient._();
  ApiClient._();

  final _client = http.Client();
  bool _isRefreshing = false;

  // ── Headers ─────────────────────────────────────────────────────────

  Map<String, String> get _baseHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Map<String, String> _authHeaders([String? overrideToken]) {
    final token = overrideToken ?? StorageService.instance.accessToken;
    if (token != null && token.isNotEmpty) {
      return {..._baseHeaders, 'Authorization': 'Bearer $token'};
    }
    return _baseHeaders;
  }

  // ── URI builder ──────────────────────────────────────────────────────

  Uri _uri(String path, [Map<String, dynamic>? params]) {
    final uri = Uri.parse('${ApiConfig.apiBase}$path');
    if (params != null && params.isNotEmpty) {
      final cleaned = params.map((k, v) => MapEntry(k, v?.toString() ?? ''))
        ..removeWhere((_, v) => v.isEmpty);
      return uri.replace(queryParameters: cleaned);
    }
    return uri;
  }

  // ── Response parsers ─────────────────────────────────────────────────

  dynamic _parse(http.Response res) {
    late Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Invalid server response', statusCode: res.statusCode);
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return body['data'];
    final msg = body['message'] ?? body['detail'] ?? 'Unknown error';
    throw ApiException(msg.toString(), statusCode: res.statusCode);
  }

  dynamic _parsePaginated(http.Response res) {
    late Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Invalid server response', statusCode: res.statusCode);
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['message'] ?? body['detail'] ?? 'Unknown error';
    throw ApiException(msg.toString(), statusCode: res.statusCode);
  }

  // ── Token refresh ────────────────────────────────────────────────────

  Future<bool> _tryRefresh() async {
    if (_isRefreshing) return false;
    final refreshToken = StorageService.instance.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return false;

    _isRefreshing = true;
    try {
      final res = await _client.post(
        _uri('/auth/refresh'),
        headers: _baseHeaders,
        body: jsonEncode({'refresh_token': refreshToken}),
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>;
        await StorageService.instance.saveTokens(
          accessToken: data['access_token'] as String,
          refreshToken: data['refresh_token'] as String,
        );
        return true;
      }
    } catch (_) {}
    finally {
      _isRefreshing = false;
    }
    return false;
  }

  void _handleSessionExpired() {
    StorageService.instance.clearAll();
    onSessionExpired?.call();
  }

  // ── Request executor with auto-retry on 401 ──────────────────────────

  Future<http.Response> _execute(
    Future<http.Response> Function(Map<String, String> headers) request, {
    bool auth = true,
  }) async {
    final headers = auth ? _authHeaders() : _baseHeaders;
    final res = await request(headers);

    if (res.statusCode == 401 && auth) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        // retry with new token
        return request(_authHeaders());
      } else {
        _handleSessionExpired();
        throw ApiException('Session expired. Please sign in again.', statusCode: 401);
      }
    }
    return res;
  }

  // ── Public HTTP methods ──────────────────────────────────────────────

  Future<dynamic> get(String path,
      {Map<String, dynamic>? params, bool auth = true}) async {
    final res = await _execute(
      (h) => _client.get(_uri(path, params), headers: h),
      auth: auth,
    );
    return _parse(res);
  }

  Future<dynamic> getPaginated(String path,
      {Map<String, dynamic>? params, bool auth = true}) async {
    final res = await _execute(
      (h) => _client.get(_uri(path, params), headers: h),
      auth: auth,
    );
    return _parsePaginated(res);
  }

  Future<dynamic> post(String path,
      {Map<String, dynamic>? body, bool auth = true}) async {
    final res = await _execute(
      (h) => _client.post(_uri(path), headers: h,
          body: body != null ? jsonEncode(body) : null),
      auth: auth,
    );
    return _parse(res);
  }

  Future<dynamic> patch(String path,
      {Map<String, dynamic>? body, bool auth = true}) async {
    final res = await _execute(
      (h) => _client.patch(_uri(path), headers: h,
          body: body != null ? jsonEncode(body) : null),
      auth: auth,
    );
    return _parse(res);
  }

  Future<dynamic> delete(String path, {bool auth = true}) async {
    final res = await _execute(
      (h) => _client.delete(_uri(path), headers: h),
      auth: auth,
    );
    return _parse(res);
  }
}

final api = ApiClient.instance;
