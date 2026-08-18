import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:users/models/tag.dart';
import 'package:users/models/task.dart';

void main() {
  group('Tag.fromJson (P4-3)', () {
    test('parses full shape from GET /projects/{id}/tags', () {
      final tag = Tag.fromJson({
        'id': 'tag1',
        'projectId': 'p1',
        'name': 'Frontend',
        'color': '#0ea5e9',
      });
      expect(tag.id, 'tag1');
      expect(tag.projectId, 'p1');
      expect(tag.name, 'Frontend');
      expect(tag.color, '#0ea5e9');
    });

    test('parses compact shape embedded in task payloads (no projectId)', () {
      final tag = Tag.fromJson({
        'id': 'tag1',
        'name': 'Backend',
        'color': '#22C55E',
      });
      expect(tag.projectId, '');
      expect(tag.name, 'Backend');
    });

    test('toColor decodes #RRGGBB', () {
      final tag = Tag(id: 'tag1', name: 'Frontend', color: '#0EA5E9');
      expect(tag.toColor(), const Color(0xFF0EA5E9));
    });

    test('toColor falls back on malformed input instead of throwing', () {
      expect(Tag(id: 't', name: 'x', color: '').toColor(),
          const Color(0xFF556AB0));
      expect(Tag(id: 't', name: 'x', color: '#12').toColor(),
          const Color(0xFF556AB0));
      expect(Tag(id: 't', name: 'x', color: '#GGGGGG').toColor(),
          const Color(0xFF556AB0));
    });
  });

  group('Task.fromJson tags (P4-3)', () {
    test('parses embedded tags list', () {
      final task = Task.fromJson({
        'id': 't1',
        'projectId': 'p1',
        'projectName': 'Website',
        'title': 'Build header',
        'status': 'TO_DO',
        'priority': 'HIGH',
        'tags': [
          {'id': 'tag1', 'name': 'Frontend', 'color': '#0ea5e9'},
          {'id': 'tag2', 'name': 'Urgent', 'color': '#ef4444'},
        ],
      });
      expect(task.tags, hasLength(2));
      expect(task.tags.first.name, 'Frontend');
      expect(task.tags.last.color, '#ef4444');
    });

    test('defaults to an empty tags list for older payloads', () {
      final task = Task.fromJson({
        'id': 't1',
        'projectId': 'p1',
        'projectName': 'Website',
        'title': 'Build header',
        'status': 'TO_DO',
        'priority': 'HIGH',
      });
      expect(task.tags, isEmpty);
    });
  });
}
