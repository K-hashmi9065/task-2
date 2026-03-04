// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'instruction_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InstructionEntity _$InstructionEntityFromJson(Map<String, dynamic> json) =>
    _InstructionEntity(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      targetRole: json['targetRole'] as String? ?? 'all',
      targetUserId: json['targetUserId'] as String?,
    );

Map<String, dynamic> _$InstructionEntityToJson(_InstructionEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'createdAt': instance.createdAt.toIso8601String(),
      'targetRole': instance.targetRole,
      'targetUserId': instance.targetUserId,
    };
