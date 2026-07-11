import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

/// Two-step reset (backend follow-up B2): request a reset token by email,
/// then submit the token + new password. The token is delivered by email
/// (logged to the server console in dev).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _auth = Get.find<AuthService>();
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _requestSent = false;
  bool _isLoading = false;
  bool _obscure = true;
  Map<String, String> _serverErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      if (!_requestSent) {
        await _auth.forgotPassword(_emailController.text.trim());
        setState(() => _requestSent = true);
        showSuccess(
          'If that email exists, a reset code was sent to it.',
          title: 'Check your email',
        );
      } else {
        await _auth.resetPassword(
          token: _tokenController.text.trim(),
          newPassword: _passwordController.text,
        );
        Get.offAllNamed('/login');
        showSuccess('Password reset. Log in with your new password.');
      }
    } on ApiException catch (e) {
      if (e.isValidation) {
        setState(() => _serverErrors = e.fields);
        _formKey.currentState!.validate();
      } else {
        showApiError(e, title: 'Reset failed');
      }
    } catch (e) {
      showApiError(e, title: 'Reset failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primary,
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
                Icon(Icons.lock_reset, size: 64, color: AppColors.primary),
                const SizedBox(height: 16),
                Text(
                  'Reset Password',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  _requestSent
                      ? 'Enter the reset code from the email plus your new password.'
                      : 'Enter your account email and we will send a reset code.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _emailController,
                  enabled: !_requestSent,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final server = fieldError(_serverErrors, 'email');
                    if (server != null) return server;
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter your email';
                    }
                    if (!GetUtils.isEmail(v.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(hintText: 'Email Address'),
                ),
                if (_requestSent) ...[
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _tokenController,
                    validator: (v) {
                      final server = fieldError(_serverErrors, 'token');
                      if (server != null) return server;
                      return v == null || v.trim().isEmpty
                          ? 'Enter the reset code'
                          : null;
                    },
                    decoration:
                        const InputDecoration(hintText: 'Reset Code'),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    validator: (v) {
                      final server =
                          fieldError(_serverErrors, 'newPassword');
                      if (server != null) return server;
                      if (v == null || v.isEmpty) {
                        return 'Enter a new password';
                      }
                      if (v.length < 8) {
                        return 'Password must be at least 8 characters';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'New Password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off,
                          color: Colors.black54,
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
                        ? 'Passwords do not match'
                        : null,
                    decoration: const InputDecoration(
                        hintText: 'Confirm New Password'),
                  ),
                ],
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
                            _requestSent ? 'Reset Password' : 'Send Reset Code',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                if (_requestSent)
                  TextButton(
                    onPressed: () => setState(() => _requestSent = false),
                    child: const Text('Use a different email'),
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
