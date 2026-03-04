import '../../domain/entities/activity_entity.dart';

abstract class ActivityRepository {
  /// All activities — admin only
  Stream<List<ActivityEntity>> watchActivities();

  /// Activities performed by a specific user (legacy)
  Stream<List<ActivityEntity>> watchUserActivities(String userId);

  /// Activities on a specific set of task IDs — used for staff view
  Stream<List<ActivityEntity>> watchTaskActivities(List<String> taskIds);
}
