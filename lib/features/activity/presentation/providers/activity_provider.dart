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
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();

  final repo = ref.watch(activityRepositoryProvider);

  if (user.role == UserRole.admin) {
    // Admin sees everything
    return repo.watchActivities();
  }

  // Staff: watch their assigned tasks first, extract task IDs,
  // then query activities for those specific tasks.
  final tasksAsync = ref.watch(tasksStreamProvider);

  // While tasks are loading, show empty list (not error)
  if (tasksAsync.isLoading) return Stream.value([]);
  if (tasksAsync.hasError) return Stream.value([]);

  final taskIds = (tasksAsync.value ?? []).map((t) => t.id).toList();

  // No assigned tasks → no activity to show
  if (taskIds.isEmpty) return Stream.value([]);

  return repo.watchTaskActivities(taskIds);
});
