import 'package:flutter_test/flutter_test.dart';
import 'package:task/features/tasks/domain/models/task_model.dart';

void main() {
  group('Task Model', () {
    final json = {
      'id': 'test-id-123',
      'user_id': 'user-456',
      'title': 'Buy groceries',
      'description': 'Milk, eggs, bread',
      'is_completed': false,
      'created_at': '2026-04-13T10:00:00.000Z',
    };

    test('fromJson creates a valid Task', () {
      final task = Task.fromJson(json);

      expect(task.id, 'test-id-123');
      expect(task.userId, 'user-456');
      expect(task.title, 'Buy groceries');
      expect(task.description, 'Milk, eggs, bread');
      expect(task.isCompleted, false);
      expect(task.createdAt, DateTime.utc(2026, 4, 13, 10));
    });

    test('fromJson handles null description', () {
      final jsonNoDesc = Map<String, dynamic>.from(json)
        ..remove('description');
      final task = Task.fromJson(jsonNoDesc);
      expect(task.description, '');
    });

    test('fromJson handles null is_completed', () {
      final jsonNoStatus = Map<String, dynamic>.from(json)
        ..remove('is_completed');
      final task = Task.fromJson(jsonNoStatus);
      expect(task.isCompleted, false);
    });

    test('toJson produces correct map', () {
      final task = Task.fromJson(json);
      final output = task.toJson();

      expect(output['id'], 'test-id-123');
      expect(output['user_id'], 'user-456');
      expect(output['title'], 'Buy groceries');
      expect(output['is_completed'], false);
    });

    test('copyWith creates modified copy', () {
      final task = Task.fromJson(json);
      final updated = task.copyWith(
        title: 'Updated title',
        isCompleted: true,
      );

      expect(updated.title, 'Updated title');
      expect(updated.isCompleted, true);
      // Unchanged fields
      expect(updated.id, task.id);
      expect(updated.userId, task.userId);
      expect(updated.description, task.description);
    });

    test('equality works correctly', () {
      final task1 = Task.fromJson(json);
      final task2 = Task.fromJson(json);

      expect(task1, equals(task2));
      expect(task1.hashCode, task2.hashCode);
    });

    test('inequality works for different fields', () {
      final task1 = Task.fromJson(json);
      final task2 = task1.copyWith(title: 'Different');

      expect(task1, isNot(equals(task2)));
    });

    test('toString returns readable format', () {
      final task = Task.fromJson(json);
      expect(
        task.toString(),
        'Task(id: test-id-123, title: Buy groceries, completed: false)',
      );
    });
  });
}
