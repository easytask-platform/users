import 'package:users/core/api/api_client.dart';
import 'package:users/models/user.dart';

class LoginResult {
  final User user;
  final String accessToken;
  final String refreshToken;

  LoginResult({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });
}

class AuthService {
  final ApiClient _api;

  AuthService(this._api);

  Future<LoginResult> login(String email, String password) async {
    final json = await _api.post('/auth/login',
        body: {'email': email, 'password': password}, auth: false);
    return LoginResult(
      user: User.fromJson(json['user']),
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
    );
  }

  Future<User> me() async => User.fromJson(await _api.get('/me'));

  Future<void> logout(String refreshToken) =>
      _api.post('/auth/logout', body: {'refreshToken': refreshToken});

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _api.patch('/me/password', body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });

  /// First-login password set for a user still on a temporary password.
  /// Authenticated; no current password needed (login already proved it).
  Future<void> setFirstLoginPassword(String newPassword) =>
      _api.post('/auth/first-login-password', body: {'newPassword': newPassword});

  Future<void> forgotPassword(String email) =>
      _api.post('/auth/forgot-password', body: {'email': email}, auth: false);

  /// Validates a code without consuming it — backs the standalone code page.
  Future<void> verifyResetCode(String token) =>
      _api.post('/auth/verify-reset-code', body: {'token': token}, auth: false);

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      _api.post('/auth/reset-password',
          body: {'token': token, 'newPassword': newPassword}, auth: false);
}
