import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/util/ui.dart';

/// P3-2 (D24): blocking screen shown when the current password was chosen by
/// an admin. There is no way past it except setting a new password (or
/// logging out).
class ForcePasswordScreen extends StatefulWidget {
  const ForcePasswordScreen({super.key});

  @override
  State<ForcePasswordScreen> createState() => _ForcePasswordScreenState();
}

class _ForcePasswordScreenState extends State<ForcePasswordScreen> {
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
      await authController.completeForcedChange(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      Get.offAllNamed('/home');
      showSuccess('Password set — welcome to EasyTask!');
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
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  Icon(
                    Icons.key_rounded,
                    size: 56,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Choose your own password',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your password was set by an administrator — '
                    'replace it to continue.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _currentController,
                    obscureText: _obscure,
                    validator: (v) {
                      final server =
                          fieldError(_serverErrors, 'currentPassword');
                      if (server != null) return server;
                      return v == null || v.isEmpty
                          ? 'Enter the temporary password'
                          : null;
                    },
                    decoration: _decoration('Temporary Password'),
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
                  const SizedBox(height: 36),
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
                              'Set password and continue',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _isLoading ? null : authController.logout,
                    child: const Text('Log out'),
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
