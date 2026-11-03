// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitDraft {

 String get name; HabitIcon get icon; ScheduleMode get mode; Set<int> get weekdays; bool get reminderOn; LocalTime get reminderTime;
/// Create a copy of HabitDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitDraftCopyWith<HabitDraft> get copyWith => _$HabitDraftCopyWithImpl<HabitDraft>(this as HabitDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HabitDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitDraft&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.weekdays, _this.weekdays)&&(identical(other.reminderOn, _this.reminderOn) || other.reminderOn == _this.reminderOn)&&(identical(other.reminderTime, _this.reminderTime) || other.reminderTime == _this.reminderTime));
}


@override
int get hashCode {
  final _this = this as HabitDraft;
  return Object.hash(runtimeType,_this.name,_this.icon,_this.mode,const DeepCollectionEquality().hash(_this.weekdays),_this.reminderOn,_this.reminderTime);
}

@override
String toString() {
  final _this = this as HabitDraft;
  return 'HabitDraft(name: ${_this.name}, icon: ${_this.icon}, mode: ${_this.mode}, weekdays: ${_this.weekdays}, reminderOn: ${_this.reminderOn}, reminderTime: ${_this.reminderTime})';
}


}

/// @nodoc
abstract mixin class $HabitDraftCopyWith<$Res>  {
  factory $HabitDraftCopyWith(HabitDraft value, $Res Function(HabitDraft) _then) = _$HabitDraftCopyWithImpl;
@useResult
$Res call({
 String name, HabitIcon icon, ScheduleMode mode, Set<int> weekdays, bool reminderOn, LocalTime reminderTime
});




}
/// @nodoc
class _$HabitDraftCopyWithImpl<$Res>
    implements $HabitDraftCopyWith<$Res> {
  _$HabitDraftCopyWithImpl(this._self, this._then);

  final HabitDraft _self;
  final $Res Function(HabitDraft) _then;

/// Create a copy of HabitDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? icon = null,Object? mode = null,Object? weekdays = null,Object? reminderOn = null,Object? reminderTime = null,}) {
  return _then(HabitDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as HabitIcon,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ScheduleMode,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as Set<int>,reminderOn: null == reminderOn ? _self.reminderOn : reminderOn // ignore: cast_nullable_to_non_nullable
as bool,reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as LocalTime,
  ));
}

}


/// Adds pattern-matching-related methods to [HabitDraft].
extension HabitDraftPatterns on HabitDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitDraft value)  $default,){
final _that = this;
switch (_that) {
case _HabitDraft():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitDraft value)?  $default,){
final _that = this;
switch (_that) {
case _HabitDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  HabitIcon icon,  ScheduleMode mode,  Set<int> weekdays,  bool reminderOn,  LocalTime reminderTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitDraft() when $default != null:
return $default(_that.name,_that.icon,_that.mode,_that.weekdays,_that.reminderOn,_that.reminderTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  HabitIcon icon,  ScheduleMode mode,  Set<int> weekdays,  bool reminderOn,  LocalTime reminderTime)  $default,) {final _that = this;
switch (_that) {
case _HabitDraft():
return $default(_that.name,_that.icon,_that.mode,_that.weekdays,_that.reminderOn,_that.reminderTime);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  HabitIcon icon,  ScheduleMode mode,  Set<int> weekdays,  bool reminderOn,  LocalTime reminderTime)?  $default,) {final _that = this;
switch (_that) {
case _HabitDraft() when $default != null:
return $default(_that.name,_that.icon,_that.mode,_that.weekdays,_that.reminderOn,_that.reminderTime);case _:
  return null;

}
}

}

/// @nodoc


class _HabitDraft extends HabitDraft {
  const _HabitDraft({required this.name, required this.icon, required this.mode, required  Set<int> weekdays, this.reminderOn = false, this.reminderTime = LocalTime.defaultReminder}): _weekdays = weekdays,super._();
  

@override final  String name;
@override final  HabitIcon icon;
@override final  ScheduleMode mode;
 final  Set<int> _weekdays;
@override Set<int> get weekdays {
  if (_weekdays is EqualUnmodifiableSetView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_weekdays);
}

@override@JsonKey() final  bool reminderOn;
@override@JsonKey() final  LocalTime reminderTime;

/// Create a copy of HabitDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitDraftCopyWith<_HabitDraft> get copyWith => __$HabitDraftCopyWithImpl<_HabitDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.weekdays, _weekdays)&&(identical(other.reminderOn, reminderOn) || other.reminderOn == reminderOn)&&(identical(other.reminderTime, reminderTime) || other.reminderTime == reminderTime));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,icon,mode,const DeepCollectionEquality().hash(_weekdays),reminderOn,reminderTime);
}

@override
String toString() {
    return 'HabitDraft(name: $name, icon: $icon, mode: $mode, weekdays: $weekdays, reminderOn: $reminderOn, reminderTime: $reminderTime)';
}


}

/// @nodoc
abstract mixin class _$HabitDraftCopyWith<$Res> implements $HabitDraftCopyWith<$Res> {
  factory _$HabitDraftCopyWith(_HabitDraft value, $Res Function(_HabitDraft) _then) = __$HabitDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, HabitIcon icon, ScheduleMode mode, Set<int> weekdays, bool reminderOn, LocalTime reminderTime
});




}
/// @nodoc
class __$HabitDraftCopyWithImpl<$Res>
    implements _$HabitDraftCopyWith<$Res> {
  __$HabitDraftCopyWithImpl(this._self, this._then);

  final _HabitDraft _self;
  final $Res Function(_HabitDraft) _then;

/// Create a copy of HabitDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? icon = null,Object? mode = null,Object? weekdays = null,Object? reminderOn = null,Object? reminderTime = null,}) {
  return _then(_HabitDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as HabitIcon,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ScheduleMode,weekdays: null == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as Set<int>,reminderOn: null == reminderOn ? _self.reminderOn : reminderOn // ignore: cast_nullable_to_non_nullable
as bool,reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as LocalTime,
  ));
}


}

// dart format on
