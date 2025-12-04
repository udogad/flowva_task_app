import '../core/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case for user login.
class LoginUseCase {

  LoginUseCase(this._authRepository);
  final AuthRepository _authRepository;

  Future<Result<User>> call({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty) {
      return const Result.failure('Email cannot be empty');
    }
    if (password.isEmpty) {
      return const Result.failure('Password cannot be empty');
    }
    if (!email.contains('@')) {
      return const Result.failure('Invalid email format');
    }

    return _authRepository.login(email: email, password: password);
  }
}
