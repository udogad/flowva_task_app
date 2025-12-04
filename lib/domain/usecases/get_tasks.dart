import '../core/result.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case to fetch tasks with pagination.
class GetTasksUseCase {

  GetTasksUseCase(this._taskRepository);
  final TaskRepository _taskRepository;

  Future<Result<List<Task>>> call({
    required int limit,
    int offset = 0,
  }) async {
    if (limit <= 0) {
      return const Result.failure('Limit must be greater than 0');
    }
    if (offset < 0) {
      return const Result.failure('Offset cannot be negative');
    }

    return _taskRepository.getTasks(limit: limit, offset: offset);
  }
}
