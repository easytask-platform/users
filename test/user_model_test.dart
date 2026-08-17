import 'package:flutter_test/flutter_test.dart';
import 'package:users/models/user.dart';

void main() {
  group('User.fromJson (P3-2)', () {
    test('parses mustChangePassword when present', () {
      final user = User.fromJson({
        'id': 'u1',
        'fullName': 'Sam',
        'email': 'sam@acme.test',
        'role': 'EMPLOYEE',
        'mustChangePassword': true,
      });
      expect(user.mustChangePassword, isTrue);
    });

    test('defaults mustChangePassword to false for older payloads', () {
      final user = User.fromJson({
        'id': 'u1',
        'fullName': 'Sam',
        'email': 'sam@acme.test',
        'role': 'EMPLOYEE',
      });
      expect(user.mustChangePassword, isFalse);
    });
  });
}
