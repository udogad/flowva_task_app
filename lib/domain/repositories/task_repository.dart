import '../core/result.dart';
import '../entities/task.dart';

/// Abstract repository for task operations.
abstract class TaskRepository {
  /// Fetch tasks for the current user with pagination.
  Future<Result<List<Task>>> getTasks({
    required int limit,
    int offset = 0,
  });

  /// Create a new task.
  Future<Result<Task>> createTask({
    required String title,
    required String description,
  });

  /// Update an existing task.
  Future<Result<Task>> updateTask({
    required String id,
    required String title,
    required String description,
    required bool completed,
    String? attachmentUrl,
  });

  /// Delete a task.
  Future<Result<void>> deleteTask(String id);

  /// Upload an attachment and return the URL.
  Future<Result<String>> uploadAttachment({
    required String filePath,
    required String fileName,
  });

  /// Stream of realtime task updates.
  Stream<Task> taskUpdates();

  /// Get a task by ID from local cache or remote.
  Future<Result<Task?>> getTaskById(String id);
}
