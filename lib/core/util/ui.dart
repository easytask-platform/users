import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/theme/dimens.dart';
import 'package:users/l10n/app_localizations.dart';

/// Localizations from the ambient navigator context, or null before the first
/// frame — callers fall back to English defaults.
AppLocalizations? get _l10n {
  final ctx = Get.context;
  if (ctx == null) return null;
  return Localizations.of<AppLocalizations>(ctx, AppLocalizations);
}

String _messageOf(Object error) =>
    error is ApiException ? error.message : error.toString();

IconData _iconFor(Object error) {
  if (error is ApiException) {
    if (error.status == 0) return Icons.wifi_off_rounded;
    if (error.isForbidden) return Icons.lock_outline_rounded;
    if (error.isConflict) return Icons.sync_problem_rounded;
    if (error.isNotFound) return Icons.search_off_rounded;
  }
  return Icons.error_outline_rounded;
}

// ---------------------------------------------------------------------------
// Snackbars — transient, non-blocking outcomes.
// ---------------------------------------------------------------------------

void showApiError(Object error, {String? title}) {
  Get.rawSnackbar(
    messageText: _Toast(
      icon: _iconFor(error),
      title: title ?? _l10n?.commonError ?? 'Something went wrong',
      message: _messageOf(error),
      color: AppPalette.current.error,
    ),
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Colors.transparent,
    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    borderRadius: Dimens.radiusMd,
    padding: EdgeInsets.zero,
    duration: const Duration(seconds: 4),
  );
}

void showSuccess(String message, {String? title}) {
  Get.rawSnackbar(
    messageText: _Toast(
      icon: Icons.check_circle_outline_rounded,
      title: title ?? _l10n?.commonDone ?? 'Done',
      message: message,
      color: AppPalette.current.success,
    ),
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Colors.transparent,
    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    borderRadius: Dimens.radiusMd,
    padding: EdgeInsets.zero,
    duration: const Duration(seconds: 3),
  );
}

// ---------------------------------------------------------------------------
// Dialogs — blocking, for critical or destructive failures the user must see.
// ---------------------------------------------------------------------------

/// Blocking error dialog. Use for critical/destructive failures (a failed
/// delete, an invalid status transition, an upload that can't proceed) where
/// a transient snackbar could be missed.
Future<void> showApiErrorDialog(
  Object error, {
  String? title,
}) {
  final message = _messageOf(error);
  return Get.dialog(
    AlertDialog(
      icon: Icon(_iconFor(error), color: AppPalette.current.error, size: 32),
      title: Text(title ?? _l10n?.commonError ?? 'Something went wrong',
          textAlign: TextAlign.center),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppPalette.current.primary),
          onPressed: () => Get.back(),
          child: Text(_l10n?.commonOk ?? 'OK'),
        ),
      ],
    ),
    barrierDismissible: true,
  );
}

/// Last-resort handler for uncaught errors (wired to FlutterError.onError and
/// PlatformDispatcher.onError). Coalesced so a render-loop error can't spam.
DateTime? _lastUnexpected;
void showUnexpectedError(Object error) {
  final now = DateTime.now();
  if (_lastUnexpected != null &&
      now.difference(_lastUnexpected!).inSeconds < 3) {
    return;
  }
  _lastUnexpected = now;
  if (Get.isSnackbarOpen) return;
  showApiError(error,
      title: _l10n?.commonUnexpectedError ?? 'Unexpected error');
}

/// Reusable confirmation for destructive actions. Returns true on confirm.
Future<bool> confirmAction({
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final result = await Get.dialog<bool>(
    AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text(cancelLabel ?? _l10n?.commonCancel ?? 'Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor:
                destructive ? AppPalette.current.error : AppPalette.current.primary,
          ),
          onPressed: () => Get.back(result: true),
          child: Text(confirmLabel ?? _l10n?.commonConfirm ?? 'Confirm'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Applies contract field errors (`fields` map) to a form by returning the
/// message for [field], or null. Screens keep a `Map<String, String>` of
/// server errors and call this inside validators.
String? fieldError(Map<String, String> serverErrors, String field) =>
    serverErrors[field];

// ---------------------------------------------------------------------------

class _Toast extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Color color;

  const _Toast({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      // Fixed dark chip in both modes; light ink here would wash out (P4-2).
      decoration: BoxDecoration(
        color: const Color(0xFF232838),
        borderRadius: BorderRadius.circular(Dimens.radiusMd),
        boxShadow: Dimens.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFFCED2DC),
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
