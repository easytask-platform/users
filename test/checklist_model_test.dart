import 'package:flutter_test/flutter_test.dart';
import 'package:users/core/util/checklist_reorder.dart';
import 'package:users/models/checklist_item.dart';
import 'package:users/models/task.dart';

void main() {
  group('ChecklistItem.fromJson (P4-5)', () {
    test('parses the full shape from GET /tasks/{id}/checklist', () {
      final item = ChecklistItem.fromJson({
        'id': 'c1',
        'taskId': 't1',
        'title': 'Write the migration',
        'done': true,
        'position': 3,
      });
      expect(item.id, 'c1');
      expect(item.taskId, 't1');
      expect(item.title, 'Write the migration');
      expect(item.done, isTrue);
      expect(item.position, 3);
    });

    test('defaults missing fields instead of throwing', () {
      final item = ChecklistItem.fromJson({'id': 'c1', 'title': 'x'});
      expect(item.taskId, '');
      expect(item.done, isFalse);
      expect(item.position, 0);
    });
  });

  group('Task.fromJson Phase-4 fields (P4-5/P4-6/P4-7)', () {
    final base = {
      'id': 't1',
      'projectId': 'p1',
      'projectName': 'Website',
      'title': 'Build header',
      'status': 'IN_PROGRESS',
      'priority': 'HIGH',
    };

    test('parses blocked flag + reason, checklist counts and pin', () {
      final task = Task.fromJson({
        ...base,
        'blocked': true,
        'blockedReason': 'Waiting on the API contract',
        'checklistDone': 2,
        'checklistTotal': 5,
        'pinned': true,
      });
      expect(task.blocked, isTrue);
      expect(task.blockedReason, 'Waiting on the API contract');
      expect(task.checklistDone, 2);
      expect(task.checklistTotal, 5);
      expect(task.pinned, isTrue);
    });

    test('defaults for payloads without the Phase-4 fields', () {
      final task = Task.fromJson(base);
      expect(task.blocked, isFalse);
      expect(task.blockedReason, isNull);
      expect(task.checklistDone, 0);
      expect(task.checklistTotal, 0);
      expect(task.pinned, isFalse);
    });
  });

  group('ChecklistReorder.move (P4-5)', () {
    List<ChecklistItem> items() => [
          ChecklistItem(id: 'a', title: 'A', position: 0),
          ChecklistItem(id: 'b', title: 'B', position: 1),
          ChecklistItem(id: 'c', title: 'C', position: 5),
        ];

    test('moving down takes the lower neighbour\'s server position', () {
      final patch = ChecklistReorder.move(items(), 1, 1);
      expect(patch, isNotNull);
      expect(patch!.itemId, 'b');
      expect(patch.newPosition, 5); // c's position, not index arithmetic.
    });

    test('moving up takes the upper neighbour\'s server position', () {
      final patch = ChecklistReorder.move(items(), 1, -1);
      expect(patch!.itemId, 'b');
      expect(patch.newPosition, 0);
    });

    test('returns null at the edges and for no-op/invalid input', () {
      expect(ChecklistReorder.move(items(), 0, -1), isNull);
      expect(ChecklistReorder.move(items(), 2, 1), isNull);
      expect(ChecklistReorder.move(items(), 1, 0), isNull);
      expect(ChecklistReorder.move(items(), -1, 1), isNull);
      expect(ChecklistReorder.move(items(), 3, -1), isNull);
      expect(ChecklistReorder.move(const [], 0, 1), isNull);
    });
  });
}
