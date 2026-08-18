import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/attachment.dart';
import 'package:users/models/task.dart';
import 'package:users/services/attachment_service.dart';
import 'package:users/widgets/states.dart';

class AttachmentsSection extends StatefulWidget {
  final Task task;

  const AttachmentsSection({super.key, required this.task});

  @override
  State<AttachmentsSection> createState() => _AttachmentsSectionState();
}

class _AttachmentsSectionState extends State<AttachmentsSection>
    with AutomaticKeepAliveClientMixin {
  final _service = Get.find<AttachmentService>();
  final _auth = Get.find<AuthController>();

  List<Attachment> _items = [];
  bool _loading = true;
  bool _uploading = false;
  String? _downloadingId;
  Object? _error;

  @override
  bool get wantKeepAlive => true;

  /// Uploaders can delete their own attachments until the task is approved.
  bool _canDelete(Attachment a) =>
      a.uploader.id == _auth.user?.id && widget.task.status != 'APPROVED';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.list(widget.task.id);
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  Future<void> _pickAndUpload() async {
    final l10n = context.l10n;
    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(withData: true);
    } catch (e) {
      // Picker can throw on some OEMs (permission denied, plugin failure).
      showApiErrorDialog(e, title: l10n.attachPickerFailed);
      return;
    }
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) {
      showApiErrorDialog(
        ApiException(
          status: 0,
          code: 'FILE_UNREADABLE',
          message: l10n.attachUnreadableBody(file.name),
        ),
        title: l10n.attachUnreadableTitle,
      );
      return;
    }

    if (bytes.length > AttachmentService.maxFileSizeBytes) {
      showApiError(
        ApiException(
          status: 413,
          code: 'FILE_TOO_LARGE',
          message:
              l10n.attachTooLargeBody(file.name, Labels.fileSize(bytes.length)),
        ),
        title: l10n.attachTooLargeTitle,
      );
      return;
    }

    setState(() => _uploading = true);
    try {
      await _service.upload(
        widget.task.id,
        filename: file.name,
        bytes: bytes,
      );
      showSuccess(l10n.attachUploaded(file.name));
      await _load();
    } catch (e) {
      showApiError(e, title: l10n.attachUploadFailed);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _download(Attachment attachment) async {
    final l10n = context.l10n;
    setState(() => _downloadingId = attachment.id);
    try {
      final bytes = await _service.download(attachment.id);
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/${attachment.originalFilename}';
      await File(path).writeAsBytes(bytes);
      final result = await OpenFilex.open(path);
      if (result.type != ResultType.done) {
        showSuccess(l10n.attachSavedTo(path), title: l10n.attachDownloadedTitle);
      }
    } catch (e) {
      showApiErrorDialog(e, title: l10n.attachDownloadFailed);
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  Future<void> _delete(Attachment attachment) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.attachDeleteTitle),
        content: Text(l10n.attachDeleteConfirm(attachment.originalFilename)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: context.appColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.remove(attachment.id);
      _load();
    } catch (e) {
      showApiErrorDialog(e, title: l10n.commonDeleteFailed);
    }
  }

  IconData _iconFor(String contentType) {
    if (contentType.startsWith('image/')) return Icons.image_outlined;
    if (contentType == 'application/pdf') return Icons.picture_as_pdf_outlined;
    if (contentType.contains('word') || contentType.contains('text')) {
      return Icons.description_outlined;
    }
    if (contentType.contains('sheet') || contentType.contains('excel')) {
      return Icons.table_chart_outlined;
    }
    if (contentType.contains('zip') || contentType.contains('compressed')) {
      return Icons.folder_zip_outlined;
    }
    return Icons.insert_drive_file_outlined;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? ErrorState(error: _error!, onRetry: _load)
                  : _items.isEmpty
                      ? EmptyState(
                          icon: Icons.attach_file,
                          message: context.l10n.attachEmpty,
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _items.length,
                            itemBuilder: (context, i) => _tile(_items[i]),
                          ),
                        ),
        ),
        SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            color: context.appColors.surface,
            child: ElevatedButton.icon(
              onPressed: _uploading ? null : _pickAndUpload,
              icon: _uploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(_uploading
                  ? context.l10n.attachUploading
                  : context.l10n.attachUploadButton),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tile(Attachment attachment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(_iconFor(attachment.contentType),
            color: context.appColors.primary, size: 28),
        title: Text(
          attachment.originalFilename,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${Labels.fileSize(attachment.fileSize)} · '
          '${attachment.uploader.fullName} · '
          '${Labels.date(attachment.uploadedAt)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _downloadingId == attachment.id
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.download_outlined),
                    tooltip: context.l10n.attachDownloadTooltip,
                    onPressed: () => _download(attachment),
                  ),
            if (_canDelete(attachment))
              IconButton(
                icon: Icon(Icons.delete_outline, color: context.appColors.error),
                tooltip: context.l10n.attachDeleteTooltip,
                onPressed: () => _delete(attachment),
              ),
          ],
        ),
      ),
    );
  }
}
