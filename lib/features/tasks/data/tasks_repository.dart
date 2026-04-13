import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/error/app_exception.dart';
import '../domain/models/task_model.dart';

/// Data-layer wrapper around Supabase `tasks` table.
///
/// All methods convert backend exceptions to [AppException].
class TasksRepository {
  final SupabaseClient _client;

  TasksRepository(this._client);

  /// Real-time stream of the current user's tasks, ordered newest-first.
  Stream<List<Task>> watchTasks() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return Stream.value([]);

    return _client
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) => data.map((e) => Task.fromJson(e)).toList());
  }

  /// Insert a new task for the current user.
  Future<void> createTask(String title, String description) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthAppException('User not logged in');
    }
    try {
      await _client.from('tasks').insert({
        'user_id': userId,
        'title': title,
        'description': description,
        'is_completed': false,
      });
    } on PostgrestException catch (e) {
      throw ServerException(e.message, debugInfo: e.code);
    } catch (e) {
      debugPrint('TasksRepository.createTask error: $e');
      throw const UnknownException('Could not create task.');
    }
  }

  /// Toggle the completed status of a task.
  Future<void> updateTaskStatus(String id, bool isCompleted) async {
    try {
      await _client
          .from('tasks')
          .update({'is_completed': isCompleted}).eq('id', id);
    } on PostgrestException catch (e) {
      throw ServerException(e.message, debugInfo: e.code);
    } catch (e) {
      debugPrint('TasksRepository.updateTaskStatus error: $e');
      throw const UnknownException('Could not update task.');
    }
  }

  /// Update a task's title and/or description.
  Future<void> updateTask(
    String id, {
    String? title,
    String? description,
  }) async {
    final updates = <String, dynamic>{};
    if (title != null) updates['title'] = title;
    if (description != null) updates['description'] = description;
    if (updates.isEmpty) return;

    try {
      await _client.from('tasks').update(updates).eq('id', id);
    } on PostgrestException catch (e) {
      throw ServerException(e.message, debugInfo: e.code);
    } catch (e) {
      debugPrint('TasksRepository.updateTask error: $e');
      throw const UnknownException('Could not update task.');
    }
  }

  /// Permanently delete a task.
  Future<void> deleteTask(String id) async {
    try {
      await _client.from('tasks').delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw ServerException(e.message, debugInfo: e.code);
    } catch (e) {
      debugPrint('TasksRepository.deleteTask error: $e');
      throw const UnknownException('Could not delete task.');
    }
  }
}
