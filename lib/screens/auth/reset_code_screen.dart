import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/services/auth_service.dart';

/// Step 2 of the code-based flow: JUST the code. Verified server-side
/// before moving on to the new-password page.
class ResetCodeScreen extends StatefulWidget {
  const ResetCodeScreen({super.key});

  @override
  State<ResetCodeScreen> createState() => _ResetCodeScreenState();
}

class _ResetCodeScreenState extends State<ResetCodeScreen> {
  final _auth = Get.find<AuthService>();
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late final String _email =
      (Get.arguments as Map?)?['email'] as String? ?? '';
  bool _isLoading = false;
  String? _codeError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _codeError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final code = _codeController.text.trim();
    try {
      await _auth.verifyResetCode(code);
      Get.toNamed('/reset-password', arguments: {'code': code});
    } on ApiException catch (e) {
      if (e.status == 401) {
        setState(() => _codeError = 'That code is invalid or expired');
        _formKey.currentState!.validate();
      } else {
        showApiError(e, title: 'Could not verify the code');
      }
    } catch (e) {
      showApiError(e, title: 'Could not verify the code');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend() async {
    if (_email.isEmpty) return;
    try {
      await _auth.forgotPassword(_email);
      showSuccess('A new code is on its way.');
    } catch (e) {
      showApiError(e, title: 'Could not resend the code');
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
                Icon(Icons.mark_email_read_outlined,
                    size: 64, color: AppColors.primary),
                const SizedBox(height: 16),
                Text(
                  'Enter the Code',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  _email.isEmpty
                      ? 'We sent a code to your email.'
                      : 'We sent a code to $_email.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _codeController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 12),
                  validator: (v) {
                    if (_codeError != null) return _codeError;
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter the 6-digit code from the email';
                    }
                    if (!RegExp(r'^\d{6}$').hasMatch(v.trim())) {
                      return 'The code is 6 digits';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                      hintText: '000000', counterText: ''),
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
                            'Continue',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                TextButton(
                  onPressed: _resend,
                  child: const Text('Didn\'t get it? Send a new code'),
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
