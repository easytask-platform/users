import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:users/core/api/api_client.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/api/page_response.dart';
import 'package:users/core/auth/token_storage.dart';
import 'package:users/models/task.dart';

/// In-memory TokenStorage double (avoids platform-channel secure storage).
class FakeTokenStorage implements TokenStorage {
  String? access;
  String? refresh;

  FakeTokenStorage({this.access, this.refresh});

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> save(
      {required String accessToken, required String refreshToken}) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

void main() {
  group('ApiException', () {
    test('parses contract error shape including field errors', () {
      final e = ApiException.fromJson(400, {
        'status': 400,
        'code': 'VALIDATION_ERROR',
        'message': 'Validation failed',
        'fields': [
          {'field': 'email', 'message': 'must be a valid email'},
          {'field': 'password', 'message': 'too short'},
        ],
      });
      expect(e.status, 400);
      expect(e.code, 'VALIDATION_ERROR');
      expect(e.isValidation, isTrue);
      expect(e.fields['email'], 'must be a valid email');
      expect(e.fields['password'], 'too short');
    });

    test('handles missing fields gracefully', () {
      final e = ApiException.fromJson(404, {'message': 'Not found'});
      expect(e.status, 404);
      expect(e.code, 'UNKNOWN');
      expect(e.isNotFound, isTrue);
      expect(e.fields, isEmpty);
    });
  });

  group('PageResponse', () {
    test('parses contract pagination shape', () {
      final page = PageResponse.fromJson({
        'items': [
          {'id': 't1', 'title': 'A', 'status': 'TO_DO', 'priority': 'LOW'},
        ],
        'page': 1,
        'size': 20,
        'totalItems': 45,
        'totalPages': 3,
      }, Task.fromJson);
      expect(page.items.single.id, 't1');
      expect(page.hasMore, isTrue);
      expect(
          PageResponse.fromJson(
              {'items': [], 'page': 2, 'size': 20, 'totalItems': 45, 'totalPages': 3},
              Task.fromJson).hasMore,
          isFalse);
    });
  });

  group('Task model', () {
    test('parses detail payload and keeps null dates null', () {
      final task = Task.fromJson({
        'id': 'id',
        'projectId': 'p',
        'projectName': 'Proj',
        'title': 'Build',
        'description': 'desc',
        'status': 'IN_PROGRESS',
        'priority': 'HIGH',
        'startDate': '2026-06-29',
        'dueDate': null,
        'estimatedHours': 6,
        'totalLoggedHours': 2.5,
        'overdue': false,
        'assignees': [
          {'id': 'u1', 'fullName': 'Sam', 'email': 's@x.com'},
        ],
        'createdAt': '2026-06-29T10:00:00Z',
        'updatedAt': '2026-06-29T12:00:00Z',
      });
      expect(task.dueDate, isNull);
      expect(task.startDate, DateTime.parse('2026-06-29'));
      expect(task.estimatedHours, 6.0);
      expect(task.totalLoggedHours, 2.5);
      expect(task.assignees.single.fullName, 'Sam');
    });
  });

  group('ApiClient refresh flow', () {
    test('401 triggers refresh with rotation, then retries once', () async {
      final tokens =
          FakeTokenStorage(access: 'stale-access', refresh: 'refresh-1');
      var meCalls = 0;
      var refreshCalls = 0;

      final client = ApiClient(
        baseUrl: 'http://test/api/v1',
        tokenStorage: tokens,
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/auth/refresh')) {
            refreshCalls += 1;
            expect(jsonDecode(request.body)['refreshToken'], 'refresh-1');
            return http.Response(
              jsonEncode({
                'accessToken': 'fresh-access',
                'refreshToken': 'refresh-2',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          meCalls += 1;
          final auth = request.headers['Authorization'];
          if (auth == 'Bearer fresh-access') {
            return http.Response(
              jsonEncode({'id': 'u1', 'fullName': 'Ava'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({
              'status': 401,
              'code': 'UNAUTHORIZED',
              'message': 'expired'
            }),
            401,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final result = await client.get('/me');
      expect(result['fullName'], 'Ava');
      expect(refreshCalls, 1);
      expect(meCalls, 2); // stale attempt + retry
      // Rotation persisted BOTH new tokens.
      expect(tokens.access, 'fresh-access');
      expect(tokens.refresh, 'refresh-2');
    });

    test('failed refresh clears tokens and reports session expiry', () async {
      final tokens = FakeTokenStorage(access: 'stale', refresh: 'dead');
      var expired = false;

      final client = ApiClient(
        baseUrl: 'http://test/api/v1',
        tokenStorage: tokens,
        httpClient: MockClient((request) async {
          final body = jsonEncode({
            'status': 401,
            'code': 'UNAUTHORIZED',
            'message': 'nope',
          });
          return http.Response(body, 401,
              headers: {'content-type': 'application/json'});
        }),
      )..onSessionExpired = () => expired = true;

      await expectLater(client.get('/me'), throwsA(isA<ApiException>()));
      expect(expired, isTrue);
      expect(tokens.access, isNull);
      expect(tokens.refresh, isNull);
    });

    test('non-2xx parses contract error body', () async {
      final client = ApiClient(
        baseUrl: 'http://test/api/v1',
        tokenStorage: FakeTokenStorage(access: 'a', refresh: 'r'),
        httpClient: MockClient((request) async => http.Response(
              jsonEncode({
                'status': 409,
                'code': 'INVALID_STATUS_TRANSITION',
                'message': 'Cannot move from APPROVED',
              }),
              409,
              headers: {'content-type': 'application/json'},
            )),
      );
      try {
        await client.patch('/tasks/x/status', body: {'status': 'IN_REVIEW'});
        fail('should have thrown');
      } on ApiException catch (e) {
        expect(e.isConflict, isTrue);
        expect(e.code, 'INVALID_STATUS_TRANSITION');
      }
    });
  });
}
