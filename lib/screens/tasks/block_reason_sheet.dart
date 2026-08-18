import 'package:flutter/material.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';

/// P4-6 (D37): collects the mandatory reason before PATCHing
/// `/tasks/{id}/blocked` with `blocked: true`. Returns the trimmed reason,
/// or null when dismissed. Mirrors [StatusConfirmationSheet]'s shape.
class BlockReasonSheet extends StatefulWidget {
  const BlockReasonSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const BlockReasonSheet(),
    );
  }

  @override
  State<BlockReasonSheet> createState() => _BlockReasonSheetState();
}

class _BlockReasonSheetState extends State<BlockReasonSheet> {
  final _controller = TextEditingController();
  bool _showRequiredError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.isEmpty) {
      // D37: reason is required when blocking.
      setState(() => _showRequiredError = true);
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.front_hand_rounded,
                  size: 20, color: context.appColors.warning),
              const SizedBox(width: 8),
              Text(
                l10n.blockSheetTitle,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            maxLength: 300,
            decoration: InputDecoration(
              hintText: l10n.blockSheetHint,
              errorText:
                  _showRequiredError ? l10n.blockReasonRequired : null,
            ),
            onChanged: (_) {
              if (_showRequiredError) {
                setState(() => _showRequiredError = false);
              }
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.commonCancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.warning),
                  onPressed: _submit,
                  icon: const Icon(Icons.front_hand_rounded, size: 18),
                  label: Text(l10n.blockConfirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
