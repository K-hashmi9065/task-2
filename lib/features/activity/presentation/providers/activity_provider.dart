import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../data/repositories/activity_repository_impl.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/repositories/activity_repository.dart';

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepositoryImpl(FirebaseFirestore.instance);
});

/// Admin → all activities (last 100)
/// Staff → activities on tasks assigned to them (filtered by taskId)
final activitiesStreamProvider = StreamProvider<List<ActivityEntity>>((ref) {
  final authAsync = ref.watch(authStateProvider);

  // If auth is still loading, stay in loading state (StreamProvider does this by default if we don't return)
  // But to be explicit and avoid return Stream.empty() inside the logic:
  return authAsync.when(
    loading: () => const Stream.empty(),
    error: (e, st) => Stream.error(e, st),
    data: (user) {
      if (user == null) return Stream.value([]);

      final repo = ref.watch(activityRepositoryProvider);

      if (user.role == UserRole.admin) {
        return repo.watchActivities();
      }

      final tasksAsync = ref.watch(tasksStreamProvider);

      // If tasks are loading, emit empty list so we don't show a spinner indefinitely
      // but if we want to show a spinner until tasks are ready, we could return empty stream.
      // However, usually it's better to show an empty state or a partial state.
      // For staff, we NEED task IDs to query activities.
      if (tasksAsync.isLoading) return Stream.value([]);
      if (tasksAsync.hasError) return Stream.error(tasksAsync.error!);

      final taskIds = (tasksAsync.value ?? []).map((t) => t.id).toList();

      if (taskIds.isEmpty) return Stream.value([]);

      return repo.watchTaskActivities(taskIds);
    },
  );
});
