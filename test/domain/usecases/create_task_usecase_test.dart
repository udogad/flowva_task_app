import 'package:flowva_tasks_app/domain/core/result.dart';
import 'package:flowva_tasks_app/domain/entities/task.dart';
import 'package:flowva_tasks_app/domain/repositories/task_repository.dart';
import 'package:flowva_tasks_app/domain/usecases/create_task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  group('CreateTaskUseCase', () {
    late MockTaskRepository mockTaskRepository;
    late CreateTaskUseCase createTaskUseCase;

    setUp(() {
      mockTaskRepository = MockTaskRepository();
      createTaskUseCase = CreateTaskUseCase(mockTaskRepository);
    });

    const testTitle = 'Test Task';
    const testDescription = 'Test Description';

    test('should create task successfully', () async {
      final testTask = Task(
        id: '1',
        title: testTitle,
        description: testDescription,
        completed: false,
        ownerId: 'user123',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      when(() => mockTaskRepository.createTask(
            title: testTitle,
            description: testDescription,
          )).thenAnswer((_) async => Result.success(testTask));

      final result = await createTaskUseCase(
        title: testTitle,
        description: testDescription,
      );

      expect(result.getOrNull(), isNotNull);
      expect(result.getOrNull()?.title, testTitle);
    });

    test('should return failure when title is empty', () async {
      final result = await createTaskUseCase(
        title: '',
        description: testDescription,
      );

      expect(result.getErrorOrNull(), isNotNull);
      expect(result.getErrorOrNull(), 'Title cannot be empty');
    });

    test('should return failure when title exceeds max length', () async {
      final longTitle = 'a' * 201;
      final result = await createTaskUseCase(
        title: longTitle,
        description: testDescription,
      );

      expect(result.getErrorOrNull(), isNotNull);
      expect(result.getErrorOrNull(), contains('too long'));
    });

    test('should trim title and description', () async {
      final testTask = Task(
        id: '1',
        title: testTitle,
        description: testDescription,
        completed: false,
        ownerId: 'user123',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      when(() => mockTaskRepository.createTask(
            title: testTitle,
            description: testDescription,
          )).thenAnswer((_) async => Result.success(testTask));

      await createTaskUseCase(
        title: '  $testTitle  ',
        description: '  $testDescription  ',
      );

      verify(() => mockTaskRepository.createTask(
            title: testTitle,
            description: testDescription,
          )).called(1);
    });
  });
}
