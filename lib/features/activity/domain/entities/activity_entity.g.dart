// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActivityEntity _$ActivityEntityFromJson(Map<String, dynamic> json) =>
    _ActivityEntity(
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      action: json['action'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      userId: json['userId'] as String?,
      taskTitle: json['taskTitle'] as String?,
    );

Map<String, dynamic> _$ActivityEntityToJson(_ActivityEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'taskId': instance.taskId,
      'action': instance.action,
      'timestamp': instance.timestamp.toIso8601String(),
      'userId': instance.userId,
      'taskTitle': instance.taskTitle,
    };
