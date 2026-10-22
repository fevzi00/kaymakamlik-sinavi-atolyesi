// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'learning_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LearningEvent {

 String get id; String get user_id; String get object_id; String get module_type; DateTime get created_at; int get duration_ms; bool get is_correct; double get score; Map<String, dynamic>? get meta;
/// Create a copy of LearningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LearningEventCopyWith<LearningEvent> get copyWith => _$LearningEventCopyWithImpl<LearningEvent>(this as LearningEvent, _$identity);

  /// Serializes this LearningEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LearningEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LearningEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.user_id, _this.user_id) || other.user_id == _this.user_id)&&(identical(other.object_id, _this.object_id) || other.object_id == _this.object_id)&&(identical(other.module_type, _this.module_type) || other.module_type == _this.module_type)&&(identical(other.created_at, _this.created_at) || other.created_at == _this.created_at)&&(identical(other.duration_ms, _this.duration_ms) || other.duration_ms == _this.duration_ms)&&(identical(other.is_correct, _this.is_correct) || other.is_correct == _this.is_correct)&&(identical(other.score, _this.score) || other.score == _this.score)&&const DeepCollectionEquality().equals(other.meta, _this.meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LearningEvent;
  return Object.hash(runtimeType,_this.id,_this.user_id,_this.object_id,_this.module_type,_this.created_at,_this.duration_ms,_this.is_correct,_this.score,const DeepCollectionEquality().hash(_this.meta));
}

@override
String toString() {
  final _this = this as LearningEvent;
  return 'LearningEvent(id: ${_this.id}, user_id: ${_this.user_id}, object_id: ${_this.object_id}, module_type: ${_this.module_type}, created_at: ${_this.created_at}, duration_ms: ${_this.duration_ms}, is_correct: ${_this.is_correct}, score: ${_this.score}, meta: ${_this.meta})';
}


}

