import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final auth = Get.find<AuthController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await auth.logout();
      } catch (e) {
        showApiError(e, title: 'Logout failed');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Obx(() {
        final user = auth.user;
        if (user == null) return const SizedBox.shrink();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  user.fullName.isEmpty
                      ? '?'
                      : user.fullName
                          .trim()
                          .split(RegExp(r'\s+'))
                          .map((w) => w[0])
                          .take(2)
                          .join()
                          .toUpperCase(),
                  style: const TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                user.fullName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  Labels.role(user.role),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Card(
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email_outlined,
                        color: AppColors.primary),
                    title: const Text('Email'),
                    subtitle: Text(user.email),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.business_outlined,
                        color: AppColors.primary),
                    title: const Text('Organization'),
                    subtitle: Text(user.organizationName.isEmpty
                        ? '—'
                        : user.organizationName),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    leading:
                        const Icon(Icons.lock_outline, color: AppColors.primary),
                    title: const Text('Change Password'),
                    subtitle: const Text('We\'ll email a code to your address'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      // Code-based change (P3 UX): the account is known, so
                      // the code goes straight to its email — nothing to type.
                      final email = auth.user?.email;
                      if (email == null) return;
                      try {
                        await Get.find<AuthService>().forgotPassword(email);
                        showSuccess('Code sent to $email');
                        Get.toNamed('/reset-code',
                            arguments: {'email': email});
                      } catch (e) {
                        showApiError(e, title: 'Could not send the code');
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: const Text(
                      'Logout',
                      style: TextStyle(color: AppColors.error),
                    ),
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
