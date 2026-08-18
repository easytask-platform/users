import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/notifications_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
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
    final l10n = context.l10n;
    final hasTask = n.relatedTaskId != null && n.relatedTaskId!.isNotEmpty;
    try {
      await _controller.markRead(n);
    } catch (e) {
      // If there's a task to open, we still navigate; only surface the
      // mark-read failure when it's the sole action the tap performs.
      if (!hasTask) showApiError(e, title: l10n.notifMarkReadFailed);
    }
    if (hasTask) {
      Get.toNamed('/task-details', arguments: {'taskId': n.relatedTaskId});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Obx(() {
          final unread = _controller.unreadCount.value;
          return Text(unread > 0
              ? context.l10n.notifTitleCount(unread)
              : context.l10n.navNotifications);
        }),
        automaticallyImplyLeading: widget.standalone,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: context.l10n.notifFilterTooltip,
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
            itemBuilder: (context) => [
              PopupMenuItem(
                  value: 'all', child: Text(context.l10n.commonAll)),
              PopupMenuItem(
                  value: 'unread', child: Text(context.l10n.homeStatUnread)),
              PopupMenuItem(
                  value: 'read', child: Text(context.l10n.notifFilterRead)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: context.l10n.notifMarkAllTooltip,
            onPressed: () async {
              final l10n = context.l10n;
              try {
                await _controller.markAllRead();
                showSuccess(l10n.notifMarkAllDone);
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
          return EmptyState(
            icon: Icons.notifications_none,
            message: context.l10n.notifEmpty,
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
                      ? context.appColors.surface
                      : context.appColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: n.read
                      ? null
                      : Border.all(
                          color: context.appColors.primary.withValues(alpha: 0.25)),
                ),
                child: ListTile(
                  onTap: () => _open(n),
                  leading: Icon(
                    n.read
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                    color: n.read ? context.appColors.faint : context.appColors.primary,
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
                            fontSize: 11, color: context.appColors.faint),
                      ),
                    ],
                  ),
                  trailing: !n.read
                      ? IconButton(
                          icon: const Icon(Icons.check, size: 18),
                          tooltip: context.l10n.notifMarkReadTooltip,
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
