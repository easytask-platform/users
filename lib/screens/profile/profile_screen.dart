import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/locale_service.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = context.l10n;
    final auth = Get.find<AuthController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profileLogoutConfirmTitle),
        content: Text(l10n.profileLogoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.profileLogout),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await auth.logout();
      } catch (e) {
        showApiError(e, title: l10n.profileLogoutFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileTitle)),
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
                    title: Text(context.l10n.profileEmail),
                    subtitle: Text(user.email),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.business_outlined,
                        color: AppColors.primary),
                    title: Text(context.l10n.profileOrganization),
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
                    title: Text(context.l10n.profileChangePassword),
                    subtitle: Text(context.l10n.profileChangePasswordHint),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      // Code-based change (P3 UX): the account is known, so
                      // the code goes straight to its email — nothing to type.
                      final l10n = context.l10n;
                      final email = auth.user?.email;
                      if (email == null) return;
                      try {
                        await Get.find<AuthService>().forgotPassword(email);
                        showSuccess(l10n.profileCodeSent(email));
                        Get.toNamed('/reset-code',
                            arguments: {'email': email});
                      } catch (e) {
                        showApiError(e, title: l10n.profileCodeSendFailed);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language, color: AppColors.primary),
                    title: Text(context.l10n.profileLanguage),
                    subtitle: Text(
                        Get.locale?.languageCode == 'ar'
                            ? context.l10n.profileLanguageArabic
                            : context.l10n.profileLanguageEnglish),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // P3-7 (D28): flip en↔ar; RTL mirroring is automatic.
                      final next = Get.locale?.languageCode == 'ar'
                          ? const Locale('en')
                          : const Locale('ar');
                      Get.find<LocaleService>().setLocale(next);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: Text(
                      context.l10n.profileLogout,
                      style: const TextStyle(color: AppColors.error),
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
