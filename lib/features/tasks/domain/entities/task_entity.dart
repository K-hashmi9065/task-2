import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_entity.freezed.dart';
part 'task_entity.g.dart';

enum TaskStatus { pending, inProgress, completed }

@freezed
sealed class TaskEntity with _$TaskEntity {
  const factory TaskEntity({
    required String id,
    required String title,
    required String description,
    required String assignedTo,
    required TaskStatus status,
    required DateTime dueDate,
    required String createdBy,
    required DateTime createdAt,
  }) = _TaskEntity;

  factory TaskEntity.fromJson(Map<String, dynamic> json) =>
      _$TaskEntityFromJson(json);
}
