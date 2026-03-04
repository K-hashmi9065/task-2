import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/signup_screen.dart';
import '../features/instructions/presentation/screens/add_instruction_screen.dart';
import '../features/tasks/domain/entities/task_entity.dart';
import '../features/tasks/presentation/screens/admin_dashboard.dart';
import '../features/tasks/presentation/screens/staff_dashboard.dart';
import '../features/tasks/presentation/screens/create_edit_task_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Rebuild router when auth state changes
  final authAsync = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      // Still loading – don't redirect yet
      if (authAsync.isLoading) return null;

      final user = authAsync.value;
      final loc = state.matchedLocation;
      final loggingIn = loc == '/login' || loc == '/signup';

      // Not logged in → always go to login
      if (user == null) return loggingIn ? null : '/login';

      // Logged in but on login page → redirect to role dashboard
      if (loggingIn) {
        return user.role == UserRole.admin ? '/admin' : '/staff';
      }

      // Admin trying to access staff routes or vice‑versa
      if (user.role == UserRole.admin && loc.startsWith('/staff')) {
        return '/admin';
      }
      if (user.role == UserRole.staff && loc.startsWith('/admin')) {
        return '/staff';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, _) => const SignupScreen()),

      // ── Admin routes ────────────────────────────────────────────────────
      GoRoute(
        path: '/admin',
        builder: (_, _) => const AdminDashboard(),
        routes: [
          GoRoute(
            path: 'tasks/create',
            builder: (_, _) => const CreateEditTaskScreen(),
          ),
          GoRoute(
            path: 'tasks/edit',
            builder: (_, state) =>
                CreateEditTaskScreen(task: state.extra as TaskEntity?),
          ),
          GoRoute(
            path: 'instructions/add',
            builder: (_, _) => const AddInstructionScreen(),
          ),
        ],
      ),

      // ── Staff routes ─────────────────────────────────────────────────────
      GoRoute(path: '/staff', builder: (_, _) => const StaffDashboard()),
    ],
  );
});
