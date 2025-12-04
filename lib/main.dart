import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import 'domain/entities/task.dart';
import 'domain/entities/user.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/reset_password_page.dart';
import 'presentation/pages/signup_page.dart';
import 'presentation/pages/task_detail_page.dart';
import 'presentation/pages/tasks_page.dart';
import 'presentation/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://yyzcipkzcdlqiiwojvnl.supabase.co',
  );
  const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl5emNpcGt6Y2RscWlpd29qdm5sIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ4Mzk3NDIsImV4cCI6MjA4MDQxNTc0Mn0.04DcPjum13Sg2dx8hV_nCTCnGmmQlrLLu-_esiPWuXo',
  );

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp.router(
      title: 'Flowva Tasks',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      routerConfig: _buildRouter(authState),
      debugShowCheckedModeBanner: false,
    );
  }

  GoRouter _buildRouter(AsyncValue<User?> authState) => GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        final isLoggingIn = state.matchedLocation == '/login' ||
            state.matchedLocation == '/signup' ||
            state.matchedLocation == '/reset-password';

        return authState.when(
          loading: () => null,
          error: (error, stackTrace) {
            if (isLoggingIn) return null;
            return '/login';
          },
          data: (user) {
            if (user == null && !isLoggingIn) {
              return '/login';
            }
            if (user != null && isLoggingIn) {
              return '/tasks';
            }
            return null;
          },
        );
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupPage(),
        ),
        GoRoute(
          path: '/reset-password',
          builder: (context, state) => const ResetPasswordPage(),
        ),
        GoRoute(
          path: '/tasks',
          builder: (context, state) => const TasksPage(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const TaskDetailPage(),
            ),
            GoRoute(
              path: 'edit/:id',
              builder: (context, state) {
                final task = state.extra as Task?;
                return TaskDetailPage(task: task);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfilePage(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: ${state.error}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('Go to Login'),
              ),
            ],
          ),
        ),
      ),
    );
}

// Extension to handle AsyncValue with User? type
extension AsyncValueUserX on AsyncValue<User?> {
  R when<R>({
    required R Function() loading,
    required R Function(Object error, StackTrace stackTrace) error,
    required R Function(User? user) data,
  }) {
    if (this is AsyncLoading) {
      return loading();
    } else if (this is AsyncError) {
      final asyncError = this as AsyncError;
      return error(asyncError.error, asyncError.stackTrace);
    } else {
      final asyncData = this as AsyncData;
      return data(asyncData.value as User?);
    }
  }
}
