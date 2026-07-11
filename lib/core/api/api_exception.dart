/// Error shape from the API contract:
/// `{status, code, message, fields: [{field, message}]}`
class ApiException implements Exception {
  final int status;
  final String code;
  final String message;

  /// Field-level validation errors, keyed by field name.
  final Map<String, String> fields;

  ApiException({
    required this.status,
    required this.code,
    required this.message,
    this.fields = const {},
  });

  factory ApiException.fromJson(int status, Map<String, dynamic> json) {
    final fieldErrors = <String, String>{};
    final rawFields = json['fields'];
    if (rawFields is List) {
      for (final f in rawFields) {
        if (f is Map && f['field'] != null) {
          fieldErrors[f['field'].toString()] = (f['message'] ?? '').toString();
        }
      }
    }
    return ApiException(
      status: (json['status'] as num?)?.toInt() ?? status,
      code: (json['code'] ?? 'UNKNOWN').toString(),
      message: (json['message'] ?? 'Something went wrong').toString(),
      fields: fieldErrors,
    );
  }

  /// For transport-level failures where no contract body exists.
  factory ApiException.network([String? detail]) => ApiException(
        status: 0,
        code: 'NETWORK_ERROR',
        message: detail == null
            ? 'Could not reach the server. Check your connection.'
            : 'Could not reach the server: $detail',
      );

  bool get isUnauthorized => status == 401;
  bool get isForbidden => status == 403;
  bool get isNotFound => status == 404;
  bool get isConflict => status == 409;
  bool get isValidation => status == 400 && fields.isNotEmpty;

  @override
  String toString() => 'ApiException($status $code): $message';
}
