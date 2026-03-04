import 'package:freezed_annotation/freezed_annotation.dart';

part 'instruction_entity.freezed.dart';
part 'instruction_entity.g.dart';

/// Who can see this instruction.
/// [targetRole]  : "all" | "admin" | "staff"
/// [targetUserId]: if non-null, only that specific user sees it
///                 (overrides targetRole when set)
@freezed
sealed class InstructionEntity with _$InstructionEntity {
  const factory InstructionEntity({
    required String id,
    required String title,
    required String message,
    required DateTime createdAt,
    @Default('all') String targetRole, // "all" | "admin" | "staff"
    String? targetUserId, // specific user UID (optional)
  }) = _InstructionEntity;

  factory InstructionEntity.fromJson(Map<String, dynamic> json) =>
      _$InstructionEntityFromJson(json);
}
