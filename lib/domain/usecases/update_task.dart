import '../core/result.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case to update an existing task.
class UpdateTaskUseCase {

  UpdateTaskUseCase(this._taskRepository);
  final TaskRepository _taskRepository;

  Future<Result<Task>> call({
    required String id,
    required String title,
    required String description,
    required bool completed,
    String? attachmentUrl,
  }) async {
    if (id.isEmpty) {
      return const Result.failure('Task ID cannot be empty');
    }
    if (title.isEmpty) {
      return const Result.failure('Title cannot be empty');
    }
    if (title.length > 200) {
      return const Result.failure('Title is too long (max 200 characters)');
    }

    return _taskRepository.updateTask(
      id: id,
      title: title.trim(),
      description: description.trim(),
      completed: completed,
      attachmentUrl: attachmentUrl,
    );
  }
}
