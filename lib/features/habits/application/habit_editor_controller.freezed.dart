// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_editor_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitEditorState {

/// The values the form opened with (or last saved).
 HabitDraft get initial; HabitDraft get draft;/// Whether the user has edited the name field.
 bool get nameTouched; bool get isArchived; bool get isNew;
/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitEditorStateCopyWith<HabitEditorState> get copyWith => _$HabitEditorStateCopyWithImpl<HabitEditorState>(this as HabitEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HabitEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitEditorState&&(identical(other.initial, _this.initial) || other.initial == _this.initial)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.nameTouched, _this.nameTouched) || other.nameTouched == _this.nameTouched)&&(identical(other.isArchived, _this.isArchived) || other.isArchived == _this.isArchived)&&(identical(other.isNew, _this.isNew) || other.isNew == _this.isNew));
}


@override
int get hashCode {
  final _this = this as HabitEditorState;
  return Object.hash(runtimeType,_this.initial,_this.draft,_this.nameTouched,_this.isArchived,_this.isNew);
}

@override
String toString() {
  final _this = this as HabitEditorState;
  return 'HabitEditorState(initial: ${_this.initial}, draft: ${_this.draft}, nameTouched: ${_this.nameTouched}, isArchived: ${_this.isArchived}, isNew: ${_this.isNew})';
}


}

/// @nodoc
abstract mixin class $HabitEditorStateCopyWith<$Res>  {
  factory $HabitEditorStateCopyWith(HabitEditorState value, $Res Function(HabitEditorState) _then) = _$HabitEditorStateCopyWithImpl;
@useResult
$Res call({
 HabitDraft initial, HabitDraft draft, bool nameTouched, bool isArchived, bool isNew
});


$HabitDraftCopyWith<$Res> get initial;$HabitDraftCopyWith<$Res> get draft;

}
/// @nodoc
class _$HabitEditorStateCopyWithImpl<$Res>
    implements $HabitEditorStateCopyWith<$Res> {
  _$HabitEditorStateCopyWithImpl(this._self, this._then);

  final HabitEditorState _self;
  final $Res Function(HabitEditorState) _then;

/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? initial = null,Object? draft = null,Object? nameTouched = null,Object? isArchived = null,Object? isNew = null,}) {
  return _then(HabitEditorState(
initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as HabitDraft,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as HabitDraft,nameTouched: null == nameTouched ? _self.nameTouched : nameTouched // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HabitDraftCopyWith<$Res> get initial {
  
  return $HabitDraftCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HabitDraftCopyWith<$Res> get draft {
  
  return $HabitDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}


/// Adds pattern-matching-related methods to [HabitEditorState].
extension HabitEditorStatePatterns on HabitEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitEditorState value)  $default,){
final _that = this;
switch (_that) {
case _HabitEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _HabitEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HabitDraft initial,  HabitDraft draft,  bool nameTouched,  bool isArchived,  bool isNew)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitEditorState() when $default != null:
return $default(_that.initial,_that.draft,_that.nameTouched,_that.isArchived,_that.isNew);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HabitDraft initial,  HabitDraft draft,  bool nameTouched,  bool isArchived,  bool isNew)  $default,) {final _that = this;
switch (_that) {
case _HabitEditorState():
return $default(_that.initial,_that.draft,_that.nameTouched,_that.isArchived,_that.isNew);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HabitDraft initial,  HabitDraft draft,  bool nameTouched,  bool isArchived,  bool isNew)?  $default,) {final _that = this;
switch (_that) {
case _HabitEditorState() when $default != null:
return $default(_that.initial,_that.draft,_that.nameTouched,_that.isArchived,_that.isNew);case _:
  return null;

}
}

}

/// @nodoc


class _HabitEditorState extends HabitEditorState {
  const _HabitEditorState({required this.initial, required this.draft, required this.nameTouched, required this.isArchived, required this.isNew}): super._();
  

/// The values the form opened with (or last saved).
@override final  HabitDraft initial;
@override final  HabitDraft draft;
/// Whether the user has edited the name field.
@override final  bool nameTouched;
@override final  bool isArchived;
@override final  bool isNew;

/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitEditorStateCopyWith<_HabitEditorState> get copyWith => __$HabitEditorStateCopyWithImpl<_HabitEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitEditorState&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.nameTouched, nameTouched) || other.nameTouched == nameTouched)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.isNew, isNew) || other.isNew == isNew));
}


@override
int get hashCode {
    return Object.hash(runtimeType,initial,draft,nameTouched,isArchived,isNew);
}

@override
String toString() {
    return 'HabitEditorState(initial: $initial, draft: $draft, nameTouched: $nameTouched, isArchived: $isArchived, isNew: $isNew)';
}


}

/// @nodoc
abstract mixin class _$HabitEditorStateCopyWith<$Res> implements $HabitEditorStateCopyWith<$Res> {
  factory _$HabitEditorStateCopyWith(_HabitEditorState value, $Res Function(_HabitEditorState) _then) = __$HabitEditorStateCopyWithImpl;
@override @useResult
$Res call({
 HabitDraft initial, HabitDraft draft, bool nameTouched, bool isArchived, bool isNew
});


@override $HabitDraftCopyWith<$Res> get initial;@override $HabitDraftCopyWith<$Res> get draft;

}
/// @nodoc
class __$HabitEditorStateCopyWithImpl<$Res>
    implements _$HabitEditorStateCopyWith<$Res> {
  __$HabitEditorStateCopyWithImpl(this._self, this._then);

  final _HabitEditorState _self;
  final $Res Function(_HabitEditorState) _then;

/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? initial = null,Object? draft = null,Object? nameTouched = null,Object? isArchived = null,Object? isNew = null,}) {
  return _then(_HabitEditorState(
initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as HabitDraft,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as HabitDraft,nameTouched: null == nameTouched ? _self.nameTouched : nameTouched // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HabitDraftCopyWith<$Res> get initial {
  
  return $HabitDraftCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}/// Create a copy of HabitEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HabitDraftCopyWith<$Res> get draft {
  
  return $HabitDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

// dart format on
