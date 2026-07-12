import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:users/services/device_service.dart';

/// FCM token lifecycle. Best-effort by design: push failures must never break
/// login, bootstrap, or logout — every entry point catches and logs instead.
///
/// - after login/bootstrap: request permission, fetch the token, register it
/// - on token rotation: re-register (only while logged in)
/// - on logout: unregister server-side and delete the local token, so the
///   next login on this phone starts from a fresh token
class PushService {
  final DeviceService _devices;

  StreamSubscription<String>? _tokenSubscription;
  bool _loggedIn = false;

  PushService(this._devices);

  /// Push is Android-only for now (no iOS setup; web unsupported).
  bool get _supported => !kIsWeb && Platform.isAndroid;

  Future<void> onLoggedIn() async {
    if (!_supported) return;
    _loggedIn = true;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('Push: notification permission denied');
        return;
      }
      final token = await messaging.getToken();
      if (token != null) await _devices.register(token, 'ANDROID');
      _tokenSubscription ??=
          messaging.onTokenRefresh.listen(_onTokenRefresh, onError: (_) {});
    } catch (e) {
      debugPrint('Push: registration failed: $e');
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    if (!_loggedIn) return;
    try {
      await _devices.register(token, 'ANDROID');
    } catch (e) {
      debugPrint('Push: token refresh registration failed: $e');
    }
  }

  /// Must run while the session is still authenticated (before tokens clear).
  Future<void> onLoggingOut() async {
    if (!_supported) return;
    _loggedIn = false;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _devices.unregister(token);
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('Push: unregister failed: $e');
    }
  }
}
