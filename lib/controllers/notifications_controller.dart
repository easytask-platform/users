import 'package:get/get.dart';

import 'package:users/core/api/page_response.dart';
import 'package:users/models/notification.dart' as model;
import 'package:users/services/notification_service.dart';

/// Unread badge + notification list state, shared by the nav bar badge and
/// the notification list screen.
class NotificationsController extends GetxController {
  final NotificationService _service;

  NotificationsController(this._service);

  final RxInt unreadCount = 0.obs;
  final RxList<model.Notification> items = <model.Notification>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString error = RxnString();

  int _page = 0;
  bool _hasMore = true;
  bool? _readFilter;

  bool get hasMore => _hasMore;
  bool? get readFilter => _readFilter;

  Future<void> refreshUnreadCount() async {
    try {
      unreadCount.value = await _service.unreadCount();
    } catch (_) {
      // Badge staleness is acceptable; never surface an error for it.
    }
  }

  Future<void> load({bool? read}) async {
    _readFilter = read;
    _page = 0;
    _hasMore = true;
    isLoading.value = true;
    error.value = null;
    try {
      final page = await _service.list(read: read, page: 0);
      items.assignAll(page.items);
      _hasMore = page.hasMore;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
    refreshUnreadCount();
  }

  Future<void> loadMore() async {
    if (!_hasMore || isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      final PageResponse<model.Notification> page =
          await _service.list(read: _readFilter, page: _page + 1);
      _page += 1;
      items.addAll(page.items);
      _hasMore = page.hasMore;
    } catch (_) {
      // Keep what we have; the pagination loader simply stops.
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> markRead(model.Notification n) async {
    if (n.read) return;
    await _service.markRead(n.id);
    final index = items.indexWhere((e) => e.id == n.id);
    if (index >= 0) {
      items[index] = model.Notification(
        id: n.id,
        title: n.title,
        message: n.message,
        relatedTaskId: n.relatedTaskId,
        read: true,
        createdAt: n.createdAt,
      );
    }
    if (unreadCount.value > 0) unreadCount.value -= 1;
  }

  Future<void> markAllRead() async {
    await _service.markAllRead();
    items.assignAll([
      for (final n in items)
        model.Notification(
          id: n.id,
          title: n.title,
          message: n.message,
          relatedTaskId: n.relatedTaskId,
          read: true,
          createdAt: n.createdAt,
        )
    ]);
    unreadCount.value = 0;
  }
}
