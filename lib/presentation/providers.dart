import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

// ignore_for_file: undefined_method, undefined_getter, argument_type_not_assignable

import '../data/datasources/local_cache.dart';
import '../data/datasources/supabase_client.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/task_repository_impl.dart';
import '../domain/core/result.dart' show Failure, Success;
import '../domain/entities/task.dart';
import '../domain/entities/user.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/task_repository.dart';
import '../domain/usecases/create_task.dart';
import '../domain/usecases/delete_task.dart';
import '../domain/usecases/get_tasks.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/signup_usecase.dart';
import '../domain/usecases/update_task.dart';

// ======================== DATA LAYER PROVIDERS ========================

final supabaseClientProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final localCacheProvider = FutureProvider<LocalCacheDataSource>((ref) async {
  final cache = LocalCacheDataSource();
  await cache.initialize();
  return cache;
});

final supabaseRemoteDataSourceProvider =
    Provider<SupabaseRemoteDataSource>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return SupabaseRemoteDataSource(supabaseClient);
});

// ======================== REPOSITORY PROVIDERS ========================

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(supabaseRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: remoteDataSource);
});

final taskRepositoryProvider = FutureProvider<TaskRepository>((ref) async {
  final remoteDataSource = ref.watch(supabaseRemoteDataSourceProvider);
  final localCache = await ref.watch(localCacheProvider.future);
  return TaskRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localCache: localCache,
  );
});

// ======================== USE CASE PROVIDERS ========================

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return LoginUseCase(authRepository);
});

final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return SignUpUseCase(authRepository);
});

final getTasksUseCaseProvider = FutureProvider<GetTasksUseCase>((ref) async {
  final taskRepository = await ref.watch(taskRepositoryProvider.future);
  return GetTasksUseCase(taskRepository);
});

final createTaskUseCaseProvider =
    FutureProvider<CreateTaskUseCase>((ref) async {
  final taskRepository = await ref.watch(taskRepositoryProvider.future);
  return CreateTaskUseCase(taskRepository);
});

final updateTaskUseCaseProvider =
    FutureProvider<UpdateTaskUseCase>((ref) async {
  final taskRepository = await ref.watch(taskRepositoryProvider.future);
  return UpdateTaskUseCase(taskRepository);
});

final deleteTaskUseCaseProvider =
    FutureProvider<DeleteTaskUseCase>((ref) async {
  final taskRepository = await ref.watch(taskRepositoryProvider.future);
  return DeleteTaskUseCase(taskRepository);
});

// ======================== AUTH STATE ========================

final authStateProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges();
});

final currentUserProvider = FutureProvider<User?>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final result = await authRepository.getCurrentUser();
  return result.when(
    success: (user) => user,
    failure: (message, _) => null,
  );
});

// ======================== TASK STATE ========================

class TasksNotifier extends Notifier<AsyncValue<List<Task>>> {
  @override
  AsyncValue<List<Task>> build() => const AsyncValue.loading();

  Future<void> fetchTasks({int limit = 20, int offset = 0}) async {
    final getTasksUseCaseAsync = ref.read(getTasksUseCaseProvider);
    if (getTasksUseCaseAsync is! AsyncData) return;

    state = const AsyncValue.loading();
    final result = await (getTasksUseCaseAsync as AsyncData)
        .value(limit: limit, offset: offset);

    if (result is Success) {
      state = AsyncValue.data(result.data);
    } else if (result is Failure) {
      state = AsyncValue.error(
        result.message,
        StackTrace.current,
      );
    }
  }

  Future<void> createTask(
    String title,
    String description,
    CreateTaskUseCase useCase,
  ) async {
    final result = await useCase(title: title, description: description);

    if (result is Success) {
      final currentTasks = state.when(
        data: (tasks) => tasks,
        error: (_, __) => [],
        loading: () => [],
      );
      state = AsyncValue.data([result.data, ...currentTasks]);
    } else if (result is Failure) {
      state = AsyncValue.error(result.message, StackTrace.current);
    }
  }

  Future<void> updateTask(
    String id,
    String title,
    String description, {
    required bool completed,
    required UpdateTaskUseCase useCase,
  }) async {
    final result = await useCase(
      id: id,
      title: title,
      description: description,
      completed: completed,
    );

    if (result is Success<Task>) {
      final currentTasks = state.when(
        data: (tasks) => tasks,
        error: (_, __) => <Task>[],
        loading: () => <Task>[],
      );
      final index = currentTasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        final newTasks = <Task>[...currentTasks];
        newTasks[index] = result.data;
        state = AsyncValue.data(newTasks);
      }
    } else if (result is Failure) {
      state = AsyncValue.error(result.message, StackTrace.current);
    }
  }

  Future<void> deleteTask(String id, DeleteTaskUseCase useCase) async {
    final result = await useCase(id);

    if (result is Success) {
      final currentTasks = state.when(
        data: (tasks) => tasks,
        error: (_, __) => <Task>[],
        loading: () => <Task>[],
      );
      final filteredTasks = <Task>[
        ...currentTasks.where((t) => t.id != id),
      ];
      state = AsyncValue.data(filteredTasks);
    } else if (result is Failure) {
      state = AsyncValue.error(result.message, StackTrace.current);
    }
  }
}

final tasksProvider =
    NotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) => TasksNotifier());

// ======================== AUTH ACTIONS ========================

final authActionsProvider = Provider(AuthActions.new);

class AuthActions {

  AuthActions(this.ref);
  final Ref ref;

  Future<void> login(String email, String password) async {
    final loginUseCase = ref.read(loginUseCaseProvider);
    final result = await loginUseCase(email: email, password: password);

    result.when(
      success: (user) => ref.refresh(authStateProvider),
      failure: (message, _) => throw Exception(message),
    );
  }

  Future<void> signup(String email, String password) async {
    final signUpUseCase = ref.read(signUpUseCaseProvider);
    final result = await signUpUseCase(email: email, password: password);

    result.when(
      success: (user) => ref.refresh(authStateProvider),
      failure: (message, _) => throw Exception(message),
    );
  }

  Future<void> logout() async {
    final authRepository = ref.read(authRepositoryProvider);
    await authRepository.logout();
    // ignore: unused_result
    ref.refresh(authStateProvider);
  }
}
