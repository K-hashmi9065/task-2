// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'instruction_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InstructionEntity {
  String get id;
  String get title;
  String get message;
  DateTime get createdAt;
  String get targetRole;
  String? get targetUserId;

  /// Create a copy of InstructionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InstructionEntityCopyWith<InstructionEntity> get copyWith =>
      _$InstructionEntityCopyWithImpl<InstructionEntity>(
          this as InstructionEntity, _$identity);

  /// Serializes this InstructionEntity to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InstructionEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.targetRole, targetRole) ||
                other.targetRole == targetRole) &&
            (identical(other.targetUserId, targetUserId) ||
                other.targetUserId == targetUserId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, title, message, createdAt, targetRole, targetUserId);

  @override
  String toString() {
    return 'InstructionEntity(id: $id, title: $title, message: $message, createdAt: $createdAt, targetRole: $targetRole, targetUserId: $targetUserId)';
  }
}

/// @nodoc
abstract mixin class $InstructionEntityCopyWith<$Res> {
  factory $InstructionEntityCopyWith(
          InstructionEntity value, $Res Function(InstructionEntity) _then) =
      _$InstructionEntityCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String title,
    String message,
    DateTime createdAt,
    String targetRole,
    String? targetUserId,
  });
}

/// @nodoc
class _$InstructionEntityCopyWithImpl<$Res>
    implements $InstructionEntityCopyWith<$Res> {
  _$InstructionEntityCopyWithImpl(this._self, this._then);

  final InstructionEntity _self;
  final $Res Function(InstructionEntity) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? message = null,
    Object? createdAt = null,
    Object? targetRole = null,
    Object? targetUserId = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id ? _self.id : id as String,
      title: null == title ? _self.title : title as String,
      message: null == message ? _self.message : message as String,
      createdAt:
          null == createdAt ? _self.createdAt : createdAt as DateTime,
      targetRole:
          null == targetRole ? _self.targetRole : targetRole as String,
      targetUserId:
          freezed == targetUserId ? _self.targetUserId : targetUserId as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [InstructionEntity].
extension InstructionEntityPatterns on InstructionEntity {
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_InstructionEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InstructionEntity() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_InstructionEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InstructionEntity():
        return $default(_that);
    }
  }

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_InstructionEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InstructionEntity() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String title, String message,
            DateTime createdAt, String targetRole, String? targetUserId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InstructionEntity() when $default != null:
        return $default(_that.id, _that.title, _that.message, _that.createdAt,
            _that.targetRole, _that.targetUserId);
      case _:
        return orElse();
    }
  }

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String title, String message,
            DateTime createdAt, String targetRole, String? targetUserId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InstructionEntity():
        return $default(_that.id, _that.title, _that.message, _that.createdAt,
            _that.targetRole, _that.targetUserId);
    }
  }

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String title, String message,
            DateTime createdAt, String targetRole, String? targetUserId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InstructionEntity() when $default != null:
        return $default(_that.id, _that.title, _that.message, _that.createdAt,
            _that.targetRole, _that.targetUserId);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _InstructionEntity implements InstructionEntity {
  const _InstructionEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.targetRole = 'all',
    this.targetUserId,
  });

  factory _InstructionEntity.fromJson(Map<String, dynamic> json) =>
      _$InstructionEntityFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String message;
  @override
  final DateTime createdAt;
  @override
  @JsonKey()
  final String targetRole;
  @override
  final String? targetUserId;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InstructionEntityCopyWith<_InstructionEntity> get copyWith =>
      __$InstructionEntityCopyWithImpl<_InstructionEntity>(this, _$identity);

  @override
  Map<String, dynamic> toJson() => _$InstructionEntityToJson(this);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InstructionEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.targetRole, targetRole) ||
                other.targetRole == targetRole) &&
            (identical(other.targetUserId, targetUserId) ||
                other.targetUserId == targetUserId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, title, message, createdAt, targetRole, targetUserId);

  @override
  String toString() {
    return 'InstructionEntity(id: $id, title: $title, message: $message, createdAt: $createdAt, targetRole: $targetRole, targetUserId: $targetUserId)';
  }
}

/// @nodoc
abstract mixin class _$InstructionEntityCopyWith<$Res>
    implements $InstructionEntityCopyWith<$Res> {
  factory _$InstructionEntityCopyWith(
          _InstructionEntity value, $Res Function(_InstructionEntity) _then) =
      __$InstructionEntityCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String message,
    DateTime createdAt,
    String targetRole,
    String? targetUserId,
  });
}

/// @nodoc
class __$InstructionEntityCopyWithImpl<$Res>
    implements _$InstructionEntityCopyWith<$Res> {
  __$InstructionEntityCopyWithImpl(this._self, this._then);

  final _InstructionEntity _self;
  final $Res Function(_InstructionEntity) _then;

  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? message = null,
    Object? createdAt = null,
    Object? targetRole = null,
    Object? targetUserId = freezed,
  }) {
    return _then(_InstructionEntity(
      id: null == id ? _self.id : id as String,
      title: null == title ? _self.title : title as String,
      message: null == message ? _self.message : message as String,
      createdAt:
          null == createdAt ? _self.createdAt : createdAt as DateTime,
      targetRole:
          null == targetRole ? _self.targetRole : targetRole as String,
      targetUserId:
          freezed == targetUserId ? _self.targetUserId : targetUserId as String?,
    ));
  }
}

// dart format on
