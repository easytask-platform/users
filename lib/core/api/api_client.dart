import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/auth/token_storage.dart';
import 'package:users/core/config/app_config.dart';

/// Thin HTTP wrapper over the contract:
/// - attaches `Authorization: Bearer <accessToken>`
/// - on 401, runs a single-flight POST /auth/refresh (rotating both tokens)
///   and retries the original request once
/// - parses the contract error shape into [ApiException]
class ApiClient {
  final http.Client _http;
  final TokenStorage tokens;
  final String baseUrl;

  /// Called when the session is unrecoverable (refresh failed/absent).
  void Function()? onSessionExpired;

  Future<bool>? _refreshInFlight;

  ApiClient({
    http.Client? httpClient,
    TokenStorage? tokenStorage,
    String? baseUrl,
  })  : _http = httpClient ?? http.Client(),
        tokens = tokenStorage ?? TokenStorage(),
        baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(
          queryParameters: (query == null || query.isEmpty) ? null : query);

  // ---------------------------------------------------------------------
  // Public verbs. All return the decoded JSON body (Map, List or null).
  // ---------------------------------------------------------------------

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body, bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  /// Multipart upload (attachments, avatar). [onProgress] gets 0.0–1.0.
  Future<dynamic> uploadFile(
    String path, {
    required String field,
    required String filename,
    required List<int> bytes,
    String method = 'POST',
    void Function(double)? onProgress,
  }) async {
    Future<http.StreamedResponse> doSend() async {
      final request = http.MultipartRequest(method, _uri(path));
      final access = await tokens.readAccessToken();
      if (access != null) request.headers['Authorization'] = 'Bearer $access';
      request.files.add(http.MultipartFile.fromBytes(field, bytes,
          filename: filename, contentType: _inferContentType(filename)));
      // http.MultipartRequest has no native progress hook; report completion.
      onProgress?.call(0.0);
      final streamed = await request.send();
      onProgress?.call(1.0);
      return streamed;
    }

    var streamed = await _guard(doSend);
    if (streamed.statusCode == 401 && await _refreshTokens()) {
      streamed = await _guard(doSend);
    }
    final response = await http.Response.fromStream(streamed);
    return _handle(response);
  }

  /// The `http` package tags multipart bytes as `application/octet-stream`
  /// when no content-type is given, which the backend rejects (avatars must be
  /// an image type; attachments must be an allowed type). Infer it from the
  /// filename extension so the server sees the real MIME type.
  static MediaType _inferContentType(String filename) {
    final ext = filename.contains('.')
        ? filename.split('.').last.toLowerCase()
        : '';
    const mimeByExt = {
      'png': 'image/png',
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'pdf': 'application/pdf',
      'doc': 'application/msword',
      'docx':
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'xls': 'application/vnd.ms-excel',
      'xlsx':
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'zip': 'application/zip',
      'txt': 'text/plain',
      'csv': 'text/csv',
    };
    return MediaType.parse(mimeByExt[ext] ?? 'application/octet-stream');
  }

  /// Raw byte download (attachment download). Returns body bytes.
  Future<List<int>> downloadBytes(String path) async {
    Future<http.Response> doSend() async {
      final access = await tokens.readAccessToken();
      return _http.get(_uri(path), headers: {
        if (access != null) 'Authorization': 'Bearer $access',
      });
    }

    var response = await _guard(doSend);
    if (response.statusCode == 401 && await _refreshTokens()) {
      response = await _guard(doSend);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.bodyBytes;
    }
    throw _asException(response);
  }

  // ---------------------------------------------------------------------
  // Core send / retry / refresh
  // ---------------------------------------------------------------------

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
  }) async {
    Future<http.Response> doSend() async {
      final headers = <String, String>{
        if (body != null) 'Content-Type': 'application/json',
      };
      if (auth) {
        final access = await tokens.readAccessToken();
        if (access != null) headers['Authorization'] = 'Bearer $access';
      }
      final uri = _uri(path, query);
      final encoded = body == null ? null : jsonEncode(body);
      switch (method) {
        case 'GET':
          return _http.get(uri, headers: headers);
        case 'POST':
          return _http.post(uri, headers: headers, body: encoded);
        case 'PATCH':
          return _http.patch(uri, headers: headers, body: encoded);
        case 'DELETE':
          return _http.delete(uri, headers: headers, body: encoded);
        default:
          throw ArgumentError('Unsupported method $method');
      }
    }

    var response = await _guard(doSend);
    if (auth && response.statusCode == 401) {
      if (await _refreshTokens()) {
        response = await _guard(doSend);
      } else {
        await tokens.clear();
        onSessionExpired?.call();
      }
    }
    return _handle(response);
  }

  Future<T> _guard<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException.network(e.toString());
    }
  }

  /// Single-flight refresh: concurrent 401s await the same attempt.
  Future<bool> _refreshTokens() {
    return _refreshInFlight ??= _doRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<bool> _doRefresh() async {
    final refresh = await tokens.readRefreshToken();
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final response = await _http.post(
        _uri('/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refresh}),
      );
      if (response.statusCode != 200) return false;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      await tokens.save(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  dynamic _handle(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw _asException(response);
  }

  ApiException _asException(http.Response response) {
    try {
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return ApiException.fromJson(response.statusCode, json);
    } catch (_) {
      return ApiException(
        status: response.statusCode,
        code: 'HTTP_${response.statusCode}',
        message: 'Request failed (${response.statusCode})',
      );
    }
  }
}
