import 'package:users/core/api/api_client.dart';
import 'package:users/models/attachment.dart';

class AttachmentService {
  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB per contract

  final ApiClient _api;

  AttachmentService(this._api);

  Future<List<Attachment>> list(String taskId) async {
    final json = await _api.get('/tasks/$taskId/attachments');
    return ((json['items'] as List?) ?? const [])
        .map((e) => Attachment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Attachment> upload(
    String taskId, {
    required String filename,
    required List<int> bytes,
    void Function(double)? onProgress,
  }) async =>
      Attachment.fromJson(await _api.uploadFile(
        '/tasks/$taskId/attachments',
        field: 'file',
        filename: filename,
        bytes: bytes,
        onProgress: onProgress,
      ));

  Future<List<int>> download(String attachmentId) =>
      _api.downloadBytes('/attachments/$attachmentId/download');

  Future<void> remove(String attachmentId) =>
      _api.delete('/attachments/$attachmentId');
}
