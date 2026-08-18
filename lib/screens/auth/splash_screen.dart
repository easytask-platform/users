import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/push/push_messages.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';

/// Bootstraps the session: validates any stored token via GET /me and routes
/// to /home or /login. A server-unreachable blip offers a retry instead of
/// silently dumping a returning user at the login screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _unreachable = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() => _unreachable = false);
    try {
      final loggedIn = await Get.find<AuthController>().bootstrap();
      Get.offAllNamed(
          loggedIn ? Get.find<AuthController>().postAuthRoute : '/login');
      // App opened by tapping a push notification: go to the task.
      final taskId = PushMessages.takePendingTaskId();
      if (loggedIn && taskId != null) {
        Get.toNamed('/task-details', arguments: {'taskId': taskId});
      }
    } catch (_) {
      // Network error with a stored session — keep the session, offer retry.
      if (mounted) setState(() => _unreachable = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/Asset 3easytask.png',
              height: 132,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.check_circle_outline_rounded,
                size: 92,
                color: context.appColors.primary,
              ),
            ),
            const SizedBox(height: 36),
            if (_unreachable) ...[
              Icon(Icons.wifi_off_rounded,
                  color: context.appColors.muted, size: 26),
              const SizedBox(height: 12),
              Text(
                context.l10n.splashUnreachable,
                style: TextStyle(
                  color: context.appColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.splashCheckConnection,
                style: TextStyle(color: context.appColors.muted, fontSize: 13.5),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _bootstrap,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(context.l10n.splashRetry),
              ),
            ] else
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
          ],
        ),
      ),
    );
  }
}
