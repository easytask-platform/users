import 'package:flutter_test/flutter_test.dart';
import 'package:users/models/saved_filter.dart';
import 'package:users/models/weekly_summary.dart';
import 'package:users/services/task_service.dart';

void main() {
  group('SavedFilter.fromJson (P4-8)', () {
    test('parses a nested filters object into a string map', () {
      final saved = SavedFilter.fromJson({
        'id': 'sf1',
        'name': 'High in review',
        'filters': {'status': 'IN_REVIEW', 'priority': 'HIGH', 'overdue': true},
        'createdAt': '2026-08-18T10:00:00Z',
      });
      expect(saved.id, 'sf1');
      expect(saved.name, 'High in review');
      expect(saved.filters['status'], 'IN_REVIEW');
      expect(saved.filters['priority'], 'HIGH');
      // non-string values are coerced to strings
      expect(saved.filters['overdue'], 'true');
      expect(saved.createdAt, isNotNull);
    });

    test('tolerates a missing/empty filters object', () {
      final saved = SavedFilter.fromJson({'id': 'sf2', 'name': 'Empty'});
      expect(saved.filters, isEmpty);
    });
  });

  group('TaskFilters saved-map round-trip (P4-8)', () {
    test('toSavedMap omits empty values and encodes dates as yyyy-MM-dd', () {
      final filters = TaskFilters(
        status: 'IN_PROGRESS',
        priority: 'HIGH',
        projectId: 'p1',
        overdue: true,
        dueFrom: DateTime.utc(2026, 8, 17),
        sort: 'dueDate,asc',
      );
      final map = filters.toSavedMap();
      expect(map['status'], 'IN_PROGRESS');
      expect(map['priority'], 'HIGH');
      expect(map['projectId'], 'p1');
      expect(map['overdue'], 'true');
      expect(map['dueFrom'], '2026-08-17');
      expect(map.containsKey('assigneeId'), isFalse);
    });

    test('fromSavedMap applies known keys and ignores unknown ones', () {
      final filters = TaskFilters.fromSavedMap(
        {
          'status': 'IN_REVIEW',
          'tagId': 'tag9',
          'overdue': 'true',
          'somethingTheDashboardAdded': 'ignored',
        },
        fallbackSort: 'createdAt,desc',
      );
      expect(filters.status, 'IN_REVIEW');
      expect(filters.tagId, 'tag9');
      expect(filters.overdue, true);
      // unknown key must not blow up and must not leak anywhere
      expect(filters.sort, 'createdAt,desc');
    });

    test('fromSavedMap falls back to the caller sort when none is saved', () {
      final filters = TaskFilters.fromSavedMap({}, fallbackSort: 'dueDate,asc');
      expect(filters.sort, 'dueDate,asc');
      expect(filters.isEmpty, isTrue);
    });
  });

  group('WeeklySummary.fromJson (P4-9)', () {
    test('parses the three task buckets and the week range', () {
      final summary = WeeklySummary.fromJson({
        'weekStart': '2026-08-17',
        'weekEnd': '2026-08-23',
        'completed': [
          {'id': 't1', 'title': 'Done task', 'status': 'APPROVED'}
        ],
        'overdue': [
          {'id': 't2', 'title': 'Late task', 'status': 'IN_PROGRESS'}
        ],
        'upcoming': const [],
      });
      expect(summary.weekStart, DateTime.tryParse('2026-08-17'));
      expect(summary.weekEnd, DateTime.tryParse('2026-08-23'));
      expect(summary.completed.single.title, 'Done task');
      expect(summary.overdue.single.title, 'Late task');
      expect(summary.upcoming, isEmpty);
    });

    test('defaults every bucket to empty for a sparse payload', () {
      final summary = WeeklySummary.fromJson({});
      expect(summary.completed, isEmpty);
      expect(summary.overdue, isEmpty);
      expect(summary.upcoming, isEmpty);
      expect(summary.weekStart, isNull);
    });
  });
}