/// @nodoc
abstract mixin class $LearningEventCopyWith<$Res>  {
  factory $LearningEventCopyWith(LearningEvent value, $Res Function(LearningEvent) _then) = _$LearningEventCopyWithImpl;
@useResult
$Res call({
 String id, String user_id, String object_id, String module_type, DateTime created_at, int duration_ms, bool is_correct, double score, Map<String, dynamic>? meta
});




}
/// @nodoc
class _$LearningEventCopyWithImpl<$Res>
    implements $LearningEventCopyWith<$Res> {
  _$LearningEventCopyWithImpl(this._self, this._then);

  final LearningEvent _self;
  final $Res Function(LearningEvent) _then;

/// Create a copy of LearningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? user_id = null,Object? object_id = null,Object? module_type = null,Object? created_at = null,Object? duration_ms = null,Object? is_correct = null,Object? score = null,Object? meta = freezed,}) {
  return _then(LearningEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,user_id: null == user_id ? _self.user_id : user_id // ignore: cast_nullable_to_non_nullable
as String,object_id: null == object_id ? _self.object_id : object_id // ignore: cast_nullable_to_non_nullable
as String,module_type: null == module_type ? _self.module_type : module_type // ignore: cast_nullable_to_non_nullable
as String,created_at: null == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime,duration_ms: null == duration_ms ? _self.duration_ms : duration_ms // ignore: cast_nullable_to_non_nullable
as int,is_correct: null == is_correct ? _self.is_correct : is_correct // ignore: cast_nullable_to_non_nullable
as bool,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [LearningEvent].
extension LearningEventPatterns on LearningEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LearningEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LearningEvent() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LearningEvent value)  $default,){
final _that = this;
switch (_that) {
case _LearningEvent():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LearningEvent value)?  $default,){
final _that = this;
switch (_that) {
case _LearningEvent() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String user_id,  String object_id,  String module_type,  DateTime created_at,  int duration_ms,  bool is_correct,  double score,  Map<String, dynamic>? meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LearningEvent() when $default != null:
return $default(_that.id,_that.user_id,_that.object_id,_that.module_type,_that.created_at,_that.duration_ms,_that.is_correct,_that.score,_that.meta);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String user_id,  String object_id,  String module_type,  DateTime created_at,  int duration_ms,  bool is_correct,  double score,  Map<String, dynamic>? meta)  $default,) {final _that = this;
switch (_that) {
case _LearningEvent():
return $default(_that.id,_that.user_id,_that.object_id,_that.module_type,_that.created_at,_that.duration_ms,_that.is_correct,_that.score,_that.meta);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String user_id,  String object_id,  String module_type,  DateTime created_at,  int duration_ms,  bool is_correct,  double score,  Map<String, dynamic>? meta)?  $default,) {final _that = this;
switch (_that) {
case _LearningEvent() when $default != null:
return $default(_that.id,_that.user_id,_that.object_id,_that.module_type,_that.created_at,_that.duration_ms,_that.is_correct,_that.score,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LearningEvent extends LearningEvent {
  const _LearningEvent({required this.id, required this.user_id, required this.object_id, required this.module_type, required this.created_at, required this.duration_ms, required this.is_correct, required this.score,  Map<String, dynamic>? meta}): _meta = meta,super._();
  factory _LearningEvent.fromJson(Map<String, dynamic> json) => _$LearningEventFromJson(json);

@override final  String id;
@override final  String user_id;
@override final  String object_id;
@override final  String module_type;
@override final  DateTime created_at;
@override final  int duration_ms;
@override final  bool is_correct;
@override final  double score;
 final  Map<String, dynamic>? _meta;
@override Map<String, dynamic>? get meta {
  final value = _meta;
  if (value == null) return null;
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of LearningEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LearningEventCopyWith<_LearningEvent> get copyWith => __$LearningEventCopyWithImpl<_LearningEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LearningEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LearningEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.user_id, user_id) || other.user_id == user_id)&&(identical(other.object_id, object_id) || other.object_id == object_id)&&(identical(other.module_type, module_type) || other.module_type == module_type)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.duration_ms, duration_ms) || other.duration_ms == duration_ms)&&(identical(other.is_correct, is_correct) || other.is_correct == is_correct)&&(identical(other.score, score) || other.score == score)&&const DeepCollectionEquality().equals(other.meta, _meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,user_id,object_id,module_type,created_at,duration_ms,is_correct,score,const DeepCollectionEquality().hash(_meta));
}

@override
String toString() {
    return 'LearningEvent(id: $id, user_id: $user_id, object_id: $object_id, module_type: $module_type, created_at: $created_at, duration_ms: $duration_ms, is_correct: $is_correct, score: $score, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$LearningEventCopyWith<$Res> implements $LearningEventCopyWith<$Res> {
  factory _$LearningEventCopyWith(_LearningEvent value, $Res Function(_LearningEvent) _then) = __$LearningEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String user_id, String object_id, String module_type, DateTime created_at, int duration_ms, bool is_correct, double score, Map<String, dynamic>? meta
});




}
/// @nodoc
class __$LearningEventCopyWithImpl<$Res>
    implements _$LearningEventCopyWith<$Res> {
  __$LearningEventCopyWithImpl(this._self, this._then);

  final _LearningEvent _self;
  final $Res Function(_LearningEvent) _then;

/// Create a copy of LearningEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? user_id = null,Object? object_id = null,Object? module_type = null,Object? created_at = null,Object? duration_ms = null,Object? is_correct = null,Object? score = null,Object? meta = freezed,}) {
  return _then(_LearningEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,user_id: null == user_id ? _self.user_id : user_id // ignore: cast_nullable_to_non_nullable
as String,object_id: null == object_id ? _self.object_id : object_id // ignore: cast_nullable_to_non_nullable
as String,module_type: null == module_type ? _self.module_type : module_type // ignore: cast_nullable_to_non_nullable
as String,created_at: null == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime,duration_ms: null == duration_ms ? _self.duration_ms : duration_ms // ignore: cast_nullable_to_non_nullable
as int,is_correct: null == is_correct ? _self.is_correct : is_correct // ignore: cast_nullable_to_non_nullable
as bool,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,meta: freezed == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
