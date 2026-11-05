// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingViewState {

 OnboardingStep get step;/// Whether the Notifications step is part of the flow on this device.
 bool get showNotifications;/// The 1-based position of [step] among the shown steps.
 int get position;/// The number of steps shown: 3 or 4.
 int get total;/// The flow ended (finished or skipped): the screen opens Today.
 bool get finished;
/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingViewStateCopyWith<OnboardingViewState> get copyWith => _$OnboardingViewStateCopyWithImpl<OnboardingViewState>(this as OnboardingViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingViewState&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.showNotifications, _this.showNotifications) || other.showNotifications == _this.showNotifications)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.finished, _this.finished) || other.finished == _this.finished));
}


@override
int get hashCode {
  final _this = this as OnboardingViewState;
  return Object.hash(runtimeType,_this.step,_this.showNotifications,_this.position,_this.total,_this.finished);
}

@override
String toString() {
  final _this = this as OnboardingViewState;
  return 'OnboardingViewState(step: ${_this.step}, showNotifications: ${_this.showNotifications}, position: ${_this.position}, total: ${_this.total}, finished: ${_this.finished})';
}


}

/// @nodoc
abstract mixin class $OnboardingViewStateCopyWith<$Res>  {
  factory $OnboardingViewStateCopyWith(OnboardingViewState value, $Res Function(OnboardingViewState) _then) = _$OnboardingViewStateCopyWithImpl;
@useResult
$Res call({
 OnboardingStep step, bool showNotifications, int position, int total, bool finished
});




}
/// @nodoc
class _$OnboardingViewStateCopyWithImpl<$Res>
    implements $OnboardingViewStateCopyWith<$Res> {
  _$OnboardingViewStateCopyWithImpl(this._self, this._then);

  final OnboardingViewState _self;
  final $Res Function(OnboardingViewState) _then;

/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? showNotifications = null,Object? position = null,Object? total = null,Object? finished = null,}) {
  return _then(OnboardingViewState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as OnboardingStep,showNotifications: null == showNotifications ? _self.showNotifications : showNotifications // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingViewState].
extension OnboardingViewStatePatterns on OnboardingViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingViewState value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingViewState value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OnboardingStep step,  bool showNotifications,  int position,  int total,  bool finished)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingViewState() when $default != null:
return $default(_that.step,_that.showNotifications,_that.position,_that.total,_that.finished);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OnboardingStep step,  bool showNotifications,  int position,  int total,  bool finished)  $default,) {final _that = this;
switch (_that) {
case _OnboardingViewState():
return $default(_that.step,_that.showNotifications,_that.position,_that.total,_that.finished);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OnboardingStep step,  bool showNotifications,  int position,  int total,  bool finished)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingViewState() when $default != null:
return $default(_that.step,_that.showNotifications,_that.position,_that.total,_that.finished);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingViewState implements OnboardingViewState {
  const _OnboardingViewState({required this.step, required this.showNotifications, required this.position, required this.total, required this.finished});
  

@override final  OnboardingStep step;
/// Whether the Notifications step is part of the flow on this device.
@override final  bool showNotifications;
/// The 1-based position of [step] among the shown steps.
@override final  int position;
/// The number of steps shown: 3 or 4.
@override final  int total;
/// The flow ended (finished or skipped): the screen opens Today.
@override final  bool finished;

/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingViewStateCopyWith<_OnboardingViewState> get copyWith => __$OnboardingViewStateCopyWithImpl<_OnboardingViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingViewState&&(identical(other.step, step) || other.step == step)&&(identical(other.showNotifications, showNotifications) || other.showNotifications == showNotifications)&&(identical(other.position, position) || other.position == position)&&(identical(other.total, total) || other.total == total)&&(identical(other.finished, finished) || other.finished == finished));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,showNotifications,position,total,finished);
}

@override
String toString() {
    return 'OnboardingViewState(step: $step, showNotifications: $showNotifications, position: $position, total: $total, finished: $finished)';
}


}

/// @nodoc
abstract mixin class _$OnboardingViewStateCopyWith<$Res> implements $OnboardingViewStateCopyWith<$Res> {
  factory _$OnboardingViewStateCopyWith(_OnboardingViewState value, $Res Function(_OnboardingViewState) _then) = __$OnboardingViewStateCopyWithImpl;
@override @useResult
$Res call({
 OnboardingStep step, bool showNotifications, int position, int total, bool finished
});




}
/// @nodoc
class __$OnboardingViewStateCopyWithImpl<$Res>
    implements _$OnboardingViewStateCopyWith<$Res> {
  __$OnboardingViewStateCopyWithImpl(this._self, this._then);

  final _OnboardingViewState _self;
  final $Res Function(_OnboardingViewState) _then;

/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? showNotifications = null,Object? position = null,Object? total = null,Object? finished = null,}) {
  return _then(_OnboardingViewState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as OnboardingStep,showNotifications: null == showNotifications ? _self.showNotifications : showNotifications // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
