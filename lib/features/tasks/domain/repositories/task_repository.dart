import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<Either<Failure, List<TaskEntity>>> getTasks();
  Future<Either<Failure, List<TaskEntity>>> getAssignedTasks(String userId);
  Future<Either<Failure, Unit>> createTask(TaskEntity task);
  Future<Either<Failure, Unit>> updateTask(TaskEntity task);
  Future<Either<Failure, Unit>> updateTaskStatus(
    String taskId,
    TaskStatus status, {
    String? userId,
    String? taskTitle,
  });
  Future<Either<Failure, Unit>> deleteTask(String taskId);
  Stream<List<TaskEntity>> watchTasks();
  Stream<List<TaskEntity>> watchAssignedTasks(String userId);
}
