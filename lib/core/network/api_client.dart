import 'dart:convert';
import 'package:http/http.dart' as http;
import '../storage/secure_storage_service.dart';
import 'api_constants.dart';

class ApiClient {
  final SecureStorageService _storageService = SecureStorageService();
  final http.Client _client = http.Client();

  /// Builds headers using the access token by default.
  Future<Map<String, String>> _getHeaders({String? tokenOverride}) async {
    final token = tokenOverride ?? await _storageService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Attempts to refresh the access token using the stored refresh token.
  /// Returns `true` if the refresh succeeded and a new access token was saved.
  Future<bool> _tryRefreshToken() async {
    final refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      // The refresh endpoint uses RefreshTokenBearer, so we pass the
      // refresh token in the Authorization header instead of the access token.
      final headers = await _getHeaders(tokenOverride: refreshToken);
      final response = await _client.get(
        Uri.parse(ApiConstants.refreshToken),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey('access_token')) {
          await _storageService.saveToken(data['access_token']);
          return true;
        }
      }
    } catch (_) {
      // Refresh failed silently; caller will handle the 401.
    }
    return false;
  }

  // ─────────────────────────────────── HTTP verbs ───────────────────────────

  Future<http.Response> get(String url) async {
    final headers = await _getHeaders();
    var response = await _client.get(Uri.parse(url), headers: headers);

    // Auto-retry once after refreshing the token on 401
    if (response.statusCode == 401) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final newHeaders = await _getHeaders();
        response = await _client.get(Uri.parse(url), headers: newHeaders);
      }
    }
    return response;
  }

  Future<http.Response> post(String url, {Map<String, dynamic>? body}) async {
    final headers = await _getHeaders();
    var response = await _client.post(
      Uri.parse(url),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode == 401) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final newHeaders = await _getHeaders();
        response = await _client.post(
          Uri.parse(url),
          headers: newHeaders,
          body: body != null ? jsonEncode(body) : null,
        );
      }
    }
    return response;
  }

  Future<http.Response> patch(String url, {Map<String, dynamic>? body}) async {
    final headers = await _getHeaders();
    var response = await _client.patch(
      Uri.parse(url),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode == 401) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final newHeaders = await _getHeaders();
        response = await _client.patch(
          Uri.parse(url),
          headers: newHeaders,
          body: body != null ? jsonEncode(body) : null,
        );
      }
    }
    return response;
  }

  Future<http.Response> delete(String url) async {
    final headers = await _getHeaders();
    var response = await _client.delete(Uri.parse(url), headers: headers);

    if (response.statusCode == 401) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final newHeaders = await _getHeaders();
        response = await _client.delete(Uri.parse(url), headers: newHeaders);
      }
    }
    return response;
  }

  void close() {
    _client.close();
  }
}
