import 'package:users/core/api/api_client.dart';
import 'package:users/core/api/page_response.dart';
import 'package:users/models/notification.dart';

class NotificationService {
  final ApiClient _api;

  NotificationService(this._api);

  Future<PageResponse<Notification>> list({
    bool? read,
    int page = 0,
    int size = 20,
  }) async {
    final json = await _api.get('/notifications', query: {
      if (read != null) 'read': '$read',
      'page': '$page',
      'size': '$size',
      'sort': 'createdAt,desc',
    });
    return PageResponse.fromJson(json, Notification.fromJson);
  }

  Future<int> unreadCount() async {
    final json = await _api.get('/notifications/unread-count');
    return ((json['count'] ?? 0) as num).toInt();
  }

  Future<void> markRead(String notificationId) =>
      _api.patch('/notifications/$notificationId/read');

  Future<void> markAllRead() => _api.patch('/notifications/read-all');
}
