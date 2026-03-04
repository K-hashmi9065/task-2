import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

/// Provides the [TaskRepository] implementation
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(FirebaseFirestore.instance);
});

/// Streams tasks – all tasks for admin, assigned tasks for staff
final tasksStreamProvider = StreamProvider<List<TaskEntity>>((ref) {
  final authAsync = ref.watch(authStateProvider);

  return authAsync.when(
    loading: () => const Stream.empty(),
    error: (e, st) => Stream.error(e, st),
    data: (user) {
      if (user == null) return Stream.value([]);
      final repo = ref.watch(taskRepositoryProvider);
      return user.role == UserRole.admin
          ? repo.watchTasks()
          : repo.watchAssignedTasks(user.uid);
    },
  );
});

/// Staff list for task assignment — admin use only
final staffListProvider = FutureProvider<List<Map<String, String>>>((
  ref,
) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null || user.role != UserRole.admin) return [];

  final snap = await FirebaseFirestore.instance
      .collection('users')
      .where('role', isEqualTo: 'staff')
      .get();
  return snap.docs
      .map((d) => {'uid': d.id, 'name': (d.data()['name'] as String?) ?? ''})
      .toList();
});

/// Manages task CRUD operations
class TaskNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createTask(TaskEntity task) async {
    state = const AsyncValue.loading();
    final result = await ref.read(taskRepositoryProvider).createTask(task);
    result.fold(
      (f) => state = AsyncValue.error(f.message, StackTrace.current),
      (_) => state = const AsyncValue.data(null),
    );
  }

  Future<void> updateTask(TaskEntity task) async {
    state = const AsyncValue.loading();
    final result = await ref.read(taskRepositoryProvider).updateTask(task);
    result.fold(
      (f) => state = AsyncValue.error(f.message, StackTrace.current),
      (_) => state = const AsyncValue.data(null),
    );
  }

  Future<void> updateStatus(
    String taskId,
    TaskStatus status, {
    String? taskTitle,
  }) async {
    state = const AsyncValue.loading();
    final uid = ref.read(authStateProvider).value?.uid;
    final result = await ref
        .read(taskRepositoryProvider)
        .updateTaskStatus(taskId, status, userId: uid, taskTitle: taskTitle);
    result.fold(
      (f) => state = AsyncValue.error(f.message, StackTrace.current),
      (_) => state = const AsyncValue.data(null),
    );
  }

  Future<void> deleteTask(String taskId) async {
    state = const AsyncValue.loading();
    final result = await ref.read(taskRepositoryProvider).deleteTask(taskId);
    result.fold(
      (f) => state = AsyncValue.error(f.message, StackTrace.current),
      (_) => state = const AsyncValue.data(null),
    );
  }
}

final taskNotifierProvider = AsyncNotifierProvider<TaskNotifier, void>(
  TaskNotifier.new,
);
