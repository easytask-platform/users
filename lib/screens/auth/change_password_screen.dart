import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/util/ui.dart';

/// PATCH /me/password — requires the current password.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;
  bool _isLoading = false;
  Map<String, String> _serverErrors = {};

  final AuthController authController = Get.find<AuthController>();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await authController.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      Get.back();
      showSuccess('Your password was changed.');
    } on ApiException catch (e) {
      if (e.isValidation) {
        setState(() => _serverErrors = e.fields);
        _formKey.currentState!.validate();
      } else if (e.status == 403 || e.status == 401) {
        setState(
            () => _serverErrors = {'currentPassword': 'Wrong current password'});
        _formKey.currentState!.validate();
      } else {
        showApiError(e, title: 'Could not change password');
      }
    } catch (e) {
      showApiError(e, title: 'Could not change password');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? Icons.visibility : Icons.visibility_off,
            color: Colors.black54,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _currentController,
                  obscureText: _obscure,
                  validator: (v) {
                    final server =
                        fieldError(_serverErrors, 'currentPassword');
                    if (server != null) return server;
                    return v == null || v.isEmpty
                        ? 'Enter your current password'
                        : null;
                  },
                  decoration: _decoration('Current Password'),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _newController,
                  obscureText: _obscure,
                  validator: (v) {
                    final server = fieldError(_serverErrors, 'newPassword');
                    if (server != null) return server;
                    if (v == null || v.isEmpty) return 'Enter a new password';
                    if (v.length < 8) {
                      return 'Password must be at least 8 characters';
                    }
                    return null;
                  },
                  decoration: _decoration('New Password'),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscure,
                  validator: (v) => v != _newController.text
                      ? 'Passwords do not match'
                      : null,
                  decoration: _decoration('Confirm New Password'),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () async {
                      // Reset-by-code path: revoke this session first, then
                      // the public forgot-password flow takes over.
                      await authController.logout();
                      Get.toNamed('/forgot-password');
                    },
                    child: const Text('Forgot your current password?'),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
