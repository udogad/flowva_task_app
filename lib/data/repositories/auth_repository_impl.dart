import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

import '../../domain/core/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/supabase_client.dart';
import '../models/user_dto.dart';

/// Implementation of AuthRepository using Supabase.
class AuthRepositoryImpl implements AuthRepository {

  AuthRepositoryImpl({
    required SupabaseRemoteDataSource remoteDataSource,
    FlutterSecureStorage? secureStorage,
  })  : _remoteDataSource = remoteDataSource,
        _secureStorage = secureStorage ?? const FlutterSecureStorage();
  final SupabaseRemoteDataSource _remoteDataSource;
  final FlutterSecureStorage _secureStorage;
  final Logger _logger = Logger();

  static const String _tokenKey = 'auth_token';

  @override
  Future<Result<User>> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final userDTO = await _remoteDataSource.signUp(
        email: email,
        password: password,
      );

      final user = userDTO.toDomain();
      _logger.i('User signed up: ${user.email}');

      return Result.success(user);
    } catch (e) {
      _logger.e('Sign up error: $e');
      return Result.failure('Sign up failed: $e');
    }
  }

  @override
  Future<Result<User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final userDTO = await _remoteDataSource.login(
        email: email,
        password: password,
      );

      final user = userDTO.toDomain();
      _logger.i('User logged in: ${user.email}');

      return Result.success(user);
    } catch (e) {
      _logger.e('Login error: $e');
      return Result.failure('Login failed: $e');
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _remoteDataSource.logout();
      await _secureStorage.delete(key: _tokenKey);
      _logger.i('User logged out');

      return const Result.success(null);
    } catch (e) {
      _logger.e('Logout error: $e');
      return Result.failure('Logout failed: $e');
    }
  }

  @override
  Future<Result<void>> resetPassword(String email) async {
    try {
      await _remoteDataSource.resetPassword(email);
      _logger.i('Password reset email sent to: $email');

      return const Result.success(null);
    } catch (e) {
      _logger.e('Password reset error: $e');
      return Result.failure('Password reset failed: $e');
    }
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    try {
      final userDTO = _remoteDataSource.getCurrentUser();
      return Result.success(userDTO?.toDomain());
    } catch (e) {
      _logger.e('Error getting current user: $e');
      return const Result.failure('Failed to get current user');
    }
  }

  @override
  Stream<User?> authStateChanges() => _remoteDataSource.authStateChanges().map((userDTO) => userDTO?.toDomain());
}
