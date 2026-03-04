// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activity_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActivityEntity {
  String get id;
  String get taskId;
  String get action;
  DateTime get timestamp;
  String? get userId;
  String? get taskTitle;

  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ActivityEntityCopyWith<ActivityEntity> get copyWith =>
      _$ActivityEntityCopyWithImpl<ActivityEntity>(
          this as ActivityEntity, _$identity);

  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ActivityEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.action, action) || other.action == action) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.taskTitle, taskTitle) ||
                other.taskTitle == taskTitle));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, taskId, action, timestamp, userId, taskTitle);

  @override
  String toString() {
    return 'ActivityEntity(id: $id, taskId: $taskId, action: $action, timestamp: $timestamp, userId: $userId, taskTitle: $taskTitle)';
  }
}

/// @nodoc
abstract mixin class $ActivityEntityCopyWith<$Res> {
  factory $ActivityEntityCopyWith(
          ActivityEntity value, $Res Function(ActivityEntity) _then) =
      _$ActivityEntityCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String taskId,
    String action,
    DateTime timestamp,
    String? userId,
    String? taskTitle,
  });
}

/// @nodoc
class _$ActivityEntityCopyWithImpl<$Res>
    implements $ActivityEntityCopyWith<$Res> {
  _$ActivityEntityCopyWithImpl(this._self, this._then);

  final ActivityEntity _self;
  final $Res Function(ActivityEntity) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? taskId = null,
    Object? action = null,
    Object? timestamp = null,
    Object? userId = freezed,
    Object? taskTitle = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id ? _self.id : id as String,
      taskId: null == taskId ? _self.taskId : taskId as String,
      action: null == action ? _self.action : action as String,
      timestamp: null == timestamp ? _self.timestamp : timestamp as DateTime,
      userId: freezed == userId ? _self.userId : userId as String?,
      taskTitle: freezed == taskTitle ? _self.taskTitle : taskTitle as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [ActivityEntity].
extension ActivityEntityPatterns on ActivityEntity {
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_ActivityEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ActivityEntity() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_ActivityEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivityEntity():
        return $default(_that);
    }
  }

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_ActivityEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivityEntity() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String taskId, String action,
            DateTime timestamp, String? userId, String? taskTitle)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ActivityEntity() when $default != null:
        return $default(_that.id, _that.taskId, _that.action, _that.timestamp,
            _that.userId, _that.taskTitle);
      case _:
        return orElse();
    }
  }

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String taskId, String action,
            DateTime timestamp, String? userId, String? taskTitle)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivityEntity():
        return $default(_that.id, _that.taskId, _that.action, _that.timestamp,
            _that.userId, _that.taskTitle);
    }
  }

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String taskId, String action,
            DateTime timestamp, String? userId, String? taskTitle)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivityEntity() when $default != null:
        return $default(_that.id, _that.taskId, _that.action, _that.timestamp,
            _that.userId, _that.taskTitle);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ActivityEntity implements ActivityEntity {
  const _ActivityEntity({
    required this.id,
    required this.taskId,
    required this.action,
    required this.timestamp,
    this.userId,
    this.taskTitle,
  });

  factory _ActivityEntity.fromJson(Map<String, dynamic> json) =>
      _$ActivityEntityFromJson(json);

  @override
  final String id;
  @override
  final String taskId;
  @override
  final String action;
  @override
  final DateTime timestamp;
  @override
  final String? userId;
  @override
  final String? taskTitle;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ActivityEntityCopyWith<_ActivityEntity> get copyWith =>
      __$ActivityEntityCopyWithImpl<_ActivityEntity>(this, _$identity);

  @override
  Map<String, dynamic> toJson() => _$ActivityEntityToJson(this);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ActivityEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.action, action) || other.action == action) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.taskTitle, taskTitle) ||
                other.taskTitle == taskTitle));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, taskId, action, timestamp, userId, taskTitle);

  @override
  String toString() {
    return 'ActivityEntity(id: $id, taskId: $taskId, action: $action, timestamp: $timestamp, userId: $userId, taskTitle: $taskTitle)';
  }
}

/// @nodoc
abstract mixin class _$ActivityEntityCopyWith<$Res>
    implements $ActivityEntityCopyWith<$Res> {
  factory _$ActivityEntityCopyWith(
          _ActivityEntity value, $Res Function(_ActivityEntity) _then) =
      __$ActivityEntityCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String taskId,
    String action,
    DateTime timestamp,
    String? userId,
    String? taskTitle,
  });
}

/// @nodoc
class __$ActivityEntityCopyWithImpl<$Res>
    implements _$ActivityEntityCopyWith<$Res> {
  __$ActivityEntityCopyWithImpl(this._self, this._then);

  final _ActivityEntity _self;
  final $Res Function(_ActivityEntity) _then;

  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? taskId = null,
    Object? action = null,
    Object? timestamp = null,
    Object? userId = freezed,
    Object? taskTitle = freezed,
  }) {
    return _then(_ActivityEntity(
      id: null == id ? _self.id : id as String,
      taskId: null == taskId ? _self.taskId : taskId as String,
      action: null == action ? _self.action : action as String,
      timestamp: null == timestamp ? _self.timestamp : timestamp as DateTime,
      userId: freezed == userId ? _self.userId : userId as String?,
      taskTitle: freezed == taskTitle ? _self.taskTitle : taskTitle as String?,
    ));
  }
}

// dart format on
