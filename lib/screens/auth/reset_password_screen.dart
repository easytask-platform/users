import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

/// Step 3 of the code-based flow: only the new password — the code was
/// verified on the previous page.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _auth = Get.find<AuthService>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late final String _code = (Get.arguments as Map?)?['code'] as String? ?? '';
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
      await _auth.resetPassword(
        token: _code,
        newPassword: _passwordController.text,
      );
      // The reset revoked every session server-side; drop any local one too.
      final authController = Get.find<AuthController>();
      if (authController.isLoggedIn) {
        await authController.logout();
      } else {
        Get.offAllNamed('/login');
      }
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
    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: context.appColors.primary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.key_rounded, size: 64, color: context.appColors.primary),
                const SizedBox(height: 16),
                Text(
                  context.l10n.newPasswordTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(color: context.appColors.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.newPasswordSubtitle,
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
                    if (v.length < 8) {
                      return context.l10n.newPasswordMinLength;
                    }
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
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
