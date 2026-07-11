import 'user.dart';

class Attachment {
  final String id;
  final String taskId;
  final String originalFilename;
  final String contentType;
  final int fileSize;
  final User uploader;
  final DateTime uploadedAt;

  Attachment({
    required this.id,
    required this.taskId,
    required this.originalFilename,
    required this.contentType,
    required this.fileSize,
    required this.uploader,
    required this.uploadedAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
      originalFilename: json['originalFilename'] ?? '',
      contentType: json['contentType'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      uploader: User.simpleFromJson(json['uploader'] ?? {}),
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'])
          : DateTime.now(),
    );
  }
}
