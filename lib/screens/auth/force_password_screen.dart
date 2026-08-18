import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

/// P3-2 (D24): blocking screen when the current password was chosen by an
/// admin. Same code-based flow as everywhere: one tap emails a code to the
/// account, then code page → new password page.
class ForcePasswordScreen extends StatefulWidget {
  const ForcePasswordScreen({super.key});

  @override
  State<ForcePasswordScreen> createState() => _ForcePasswordScreenState();
}

class _ForcePasswordScreenState extends State<ForcePasswordScreen> {
  final _auth = Get.find<AuthService>();
  final AuthController authController = Get.find<AuthController>();
  bool _isLoading = false;

  Future<void> _sendCode() async {
    final l10n = context.l10n;
    final email = authController.user?.email;
    if (email == null) return;
    setState(() => _isLoading = true);
    try {
      await _auth.forgotPassword(email);
      Get.toNamed('/reset-code', arguments: {'email': email});
    } catch (e) {
      showApiError(e, title: l10n.forgotSendFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = authController.user?.email ?? '';
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: context.appColors.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),
                Icon(Icons.key_rounded, size: 64, color: context.appColors.primary),
                const SizedBox(height: 16),
                Text(
                  context.l10n.forceTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.forceSubtitle(email),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.appColors.muted),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendCode,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            context.l10n.forceEmailMeCode,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _isLoading ? null : authController.logout,
                  child: Text(context.l10n.forceLogout),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
