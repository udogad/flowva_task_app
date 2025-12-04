import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

import '../models/task_dto.dart';

// ignore_for_file: unnecessary_cast

/// Local cache data source using Hive for offline support.
class LocalCacheDataSource {
  static const String _tasksBoxKey = 'tasks_cache';
  static const String _syncQueueBoxKey = 'sync_queue';

  final Logger _logger = Logger();
  late Box<TaskDTO> _tasksBox;
  late Box<Map<dynamic, dynamic>> _syncQueueBox;

  /// Initialize Hive and open boxes.
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();

      if (!Hive.isAdapterRegistered(0)) {
        // Register adapters if needed
      }

      _tasksBox = await Hive.openBox<TaskDTO>(_tasksBoxKey);
      _syncQueueBox =
          await Hive.openBox<Map<dynamic, dynamic>>(_syncQueueBoxKey);

      _logger.i('Local cache initialized');
    } catch (e) {
      _logger.e('Error initializing local cache: $e');
      rethrow;
    }
  }

  /// Cache tasks locally.
  Future<void> cacheTasks(List<TaskDTO> tasks) async {
    try {
      await _tasksBox.clear();
      for (final task in tasks) {
        await _tasksBox.put(task.id, task);
      }
      _logger.i('Cached ${tasks.length} tasks');
    } catch (e) {
      _logger.e('Error caching tasks: $e');
    }
  }

  /// Get cached tasks.
  List<TaskDTO> getCachedTasks() {
    try {
      return _tasksBox.values.toList();
    } catch (e) {
      _logger.e('Error retrieving cached tasks: $e');
      return [];
    }
  }

  /// Get a single cached task.
  TaskDTO? getCachedTaskById(String id) {
    try {
      return _tasksBox.get(id);
    } catch (e) {
      _logger.e('Error retrieving cached task: $e');
      return null;
    }
  }

  /// Cache a single task.
  Future<void> cacheTask(TaskDTO task) async {
    try {
      await _tasksBox.put(task.id, task);
    } catch (e) {
      _logger.e('Error caching single task: $e');
    }
  }

  /// Remove a cached task.
  Future<void> removeCachedTask(String id) async {
    try {
      await _tasksBox.delete(id);
    } catch (e) {
      _logger.e('Error removing cached task: $e');
    }
  }

  /// Clear all cached tasks.
  Future<void> clearCache() async {
    try {
      await _tasksBox.clear();
    } catch (e) {
      _logger.e('Error clearing cache: $e');
    }
  }

  /// Add operation to sync queue.
  Future<void> queueSyncOperation(
      String operationId, Map<String, dynamic> operation) async {
    try {
      await _syncQueueBox.put(operationId, operation);
      _logger.i('Queued sync operation: $operationId');
    } catch (e) {
      _logger.e('Error queuing sync operation: $e');
    }
  }

  /// Get all pending sync operations.
  List<Map<String, dynamic>> getPendingSyncOperations() {
    try {
      return _syncQueueBox.values
          .map((e) => Map<String, dynamic>.from(e as Map<dynamic, dynamic>))
          .toList();
    } catch (e) {
      _logger.e('Error retrieving sync queue: $e');
      return [];
    }
  }

  /// Remove operation from sync queue after successful sync.
  Future<void> removeSyncOperation(String operationId) async {
    try {
      await _syncQueueBox.delete(operationId);
      _logger.i('Removed sync operation: $operationId');
    } catch (e) {
      _logger.e('Error removing sync operation: $e');
    }
  }

  /// Clear all sync operations.
  Future<void> clearSyncQueue() async {
    try {
      await _syncQueueBox.clear();
    } catch (e) {
      _logger.e('Error clearing sync queue: $e');
    }
  }

  /// Dispose Hive boxes.
  Future<void> dispose() async {
    try {
      await _tasksBox.close();
      await _syncQueueBox.close();
      _logger.i('Local cache disposed');
    } catch (e) {
      _logger.e('Error disposing local cache: $e');
    }
  }
}
