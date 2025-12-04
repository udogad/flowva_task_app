import '../core/result.dart';
import '../repositories/task_repository.dart';

/// Use case to delete a task.
class DeleteTaskUseCase {

  DeleteTaskUseCase(this._taskRepository);
  final TaskRepository _taskRepository;

  Future<Result<void>> call(String id) async {
    if (id.isEmpty) {
      return const Result.failure('Task ID cannot be empty');
    }

    return _taskRepository.deleteTask(id);
  }
}
