import '../core/result.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case to create a new task.
class CreateTaskUseCase {

  CreateTaskUseCase(this._taskRepository);
  final TaskRepository _taskRepository;

  Future<Result<Task>> call({
    required String title,
    required String description,
  }) async {
    if (title.isEmpty) {
      return const Result.failure('Title cannot be empty');
    }
    if (title.length > 200) {
      return const Result.failure('Title is too long (max 200 characters)');
    }

    return _taskRepository.createTask(
      title: title.trim(),
      description: description.trim(),
    );
  }
}
