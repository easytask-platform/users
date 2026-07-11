import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/notifications_controller.dart';
import 'package:users/screens/home/home_screen.dart';
import 'package:users/screens/notifications/notification_list_screen.dart';
import 'package:users/screens/profile/profile_screen.dart';
import 'package:users/screens/projects/projects_list_screen.dart';
import 'package:users/screens/tasks/tasks_browse_screen.dart';

/// Root scaffold after login: bottom navigation across the five main tabs.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final _notifications = Get.find<NotificationsController>();

  @override
  void initState() {
    super.initState();
    _notifications.refreshUnreadCount();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          ProjectsListScreen(),
          TasksBrowseScreen(),
          NotificationListScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Obx(() {
        final unread = _notifications.unreadCount.value;
        return NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) {
            setState(() => _index = i);
            if (i == 3) _notifications.load(read: _notifications.readFilter);
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.folder_outlined),
              selectedIcon: Icon(Icons.folder),
              label: 'Projects',
            ),
            const NavigationDestination(
              icon: Icon(Icons.check_circle_outline),
              selectedIcon: Icon(Icons.check_circle),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.notifications_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.notifications),
              ),
              label: 'Alerts',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        );
      }),
    );
  }
}
