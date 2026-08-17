import 'package:flutter/material.dart';

import 'package:users/core/util/l10n.dart';
import 'package:users/widgets/badges.dart';

/// Confirms a status transition; reopen/cancel offer an optional note that
/// is sent as `note` in PATCH /tasks/{id}/status. Returns the note ('' when
/// none) or null when cancelled.
class StatusConfirmationSheet extends StatefulWidget {
  final String currentStatus;
  final String targetStatus;

  const StatusConfirmationSheet({
    super.key,
    required this.currentStatus,
    required this.targetStatus,
  });

  static Future<String?> show(
    BuildContext context, {
    required String currentStatus,
    required String targetStatus,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatusConfirmationSheet(
        currentStatus: currentStatus,
        targetStatus: targetStatus,
      ),
    );
  }

  @override
  State<StatusConfirmationSheet> createState() =>
      _StatusConfirmationSheetState();
}

class _StatusConfirmationSheetState extends State<StatusConfirmationSheet> {
  final _noteController = TextEditingController();

  bool get _noteRelevant =>
      widget.targetStatus == 'REOPENED' || widget.targetStatus == 'CANCELLED';

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          Text(
            context.l10n.statusSheetTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatusBadge(widget.currentStatus, fontSize: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_back
                      : Icons.arrow_forward,
                  size: 20,
                ),
              ),
              StatusBadge(widget.targetStatus, fontSize: 14),
            ],
          ),
          if (_noteRelevant) ...[
            const SizedBox(height: 18),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: widget.targetStatus == 'REOPENED'
                    ? context.l10n.statusSheetReopenHint
                    : context.l10n.statusSheetCancelHint,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.commonCancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(_noteController.text.trim()),
                  child: Text(context.l10n.commonConfirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
