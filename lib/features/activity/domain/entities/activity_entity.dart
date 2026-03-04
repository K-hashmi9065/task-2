import 'package:freezed_annotation/freezed_annotation.dart';

part 'activity_entity.freezed.dart';
part 'activity_entity.g.dart';

@freezed
sealed class ActivityEntity with _$ActivityEntity {
  const factory ActivityEntity({
    required String id,
    required String taskId,
    required String action,
    required DateTime timestamp,
    String? userId,
    String? taskTitle,
  }) = _ActivityEntity;

  factory ActivityEntity.fromJson(Map<String, dynamic> json) =>
      _$ActivityEntityFromJson(json);
}
