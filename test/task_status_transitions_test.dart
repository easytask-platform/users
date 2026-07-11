import 'package:flutter_test/flutter_test.dart';

import 'package:users/core/util/task_status_transitions.dart';

void main() {
  const execute = {'task:execute'};
  const reviewCancel = {'task:review', 'task:cancel'};
  const all = {'task:execute', 'task:review', 'task:cancel'};

  group('TaskStatusTransitions (permission-keyed contract matrix)', () {
    test('task:execute drives employee transitions', () {
      expect(TaskStatusTransitions.targetsFor(execute, 'TO_DO'), ['IN_PROGRESS']);
      expect(TaskStatusTransitions.targetsFor(execute, 'IN_PROGRESS'),
          ['IN_REVIEW']);
      expect(TaskStatusTransitions.targetsFor(execute, 'REOPENED'),
          ['IN_PROGRESS', 'IN_REVIEW']);
      expect(TaskStatusTransitions.targetsFor(execute, 'IN_REVIEW'), isEmpty);
      expect(TaskStatusTransitions.targetsFor(execute, 'APPROVED'), isEmpty);
    });

    test('task:review + task:cancel drive manager transitions', () {
      expect(TaskStatusTransitions.targetsFor(reviewCancel, 'IN_REVIEW'),
          ['APPROVED', 'REOPENED', 'CANCELLED']);
      expect(
          TaskStatusTransitions.targetsFor(reviewCancel, 'TO_DO'), ['CANCELLED']);
      expect(TaskStatusTransitions.targetsFor(reviewCancel, 'IN_PROGRESS'),
          ['CANCELLED']);
      expect(
          TaskStatusTransitions.targetsFor(reviewCancel, 'APPROVED'), isEmpty);
      expect(
          TaskStatusTransitions.targetsFor(reviewCancel, 'CANCELLED'), isEmpty);
    });

    test('review without cancel cannot cancel', () {
      expect(TaskStatusTransitions.targetsFor({'task:review'}, 'IN_REVIEW'),
          ['APPROVED', 'REOPENED']);
      expect(TaskStatusTransitions.targetsFor({'task:review'}, 'TO_DO'), isEmpty);
    });

    test('combined permissions union the matrices', () {
      expect(TaskStatusTransitions.isAllowed(all, 'TO_DO', 'IN_PROGRESS'), isTrue);
      expect(TaskStatusTransitions.isAllowed(all, 'IN_REVIEW', 'APPROVED'), isTrue);
      expect(TaskStatusTransitions.isAllowed(all, 'IN_PROGRESS', 'CANCELLED'),
          isTrue);
      expect(TaskStatusTransitions.isAllowed(all, 'APPROVED', 'CANCELLED'),
          isFalse);
    });

    test('no permissions means no transitions', () {
      expect(TaskStatusTransitions.targetsFor({}, 'TO_DO'), isEmpty);
      expect(TaskStatusTransitions.isAllowed({}, 'IN_REVIEW', 'APPROVED'), isFalse);
    });
  });
}
