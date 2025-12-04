import 'dart:io';

import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/task_dto.dart';
import '../models/user_dto.dart';

// ignore_for_file: unnecessary_cast

/// Supabase remote data source handling all Supabase operations.
class SupabaseRemoteDataSource {

  SupabaseRemoteDataSource(this._supabaseClient);
  final SupabaseClient _supabaseClient;
  final Logger _logger = Logger();

  static const String _tasksTable = 'tasks';
  static const String _attachmentsBucket = 'task_attachments';

  DateTime _parseCreatedAt(Object? createdAt) {
    if (createdAt is DateTime) return createdAt;
    return DateTime.parse(createdAt.toString());
  }

  // ======================== AUTH ========================

  Future<UserDTO> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final authResponse = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('Sign up failed: user is null');
      }

      return UserDTO(
        id: authResponse.user!.id,
        email: authResponse.user!.email ?? '',
        displayName:
            authResponse.user!.userMetadata?['display_name'] as String?,
        createdAt: _parseCreatedAt(authResponse.user!.createdAt),
      );
    } on AuthException catch (e) {
      _logger.e('Auth error during signup: ${e.message}');
      throw Exception('Sign up failed: ${e.message}');
    } catch (e) {
      _logger.e('Unexpected error during signup: $e');
      throw Exception('Sign up failed: unexpected error');
    }
  }

  Future<UserDTO> login({
    required String email,
    required String password,
  }) async {
    try {
      final authResponse = await _supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('Login failed: user is null');
      }

      return UserDTO(
        id: authResponse.user!.id,
        email: authResponse.user!.email ?? '',
        displayName:
            authResponse.user!.userMetadata?['display_name'] as String?,
        createdAt: _parseCreatedAt(authResponse.user!.createdAt),
      );
    } on AuthException catch (e) {
      _logger.e('Auth error during login: ${e.message}');
      throw Exception('Login failed: ${e.message}');
    } catch (e) {
      _logger.e('Unexpected error during login: $e');
      throw Exception('Login failed: unexpected error');
    }
  }

  Future<void> logout() async {
    try {
      await _supabaseClient.auth.signOut();
    } catch (e) {
      _logger.e('Error during logout: $e');
      throw Exception('Logout failed');
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _supabaseClient.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      _logger.e('Auth error during password reset: ${e.message}');
      throw Exception('Password reset failed: ${e.message}');
    } catch (e) {
      _logger.e('Unexpected error during password reset: $e');
      throw Exception('Password reset failed');
    }
  }

  UserDTO? getCurrentUser() {
    final authUser = _supabaseClient.auth.currentUser;
    if (authUser == null) return null;

    return UserDTO(
      id: authUser.id,
      email: authUser.email ?? '',
      displayName: authUser.userMetadata?['display_name'] as String?,
      createdAt: _parseCreatedAt(authUser.createdAt),
    );
  }

  Stream<UserDTO?> authStateChanges() => _supabaseClient.auth.onAuthStateChange.map((event) {
      final user = event.session?.user;
      if (user == null) return null;

      return UserDTO(
        id: user.id,
        email: user.email ?? '',
        displayName: user.userMetadata?['display_name'] as String?,
        createdAt: _parseCreatedAt(user.createdAt),
      );
    });

  // ======================== TASKS ========================

  Future<List<TaskDTO>> getTasks({
    required int limit,
    int offset = 0,
  }) async {
    try {
      final currentUser = _supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabaseClient
          .from(_tasksTable)
          .select()
          .eq('owner_id', currentUser.id)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List<dynamic>)
          .map((e) => TaskDTO.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _logger.e('Error fetching tasks: $e');
      throw Exception('Failed to fetch tasks: $e');
    }
  }

  Future<TaskDTO?> getTaskById(String id) async {
    try {
      final response = await _supabaseClient
          .from(_tasksTable)
          .select()
          .eq('id', id)
          .single();

      return TaskDTO.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      _logger.e('Error fetching task: $e');
      return null;
    }
  }

  Future<TaskDTO> createTask({
    required String title,
    required String description,
  }) async {
    try {
      final currentUser = _supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now().toUtc();
      final response = await _supabaseClient
          .from(_tasksTable)
          .insert({
            'title': title,
            'description': description,
            'completed': false,
            'owner_id': currentUser.id,
            'created_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          })
          .select()
          .single();

      return TaskDTO.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      _logger.e('Error creating task: $e');
      throw Exception('Failed to create task: $e');
    }
  }

  Future<TaskDTO> updateTask({
    required String id,
    required String title,
    required String description,
    required bool completed,
    String? attachmentUrl,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      final response = await _supabaseClient
          .from(_tasksTable)
          .update({
            'title': title,
            'description': description,
            'completed': completed,
            'attachment_url': attachmentUrl,
            'updated_at': now.toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return TaskDTO.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      _logger.e('Error updating task: $e');
      throw Exception('Failed to update task: $e');
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _supabaseClient.from(_tasksTable).delete().eq('id', id);
    } catch (e) {
      _logger.e('Error deleting task: $e');
      throw Exception('Failed to delete task: $e');
    }
  }

  Stream<TaskDTO> taskUpdates() {
    final currentUser = _supabaseClient.auth.currentUser;
    if (currentUser == null) {
      return Stream.error('User not authenticated');
    }

    return _supabaseClient
        .from(_tasksTable)
        .stream(primaryKey: ['id'])
        .eq('owner_id', currentUser.id)
        .map((rows) {
          if (rows.isEmpty) {
            throw Exception('No task data received');
          }
          return TaskDTO.fromJson(rows.first as Map<String, dynamic>);
        });
  }

  // ======================== ATTACHMENTS ========================

  Future<String> uploadAttachment({
    required String filePath,
    required String fileName,
  }) async {
    try {
      final currentUser = _supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final path = '${currentUser.id}/$fileName';
      final file = File(filePath);

      await _supabaseClient.storage.from(_attachmentsBucket).upload(path, file);

      return _supabaseClient.storage
          .from(_attachmentsBucket)
          .getPublicUrl(path);
    } catch (e) {
      _logger.e('Error uploading attachment: $e');
      throw Exception('Failed to upload attachment: $e');
    }
  }
}
