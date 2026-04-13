import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client.dart';
import '../../data/tasks_repository.dart';
import '../../domain/models/task_model.dart';

// ── Repository Provider ────────────────────────────────────────

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepository(SupabaseConfig.client);
});

// ── Real-time tasks stream ─────────────────────────────────────

final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(tasksRepositoryProvider).watchTasks();
});

// ── Search & Filter ────────────────────────────────────────────

/// Current search query entered by the user.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Current filter selection.
enum TaskFilter { all, pending, completed }

final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

/// Derived provider: combines stream data + search + filter.
final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final filter = ref.watch(taskFilterProvider);

  return tasksAsync.whenData((tasks) {
    var filtered = tasks;

    // Apply search
    if (query.isNotEmpty) {
      filtered = filtered
          .where((t) =>
              t.title.toLowerCase().contains(query) ||
              t.description.toLowerCase().contains(query))
          .toList();
    }

    // Apply filter
    switch (filter) {
      case TaskFilter.pending:
        filtered = filtered.where((t) => !t.isCompleted).toList();
      case TaskFilter.completed:
        filtered = filtered.where((t) => t.isCompleted).toList();
      case TaskFilter.all:
        break;
    }

    return filtered;
  });
});

// ── Controller ─────────────────────────────────────────────────

class TasksController extends StateNotifier<AsyncValue<void>> {
  final TasksRepository _repository;
  final Ref _ref;

  TasksController(this._repository, this._ref) : super(const AsyncData(null));

  /// Refresh the tasks stream so the UI picks up the latest data.
  void _refreshTasks() {
    _ref.invalidate(tasksStreamProvider);
  }

  /// Create a new task.
  Future<Result<void>> createTask(String title, String description) async {
    state = const AsyncLoading();
    try {
      await _repository.createTask(title, description);
      state = const AsyncData(null);
      _refreshTasks();
      return const Success(null);
    } on AppException catch (e) {
      state = const AsyncData(null);
      return Failure(e);
    } catch (e) {
      state = const AsyncData(null);
      return Failure(UnknownException(e.toString()));
    }
  }

  /// Toggle completed status.
  Future<Result<void>> updateTaskStatus(String id, bool isCompleted) async {
    try {
      await _repository.updateTaskStatus(id, isCompleted);
      _refreshTasks();
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(UnknownException(e.toString()));
    }
  }

  /// Edit a task's title and/or description.
  Future<Result<void>> updateTask(
    String id, {
    String? title,
    String? description,
  }) async {
    try {
      await _repository.updateTask(id, title: title, description: description);
      _refreshTasks();
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(UnknownException(e.toString()));
    }
  }

  /// Permanently delete a task.
  Future<Result<void>> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      _refreshTasks();
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(UnknownException(e.toString()));
    }
  }
}

final tasksControllerProvider =
    StateNotifierProvider<TasksController, AsyncValue<void>>((ref) {
  return TasksController(ref.watch(tasksRepositoryProvider), ref);
});

