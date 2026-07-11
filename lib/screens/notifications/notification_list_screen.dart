import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/notifications_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/notification.dart' as model;
import 'package:users/widgets/states.dart';

class NotificationListScreen extends StatefulWidget {
  /// True when pushed as a route rather than hosted as the shell tab.
  final bool standalone;

  const NotificationListScreen({super.key, this.standalone = false});

  @override
  State<NotificationListScreen> createState() =>
      _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  final _controller = Get.find<NotificationsController>();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >
          _scrollController.position.maxScrollExtent - 300) {
        _controller.loadMore();
      }
    });
    _controller.load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _open(model.Notification n) async {
    final hasTask = n.relatedTaskId != null && n.relatedTaskId!.isNotEmpty;
    try {
      await _controller.markRead(n);
    } catch (e) {
      // If there's a task to open, we still navigate; only surface the
      // mark-read failure when it's the sole action the tap performs.
      if (!hasTask) showApiError(e, title: 'Could not mark as read');
    }
    if (hasTask) {
      Get.toNamed('/task-details', arguments: {'taskId': n.relatedTaskId});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Obx(() {
          final unread = _controller.unreadCount.value;
          return Text(
              unread > 0 ? 'Notifications ($unread)' : 'Notifications');
        }),
        automaticallyImplyLeading: widget.standalone,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter',
            initialValue: switch (_controller.readFilter) {
              null => 'all',
              false => 'unread',
              true => 'read',
            },
            onSelected: (value) => _controller.load(
              read: switch (value) {
                'unread' => false,
                'read' => true,
                _ => null,
              },
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'all', child: Text('All')),
              PopupMenuItem(value: 'unread', child: Text('Unread')),
              PopupMenuItem(value: 'read', child: Text('Read')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: () async {
              try {
                await _controller.markAllRead();
                showSuccess('All notifications marked as read.');
              } catch (e) {
                showApiError(e);
              }
            },
          ),
        ],
      ),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final error = _controller.error.value;
        if (error != null) {
          return ErrorState(error: error, onRetry: () => _controller.load());
        }
        final items = _controller.items;
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.notifications_none,
            message: 'Nothing here — you are all caught up!',
          );
        }
        return RefreshIndicator(
          onRefresh: () =>
              _controller.load(read: _controller.readFilter),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(12),
            itemCount:
                items.length + (_controller.isLoadingMore.value ? 1 : 0),
            itemBuilder: (context, i) {
              if (i >= items.length) return const PaginationLoader();
              final n = items[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: n.read
                      ? Colors.white
                      : AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: n.read
                      ? null
                      : Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25)),
                ),
                child: ListTile(
                  onTap: () => _open(n),
                  leading: Icon(
                    n.read
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                    color: n.read ? Colors.grey.shade500 : AppColors.primary,
                  ),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: n.read ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.message, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 3),
                      Text(
                        Labels.dateTime(n.createdAt),
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                  trailing: !n.read
                      ? IconButton(
                          icon: const Icon(Icons.check, size: 18),
                          tooltip: 'Mark as read',
                          onPressed: () async {
                            try {
                              await _controller.markRead(n);
                            } catch (e) {
                              showApiError(e);
                            }
                          },
                        )
                      : null,
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
