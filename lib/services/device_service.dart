import 'package:users/core/api/api_client.dart';

/// Device-token endpoints for push notifications (FCM).
class DeviceService {
  final ApiClient _api;

  DeviceService(this._api);

  /// Upsert: registering an existing token reassigns it to the current user.
  Future<void> register(String token, String platform) =>
      _api.post('/me/devices', body: {'token': token, 'platform': platform});

  Future<void> unregister(String token) =>
      _api.delete('/me/devices/${Uri.encodeComponent(token)}');
}
