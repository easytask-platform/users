import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/util/permissions.dart';
import 'package:users/controllers/auth_controller.dart';
import 'package:users/controllers/notifications_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/theme/dimens.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/task.dart';
import 'package:users/services/dashboard_service.dart';
import 'package:users/services/task_service.dart';
import 'package:users/widgets/eyebrow.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/task_card.dart';

/// Home tab. Employee stat cards are computed from GET /tasks queries
/// (there is no employee dashboard endpoint); manager cards come from
/// GET /dashboard/manager.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = Get.find<AuthController>();
  final _tasks = Get.find<TaskService>();
  final _dashboard = Get.find<DashboardService>();
  final _notifications = Get.find<NotificationsController>();

  bool _loading = true;
  Object? _error;

  int _assignedCount = 0;
  int _overdueCount = 0;
  int _inReviewCount = 0;
  ManagerDashboard? _managerStats;
  List<Task> _upcoming = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final me = _auth.user!.id;

      // size=1 requests exist only for their totalItems value.
      final results = await Future.wait([
        _tasks.list(filters: TaskFilters(assigneeId: me), size: 1),
        _tasks.list(filters: TaskFilters(assigneeId: me, overdue: true), size: 1),
        _tasks.list(
            filters: TaskFilters(assigneeId: me, status: 'IN_REVIEW'), size: 1),
        _tasks.list(
            filters: TaskFilters(assigneeId: me, sort: 'dueDate,asc'), size: 5),
      ]);
      _assignedCount = results[0].totalItems;
      _overdueCount = results[1].totalItems;
      _inReviewCount = results[2].totalItems;
      _upcoming = results[3].items;

      _managerStats =
          _auth.can(Permissions.dashboardManager) ? await _dashboard.manager() : null;

      _notifications.refreshUnreadCount();
      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ErrorState(error: _error!, onRetry: _load)
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _header(),
                        const SizedBox(height: 20),
                        Obx(() => _statGrid(
                            unread: _notifications.unreadCount.value)),
                        if (_managerStats != null) ...[
                          const SizedBox(height: 12),
                          _managerRow(_managerStats!),
                        ],
                        const SizedBox(height: 24),
                        _sectionTitle(context.l10n.homeQuickLinks),
                        const SizedBox(height: 8),
                        _quickLinks(),
                        const SizedBox(height: 24),
                        _sectionTitle(context.l10n.homeUpcomingTasks),
                        const SizedBox(height: 8),
                        if (_upcoming.isEmpty)
                          EmptyState(
                            icon: Icons.task_alt,
                            message: context.l10n.homeNoTasks,
                          )
                        else
                          ..._upcoming.map((t) => TaskCard(
                                task: t,
                                onChanged: _load,
                              )),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
      ),
    );
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return context.l10n.homeGreetingMorning;
    if (h < 17) return context.l10n.homeGreetingAfternoon;
    return context.l10n.homeGreetingEvening;
  }

  Widget _header() {
    final user = _auth.user!;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting,
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(
                user.fullName.split(' ').first,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.indigoSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  Labels.role(user.role),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Text(
            user.fullName.isEmpty ? '?' : user.fullName[0].toUpperCase(),
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 2),
        child: Eyebrow(title),
      );

  Widget _statGrid({required int unread}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _statCard(context.l10n.homeStatAssigned, '$_assignedCount',
            Icons.assignment_outlined, AppColors.primary,
            onTap: () => Get.toNamed('/tasks', arguments: {'mine': true})),
        const SizedBox(width: 10),
        _statCard(context.l10n.homeStatOverdue, '$_overdueCount',
            Icons.warning_amber_rounded, AppColors.error,
            onTap: () => Get.toNamed('/tasks',
                arguments: {'mine': true, 'overdue': true})),
        const SizedBox(width: 10),
        _statCard(context.l10n.statusInReview, '$_inReviewCount',
            Icons.rate_review_outlined, AppColors.statusInReview,
            onTap: () => Get.toNamed('/tasks',
                arguments: {'mine': true, 'status': 'IN_REVIEW'})),
        const SizedBox(width: 10),
        _statCard(context.l10n.homeStatUnread, '$unread',
            Icons.notifications_active_outlined, AppColors.secondary,
            onTap: () => Get.toNamed('/notifications')),
      ],
    );
  }

  Widget _managerRow(ManagerDashboard stats) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _statCard(context.l10n.homeStatManaged, '${stats.managedTaskCount}',
            Icons.folder_special_outlined, AppColors.primaryDark),
        const SizedBox(width: 10),
        _statCard(context.l10n.homeStatToReview, '${stats.tasksAwaitingReview}',
            Icons.pending_actions_outlined, AppColors.statusInReview,
            onTap: () => Get.toNamed('/review-queue')),
        const SizedBox(width: 10),
        _statCard(context.l10n.homeStatTeamOverdue, '${stats.overdueTaskCount}',
            Icons.hourglass_bottom_rounded, AppColors.error),
        const SizedBox(width: 10),
        _statCard(context.l10n.homeStatMyTeam, '', Icons.groups_outlined,
            AppColors.secondary,
            onTap: () => Get.toNamed('/team')),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color,
      {VoidCallback? onTap}) {
    final card = Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Dimens.radiusMd),
        border: Dimens.hairline,
        boxShadow: Dimens.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value.isEmpty ? '›' : value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
    return Expanded(
      child: onTap == null
          ? card
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(Dimens.radiusMd),
                child: card,
              ),
            ),
    );
  }

  Widget _quickLinks() {
    Widget link(String label, IconData icon, String route,
        {dynamic arguments}) {
      return Expanded(
        child: InkWell(
          onTap: () => Get.toNamed(route, arguments: arguments),
          borderRadius: BorderRadius.circular(Dimens.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(Dimens.radiusMd),
              border: Dimens.hairline,
            ),
            child: Column(
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(height: 7),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.inkSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        link(context.l10n.navProjects, Icons.folder_outlined, '/projects-all'),
        const SizedBox(width: 10),
        link(context.l10n.navTasks, Icons.check_circle_outline, '/tasks'),
        const SizedBox(width: 10),
        link(context.l10n.homeLinkCalendar, Icons.calendar_month_outlined,
            '/tasks',
            arguments: {'view': 'calendar'}),
        const SizedBox(width: 10),
        link(context.l10n.homeLinkAlerts, Icons.notifications_outlined,
            '/notifications'),
      ],
    );
  }
}
