import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

/// P3-2 (D24): blocking screen when the current password is a temporary one —
/// an emailed invitation password or one an admin set. The user chooses their
/// own password right here: no code and no re-entering the temporary one
/// (signing in already proved it). Clearing mustChangePassword (via refreshMe)
/// lets routing move on to the app.
class ForcePasswordScreen extends StatefulWidget {
  const ForcePasswordScreen({super.key});

  @override
  State<ForcePasswordScreen> createState() => _ForcePasswordScreenState();
}

class _ForcePasswordScreenState extends State<ForcePasswordScreen> {
  final _auth = Get.find<AuthService>();
  final AuthController authController = Get.find<AuthController>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscure = true;
  Map<String, String> _serverErrors = {};

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _auth.setFirstLoginPassword(_passwordController.text);
      // Flag cleared server-side; refresh it locally and move into the app.
      await authController.refreshMe();
      Get.offAllNamed('/home');
      showSuccess(l10n.newPasswordDone);
    } on ApiException catch (e) {
      if (e.isValidation) {
        setState(() => _serverErrors = e.fields);
        _formKey.currentState!.validate();
      } else {
        showApiError(e, title: l10n.newPasswordFailed);
      }
    } catch (e) {
      showApiError(e, title: l10n.newPasswordFailed);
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
            child: Form(
              key: _formKey,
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
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    validator: (v) {
                      final server = fieldError(_serverErrors, 'newPassword');
                      if (server != null) return server;
                      if (v == null || v.isEmpty) return context.l10n.newPasswordEnter;
                      if (v.length < 8) return context.l10n.newPasswordMinLength;
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: context.l10n.newPasswordHint,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off,
                          color: context.appColors.muted,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _confirmController,
                    obscureText: _obscure,
                    validator: (v) => v != _passwordController.text
                        ? context.l10n.newPasswordMismatch
                        : null,
                    decoration:
                        InputDecoration(hintText: context.l10n.newPasswordConfirmHint),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              context.l10n.newPasswordButton,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w600),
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
      ),
    );
  }
}
