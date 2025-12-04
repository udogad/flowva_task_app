import 'package:logger/logger.dart';

import '../../domain/core/result.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local_cache.dart';
import '../datasources/supabase_client.dart';
import '../models/task_dto.dart';

/// Implementation of TaskRepository with offline support.
class TaskRepositoryImpl implements TaskRepository {

  TaskRepositoryImpl({
    required SupabaseRemoteDataSource remoteDataSource,
    required LocalCacheDataSource localCache,
  })  : _remoteDataSource = remoteDataSource,
        _localCache = localCache;
  final SupabaseRemoteDataSource _remoteDataSource;
  final LocalCacheDataSource _localCache;
  final Logger _logger = Logger();

  @override
  Future<Result<List<Task>>> getTasks({
    required int limit,
    int offset = 0,
  }) async {
    try {
      final remoteTasks = await _remoteDataSource.getTasks(
        limit: limit,
        offset: offset,
      );

      final tasks = remoteTasks.map((dto) => dto.toDomain()).toList();

      await _localCache.cacheTasks(remoteTasks);

      return Result.success(tasks);
    } catch (e) {
      _logger.w('Failed to fetch remote tasks, trying local cache: $e');

      final cachedTasks = _localCache.getCachedTasks();
      if (cachedTasks.isNotEmpty) {
        return Result.success(
            cachedTasks.map((dto) => dto.toDomain()).toList());
      }

      return Result.failure('Failed to fetch tasks: $e');
    }
  }

  @override
  Future<Result<Task?>> getTaskById(String id) async {
    try {
      final remoteTask = await _remoteDataSource.getTaskById(id);

      if (remoteTask != null) {
        await _localCache.cacheTask(remoteTask);
        return Result.success(remoteTask.toDomain());
      }

      final cachedTask = _localCache.getCachedTaskById(id);
      return Result.success(cachedTask?.toDomain());
    } catch (e) {
      _logger.e('Error getting task: $e');
      return const Result.failure('Failed to get task');
    }
  }

  @override
  Future<Result<Task>> createTask({
    required String title,
    required String description,
  }) async {
    try {
      final createdTask = await _remoteDataSource.createTask(
        title: title,
        description: description,
      );

      await _localCache.cacheTask(createdTask);

      _logger.i('Task created: ${createdTask.id}');

      return Result.success(createdTask.toDomain());
    } catch (e) {
      _logger.e('Error creating task: $e');

      await _localCache.queueSyncOperation(
          'create_${DateTime.now().millisecondsSinceEpoch}', {
        'type': 'create',
        'title': title,
        'description': description,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return Result.failure('Failed to create task. Queued for sync: $e');
    }
  }

  @override
  Future<Result<Task>> updateTask({
    required String id,
    required String title,
    required String description,
    required bool completed,
    String? attachmentUrl,
  }) async {
    try {
      final updatedTask = await _remoteDataSource.updateTask(
        id: id,
        title: title,
        description: description,
        completed: completed,
        attachmentUrl: attachmentUrl,
      );

      await _localCache.cacheTask(updatedTask);

      _logger.i('Task updated: $id');

      return Result.success(updatedTask.toDomain());
    } catch (e) {
      _logger.e('Error updating task: $e');

      await _localCache.queueSyncOperation('update_$id', {
        'type': 'update',
        'id': id,
        'title': title,
        'description': description,
        'completed': completed,
        'attachmentUrl': attachmentUrl,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return Result.failure('Failed to update task. Queued for sync: $e');
    }
  }

  @override
  Future<Result<void>> deleteTask(String id) async {
    try {
      await _remoteDataSource.deleteTask(id);

      await _localCache.removeCachedTask(id);

      _logger.i('Task deleted: $id');

      return const Result.success(null);
    } catch (e) {
      _logger.e('Error deleting task: $e');

      await _localCache.queueSyncOperation('delete_$id', {
        'type': 'delete',
        'id': id,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return Result.failure('Failed to delete task. Queued for sync: $e');
    }
  }

  @override
  Future<Result<String>> uploadAttachment({
    required String filePath,
    required String fileName,
  }) async {
    try {
      final url = await _remoteDataSource.uploadAttachment(
        filePath: filePath,
        fileName: fileName,
      );

      _logger.i('Attachment uploaded: $url');

      return Result.success(url);
    } catch (e) {
      _logger.e('Error uploading attachment: $e');
      return Result.failure('Failed to upload attachment: $e');
    }
  }

  @override
  Stream<Task> taskUpdates() => _remoteDataSource.taskUpdates().map((dto) => dto.toDomain());
}
