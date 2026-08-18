import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_client.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/locale_service.dart';
import 'package:users/core/util/theme_service.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';
import 'package:users/widgets/user_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _maxAvatarBytes = 2 * 1024 * 1024;

  Future<void> _changePhoto(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    final file = picked?.files.firstOrNull;
    final bytes = file?.bytes;
    if (file == null || bytes == null) return;
    if (bytes.length > _maxAvatarBytes) {
      showApiError(l10n.profilePhotoTooLarge,
          title: l10n.profilePhotoUpdateFailed);
      return;
    }
    try {
      await Get.find<ApiClient>().uploadFile(
        '/me/avatar',
        method: 'PUT',
        field: 'file',
        filename: file.name,
        bytes: bytes,
      );
      await Get.find<AuthController>().refreshMe();
      showSuccess(l10n.profilePhotoUpdated);
    } catch (e) {
      showApiError(e, title: l10n.profilePhotoUpdateFailed);
    }
  }

  Future<void> _removePhoto(BuildContext context) async {
    final l10n = context.l10n;
    try {
      await Get.find<ApiClient>().delete('/me/avatar');
      await Get.find<AuthController>().refreshMe();
      showSuccess(l10n.profilePhotoRemoved);
    } catch (e) {
      showApiError(e, title: l10n.profilePhotoUpdateFailed);
    }
  }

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
            style: ElevatedButton.styleFrom(backgroundColor: context.appColors.error),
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
              child: Stack(
                children: [
                  UserAvatar(
                    name: user.fullName,
                    avatarUrl: user.avatarUrl,
                    size: 88,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Material(
                      color: context.appColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _changePhoto(context),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(Icons.photo_camera,
                              size: 16,
                              color: Colors.white,
                              semanticLabel: context.l10n.profileChangePhoto),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (user.avatarUrl != null) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => _removePhoto(context),
                  child: Text(context.l10n.profileRemovePhoto),
                ),
              ),
            ],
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
                  color: context.appColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  Labels.role(user.role),
                  style: TextStyle(
                    color: context.appColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Card(
              color: context.appColors.surface,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.email_outlined,
                        color: context.appColors.primary),
                    title: Text(context.l10n.profileEmail),
                    subtitle: Text(user.email),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.business_outlined,
                        color: context.appColors.primary),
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
              color: context.appColors.surface,
              child: Column(
                children: [
                  ListTile(
                    leading:
                        Icon(Icons.lock_outline, color: context.appColors.primary),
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
                    leading: Icon(Icons.language, color: context.appColors.primary),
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
                  Obx(() {
                    // P4-2 (D31): tap cycles system → light → dark. The label
                    // reflects the persisted choice, not the resolved
                    // brightness.
                    final themeService = Get.find<ThemeService>();
                    final mode = themeService.mode.value;
                    final label = switch (mode) {
                      ThemeMode.light => context.l10n.profileThemeLight,
                      ThemeMode.dark => context.l10n.profileThemeDark,
                      ThemeMode.system => context.l10n.profileThemeSystem,
                    };
                    return ListTile(
                      leading: Icon(Icons.dark_mode_outlined,
                          color: context.appColors.primary),
                      title: Text(context.l10n.profileTheme),
                      subtitle: Text(label),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        final next = switch (mode) {
                          ThemeMode.system => ThemeMode.light,
                          ThemeMode.light => ThemeMode.dark,
                          ThemeMode.dark => ThemeMode.system,
                        };
                        themeService.setThemeMode(next);
                      },
                    );
                  }),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.logout, color: context.appColors.error),
                    title: Text(
                      context.l10n.profileLogout,
                      style: TextStyle(color: context.appColors.error),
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
