import 'package:flowva_tasks_app/domain/core/result.dart';
import 'package:flowva_tasks_app/domain/entities/user.dart';
import 'package:flowva_tasks_app/domain/repositories/auth_repository.dart';
import 'package:flowva_tasks_app/domain/usecases/login_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('LoginUseCase', () {
    late MockAuthRepository mockAuthRepository;
    late LoginUseCase loginUseCase;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      loginUseCase = LoginUseCase(mockAuthRepository);
    });

    const testEmail = 'test@example.com';
    const testPassword = 'password123';

    test('should return success with user when credentials are valid', () async {
      final testUser = User(
        id: '1',
        email: testEmail,
        displayName: 'Test User',
        createdAt: DateTime.now(),
      );

      when(() => mockAuthRepository.login(
            email: testEmail,
            password: testPassword,
          )).thenAnswer((_) async => Result.success(testUser));

      final result = await loginUseCase(
        email: testEmail,
        password: testPassword,
      );

      expect(result.getOrNull(), isNotNull);
      expect(result.getOrNull()?.email, testEmail);
    });

    test('should return failure when email is empty', () async {
      final result = await loginUseCase(
        email: '',
        password: testPassword,
      );

      expect(result.getErrorOrNull(), isNotNull);
      expect(result.getErrorOrNull(), 'Email cannot be empty');
    });

    test('should return failure when password is empty', () async {
      final result = await loginUseCase(
        email: testEmail,
        password: '',
      );

      expect(result.getErrorOrNull(), isNotNull);
      expect(result.getErrorOrNull(), 'Password cannot be empty');
    });

    test('should return failure when email format is invalid', () async {
      final result = await loginUseCase(
        email: 'invalidemail',
        password: testPassword,
      );

      expect(result.getErrorOrNull(), isNotNull);
      expect(result.getErrorOrNull(), 'Invalid email format');
    });

    test('should call repository login method with correct parameters',
        () async {
      final testUser = User(
        id: '1',
        email: testEmail,
        displayName: 'Test User',
        createdAt: DateTime.now(),
      );

      when(() => mockAuthRepository.login(
            email: testEmail,
            password: testPassword,
          )).thenAnswer((_) async => Result.success(testUser));

      await loginUseCase(email: testEmail, password: testPassword);

      verify(() => mockAuthRepository.login(
            email: testEmail,
            password: testPassword,
          )).called(1);
    });
  });
}
