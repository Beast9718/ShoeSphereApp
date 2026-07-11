import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  Future<void> checkAuthStatus() async {
    final token = await _storageService.getToken();
    _isAuthenticated = token != null;
    notifyListeners();
  }

  /// Attempt to silently refresh tokens and validate the session.
  /// Returns `true` if the user is still authenticated.
  Future<bool> tryAutoLogin() async {
    final accessToken = await _storageService.getToken();
    if (accessToken == null) {
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }

    // Try calling /auth/me with the current access token to validate it
    try {
      final response = await _apiClient.get(ApiConstants.me);

      if (response.statusCode == 200) {
        _isAuthenticated = true;
        notifyListeners();
        return true;
      } else {
        // Token was invalid and refresh also failed (ApiClient already tried)
        await _storageService.deleteAll();
        _isAuthenticated = false;
        notifyListeners();
        return false;
      }
    } catch (_) {
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  /// Explicitly request a token refresh. Normally handled automatically
  /// by ApiClient, but exposed here for manual use if needed.
  Future<bool> refreshToken() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null) {
      _errorMessage = 'No refresh token available. Please log in again.';
      _isAuthenticated = false;
      _isLoading = false;
      notifyListeners();
      return false;
    }

    try {
      final response = await _apiClient.get(ApiConstants.refreshToken);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data.containsKey('access_token')) {
        await _storageService.saveToken(data['access_token']);
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Session expired. Please log in again.';
        await _storageService.deleteAll();
        _isAuthenticated = false;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Token refresh failed.\nDetails: $e';
      _isAuthenticated = false;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      // Attempt to revoke token on the server
      await _apiClient.get(ApiConstants.logout);
    } catch (_) {
      // Even if the server call fails, clear local tokens
    }
    await _storageService.deleteAll();
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.post(
        ApiConstants.login,
        body: {
          'email': email,
          'password': password,
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data.containsKey('access_token')) {
          await _storageService.saveToken(data['access_token']);
          if (data.containsKey('refresh_token')) {
            await _storageService.saveRefreshToken(data['refresh_token']);
          }
          _isAuthenticated = true;
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = 'Invalid response format from server.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        try {
          if (data['detail'] is String) {
            _errorMessage = data['detail'];
          } else if (data['detail'] is List) {
            _errorMessage = data['detail'][0]['msg'];
          } else {
            _errorMessage = data['message'] ?? 'Login failed. Please try again.';
          }
        } catch (_) {
          _errorMessage = 'Login failed with status: ${response.statusCode}';
        }
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error during login.\nDetails: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signup(String firstName, String lastName, String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.post(
        ApiConstants.signup,
        body: {
          'first_name': firstName,
          'last_name': lastName,
          'username': username,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _isLoading = false;
        notifyListeners();
        return true; // Signup successful
      } else {
        // Try parsing error message from FastAPI default format
        try {
          final data = jsonDecode(response.body);
          if (data['detail'] is String) {
            _errorMessage = data['detail'];
          } else if (data['detail'] is List) {
            _errorMessage = data['detail'][0]['msg']; // Pydantic validation error
          } else {
            _errorMessage = 'Signup failed. Please try again.';
          }
        } catch (_) {
          _errorMessage = 'Signup failed with status: ${response.statusCode}';
        }
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error. Please try again.\nDetails: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyEmail(String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.get('${ApiConstants.verifyEmail}/$token');

      if (response.statusCode == 200 || response.statusCode == 201) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        try {
          final data = jsonDecode(response.body);
          _errorMessage = data['detail'] ?? 'Verification failed.';
        } catch (_) {
          _errorMessage = 'Verification failed with status: ${response.statusCode}';
        }
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error during verification.\nDetails: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Request a password reset email.
  /// POST /api/v1/auth/password-reset-request  body: {email}
  Future<bool> requestPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.post(
        ApiConstants.passwordResetRequest,
        body: {'email': email},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        try {
          final data = jsonDecode(response.body);
          if (data['detail'] is String) {
            _errorMessage = data['detail'];
          } else {
            _errorMessage = data['message'] ?? 'Failed to send reset link.';
          }
        } catch (_) {
          _errorMessage = 'Failed with status: ${response.statusCode}';
        }
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error.\nDetails: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Confirm password reset with a token and new password.
  /// POST /api/v1/auth/password-reset-confirm/{token}  body: {new_password, confirm_new_password}
  Future<bool> confirmPasswordReset(String token, String newPassword, String confirmNewPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.post(
        '${ApiConstants.passwordResetConfirm}/$token',
        body: {
          'new_password': newPassword,
          'confirm_new_password': confirmNewPassword,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        try {
          final data = jsonDecode(response.body);
          if (data['detail'] is String) {
            _errorMessage = data['detail'];
          } else if (data['detail'] is List) {
            _errorMessage = data['detail'][0]['msg'];
          } else {
            _errorMessage = data['message'] ?? 'Password reset failed.';
          }
        } catch (_) {
          _errorMessage = 'Reset failed with status: ${response.statusCode}';
        }
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error.\nDetails: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchCurrentUser() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.get(ApiConstants.me);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _currentUser = UserModel.fromJson(data);
      } else {
        _errorMessage = 'Failed to load user profile: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Network error fetching user profile: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
