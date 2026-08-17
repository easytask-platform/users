import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

/// Step 1 of the code-based reset flow (logged-out users): email only.
/// Unknown emails are told so plainly (404 from the backend).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _auth = Get.find<AuthService>();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  Map<String, String> _serverErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    try {
      await _auth.forgotPassword(email);
      Get.toNamed('/reset-code', arguments: {'email': email});
    } on ApiException catch (e) {
      if (e.status == 404) {
        setState(() =>
            _serverErrors = {'email': 'There is no account for this email'});
        _formKey.currentState!.validate();
      } else if (e.isValidation) {
        setState(() => _serverErrors = e.fields);
        _formKey.currentState!.validate();
      } else {
        showApiError(e, title: 'Could not send the code');
      }
    } catch (e) {
      showApiError(e, title: 'Could not send the code');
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
                  'Enter your account email and we will send you a code.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _emailController,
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
                        : const Text(
                            'Send Code',
                            style: TextStyle(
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
