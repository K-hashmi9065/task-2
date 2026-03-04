import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final FirebaseFirestore _firestore;

  TaskRepositoryImpl(this._firestore);

  /// Converts Firestore Timestamps to ISO-8601 strings for json_serializable
  Map<String, dynamic> _prepare(String id, Map<String, dynamic> data) {
    final result = data.map((k, v) {
      if (v is Timestamp) return MapEntry(k, v.toDate().toIso8601String());
      return MapEntry(k, v);
    });
    result['id'] = id;

    // Handle null or pending server timestamps
    if (result['createdAt'] == null || result['createdAt'] is! String) {
      // If it's a dueDate field, it might be different, but for createdAt/timestamp:
      if (data.containsKey('createdAt')) {
        result['createdAt'] = DateTime.now().toIso8601String();
      }
    }
    if (result['dueDate'] == null || result['dueDate'] is! String) {
      if (data.containsKey('dueDate')) {
        result['dueDate'] = DateTime.now().toIso8601String();
      }
    }

    return result;
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks() async {
    try {
      final snap = await _firestore.collection('tasks').get();
      return Right(
        snap.docs
            .map((d) => TaskEntity.fromJson(_prepare(d.id, d.data())))
            .toList(),
      );
    } catch (e) {
      logger.e('getTasks: $e');
      return Left(ServerFailure('Failed to fetch tasks'));
    }
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getAssignedTasks(
    String userId,
  ) async {
    try {
      final snap = await _firestore
          .collection('tasks')
          .where('assignedTo', isEqualTo: userId)
          .get();
      return Right(
        snap.docs
            .map((d) => TaskEntity.fromJson(_prepare(d.id, d.data())))
            .toList(),
      );
    } catch (e) {
      logger.e('getAssignedTasks: $e');
      return Left(ServerFailure('Failed to fetch assigned tasks'));
    }
  }

  @override
  Future<Either<Failure, Unit>> createTask(TaskEntity task) async {
    try {
      final data = task.toJson()..remove('id');
      await _firestore.collection('tasks').add(data);
      return const Right(unit);
    } catch (e) {
      logger.e('createTask: $e');
      return Left(ServerFailure('Failed to create task'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateTask(TaskEntity task) async {
    try {
      final data = task.toJson()..remove('id');
      await _firestore.collection('tasks').doc(task.id).update(data);
      return const Right(unit);
    } catch (e) {
      logger.e('updateTask: $e');
      return Left(ServerFailure('Failed to update task'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateTaskStatus(
    String taskId,
    TaskStatus status, {
    String? userId,
    String? taskTitle,
  }) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update({
        'status': status.name,
      });
      // Log activity — include userId so staff can filter their own entries
      await _firestore.collection('activities').add({
        'taskId': taskId,
        'taskTitle': taskTitle ?? taskId,
        'action': 'Status changed to ${status.name}',
        'userId': userId,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return const Right(unit);
    } catch (e) {
      logger.e('updateTaskStatus: $e');
      return Left(ServerFailure('Failed to update task status'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
      return const Right(unit);
    } catch (e) {
      logger.e('deleteTask: $e');
      return Left(ServerFailure('Failed to delete task'));
    }
  }

  @override
  Stream<List<TaskEntity>> watchTasks() {
    return _firestore
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => TaskEntity.fromJson(_prepare(d.id, d.data())))
              .toList(),
        );
  }

  @override
  Stream<List<TaskEntity>> watchAssignedTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where('assignedTo', isEqualTo: userId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => TaskEntity.fromJson(_prepare(d.id, d.data())))
              .toList(),
        );
  }
}
