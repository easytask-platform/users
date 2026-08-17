import 'dart:async';

import 'package:get/get.dart';

import 'package:users/core/api/api_client.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/push/push_service.dart';
import 'package:users/models/user.dart';
import 'package:users/services/auth_service.dart';

/// Holds the authenticated session. All HTTP goes through [AuthService];
/// this controller only manages state and token persistence.
class AuthController extends GetxController {
  final AuthService _auth;
  final ApiClient _api;
  final PushService _push;

  AuthController(this._auth, this._api, this._push);

  final Rxn<User> currentUser = Rxn<User>();

  User? get user => currentUser.value;
  bool get isLoggedIn => user != null;
  String get role => user?.role ?? '';
  Set<String> get permissions => user?.permissions ?? const {};

  /// Permission-based capability check (Phase 2). Screens gate UI on this
  /// instead of role names, so custom roles work automatically.
  bool can(String permissionCode) => permissions.contains(permissionCode);

  @override
  void onInit() {
    super.onInit();
    _api.onSessionExpired = () {
      currentUser.value = null;
      Get.offAllNamed('/login');
    };
  }

  /// Called on app start when a stored token exists. Returns true when the
  /// session is valid (possibly after a token refresh inside ApiClient).
  Future<bool> bootstrap() async {
    final access = await _api.tokens.readAccessToken();
    final refresh = await _api.tokens.readRefreshToken();
    if ((access == null || access.isEmpty) &&
        (refresh == null || refresh.isEmpty)) {
      return false;
    }
    try {
      currentUser.value = await _auth.me();
      unawaited(_push.onLoggedIn());
      return true;
    } on ApiException catch (e) {
      // A network blip must NOT look like a logout: keep the tokens and let
      // the caller offer a retry. Only a real auth failure clears the session.
      if (e.status == 0) rethrow;
      await _api.tokens.clear();
      return false;
    }
  }

  Future<void> login(String email, String password) async {
    final result = await _auth.login(email, password);
    await _api.tokens.save(
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
    );
    currentUser.value = result.user;
    unawaited(_push.onLoggedIn());
  }

  /// Where to land after a successful login/bootstrap: admin-set passwords
  /// (P3-2/D24) force the change screen before anything else.
  String get postAuthRoute =>
      (user?.mustChangePassword ?? false) ? '/force-password' : '/home';

  /// Forced first-login change: replaces the admin-set password, then logs
  /// back in (the change revokes every session) so the flag clears.
  Future<void> completeForcedChange({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = user?.email;
    await _auth.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    await login(email!, newPassword);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _auth.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

  /// Unregisters the push device, revokes the refresh token server-side,
  /// then clears local state.
  Future<void> logout() async {
    // Needs the still-valid access token, so it runs before anything clears.
    await _push.onLoggingOut();
    final refresh = await _api.tokens.readRefreshToken();
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _auth.logout(refresh);
      } catch (_) {
        // Local logout proceeds even if revocation fails (e.g. offline).
      }
    }
    await _api.tokens.clear();
    currentUser.value = null;
    Get.offAllNamed('/login');
  }
}
