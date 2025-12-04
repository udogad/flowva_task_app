import '../core/result.dart';
import '../entities/user.dart';

/// Abstract repository for authentication operations.
abstract class AuthRepository {
  /// Sign up a new user with email and password.
  Future<Result<User>> signUp({
    required String email,
    required String password,
  });

  /// Log in a user with email and password.
  Future<Result<User>> login({
    required String email,
    required String password,
  });

  /// Log out the current user.
  Future<Result<void>> logout();

  /// Reset password for a given email.
  Future<Result<void>> resetPassword(String email);

  /// Get the current authenticated user.
  Future<Result<User?>> getCurrentUser();

  /// Stream of auth state changes (logged in / logged out).
  Stream<User?> authStateChanges();
}
