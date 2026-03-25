class ApiConstants {
  // Replace with your actual FastAPI backend URL
  // For Android emulator pointing to localhost: 10.0.2.2
  // For iOS simulator: 127.0.0.1 or localhost
  // For physical device: use your machine's local IP address (e.g., 192.168.1.x)
  static const String baseUrl = 'https://shoesphererailway-production.up.railway.app/api/v1';

  // Auth Endpoints
  static const String signup = '$baseUrl/auth/signup';
  static const String login = '$baseUrl/auth/login';
  static const String me = '$baseUrl/auth/me';
  static const String verifyEmail = '$baseUrl/auth/verify';
  static const String refreshToken = '$baseUrl/auth/refresh_token';
  static const String logout = '$baseUrl/auth/logout';
  static const String passwordResetRequest = '$baseUrl/auth/password-reset-request';
  static const String passwordResetConfirm = '$baseUrl/auth/password-reset-confirm';

  // Shoes Endpoints
  static const String shoes = '$baseUrl/shoes/';

  // Reviews Endpoints
  static const String reviews = '$baseUrl/reviews/';
}
