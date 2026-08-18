import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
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
    final l10n = context.l10n;
    setState(() => _codeError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final code = _codeController.text.trim();
    try {
      await _auth.verifyResetCode(code);
      Get.toNamed('/reset-password', arguments: {'code': code});
    } on ApiException catch (e) {
      if (e.status == 401) {
        setState(() => _codeError = l10n.codeInvalid);
        _formKey.currentState!.validate();
      } else {
        showApiError(e, title: l10n.codeVerifyFailed);
      }
    } catch (e) {
      showApiError(e, title: l10n.codeVerifyFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend() async {
    if (_email.isEmpty) return;
    final l10n = context.l10n;
    try {
      await _auth.forgotPassword(_email);
      showSuccess(l10n.codeResent);
    } catch (e) {
      showApiError(e, title: l10n.codeResendFailed);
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
                Icon(Icons.mark_email_read_outlined,
                    size: 64, color: context.appColors.primary),
                const SizedBox(height: 16),
                Text(
                  context.l10n.codeTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(color: context.appColors.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  _email.isEmpty
                      ? context.l10n.codeSentGeneric
                      : context.l10n.codeSentToEmail(_email),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.appColors.muted),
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
                      return context.l10n.codeEnterDigits;
                    }
                    if (!RegExp(r'^\d{6}$').hasMatch(v.trim())) {
                      return context.l10n.codeSixDigits;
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
                        : Text(
                            context.l10n.codeContinue,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                TextButton(
                  onPressed: _resend,
                  child: Text(context.l10n.codeResend),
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
