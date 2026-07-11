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

  Future<LoginResult> registerOrganization({
    required String organizationName,
    required String adminFullName,
    required String email,
    required String password,
  }) async {
    final json = await _api.post('/auth/register-organization',
        body: {
          'organizationName': organizationName,
          'adminFullName': adminFullName,
          'email': email,
          'password': password,
        },
        auth: false);
    // Response user object lacks organizationName; it is top-level here.
    final user = User.fromJson({
      ...json['user'] as Map<String, dynamic>,
      'organizationName': json['organization']?['name'] ?? organizationName,
    });
    return LoginResult(
      user: user,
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

  Future<void> forgotPassword(String email) =>
      _api.post('/auth/forgot-password', body: {'email': email}, auth: false);

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      _api.post('/auth/reset-password',
          body: {'token': token, 'newPassword': newPassword}, auth: false);
}
