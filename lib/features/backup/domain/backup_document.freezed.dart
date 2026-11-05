// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BackupDocument {

 DateTime get exportedAt; List<BackupHabit> get habits; List<BackupCheckIn> get checkIns;
/// Create a copy of BackupDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupDocumentCopyWith<BackupDocument> get copyWith => _$BackupDocumentCopyWithImpl<BackupDocument>(this as BackupDocument, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BackupDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupDocument&&(identical(other.exportedAt, _this.exportedAt) || other.exportedAt == _this.exportedAt)&&const DeepCollectionEquality().equals(other.habits, _this.habits)&&const DeepCollectionEquality().equals(other.checkIns, _this.checkIns));
}


@override
int get hashCode {
  final _this = this as BackupDocument;
  return Object.hash(runtimeType,_this.exportedAt,const DeepCollectionEquality().hash(_this.habits),const DeepCollectionEquality().hash(_this.checkIns));
}

@override
String toString() {
  final _this = this as BackupDocument;
  return 'BackupDocument(exportedAt: ${_this.exportedAt}, habits: ${_this.habits}, checkIns: ${_this.checkIns})';
}


}

/// @nodoc
abstract mixin class $BackupDocumentCopyWith<$Res>  {
  factory $BackupDocumentCopyWith(BackupDocument value, $Res Function(BackupDocument) _then) = _$BackupDocumentCopyWithImpl;
@useResult
$Res call({
 DateTime exportedAt, List<BackupHabit> habits, List<BackupCheckIn> checkIns
});




}
/// @nodoc
class _$BackupDocumentCopyWithImpl<$Res>
    implements $BackupDocumentCopyWith<$Res> {
  _$BackupDocumentCopyWithImpl(this._self, this._then);

  final BackupDocument _self;
  final $Res Function(BackupDocument) _then;

/// Create a copy of BackupDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exportedAt = null,Object? habits = null,Object? checkIns = null,}) {
  return _then(BackupDocument(
exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,habits: null == habits ? _self.habits : habits // ignore: cast_nullable_to_non_nullable
as List<BackupHabit>,checkIns: null == checkIns ? _self.checkIns : checkIns // ignore: cast_nullable_to_non_nullable
as List<BackupCheckIn>,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupDocument].
extension BackupDocumentPatterns on BackupDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupDocument value)  $default,){
final _that = this;
switch (_that) {
case _BackupDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupDocument value)?  $default,){
final _that = this;
switch (_that) {
case _BackupDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime exportedAt,  List<BackupHabit> habits,  List<BackupCheckIn> checkIns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupDocument() when $default != null:
return $default(_that.exportedAt,_that.habits,_that.checkIns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime exportedAt,  List<BackupHabit> habits,  List<BackupCheckIn> checkIns)  $default,) {final _that = this;
switch (_that) {
case _BackupDocument():
return $default(_that.exportedAt,_that.habits,_that.checkIns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime exportedAt,  List<BackupHabit> habits,  List<BackupCheckIn> checkIns)?  $default,) {final _that = this;
switch (_that) {
case _BackupDocument() when $default != null:
return $default(_that.exportedAt,_that.habits,_that.checkIns);case _:
  return null;

}
}

}

/// @nodoc


class _BackupDocument extends BackupDocument {
  const _BackupDocument({required this.exportedAt, required  List<BackupHabit> habits, required  List<BackupCheckIn> checkIns}): _habits = habits,_checkIns = checkIns,super._();
  

@override final  DateTime exportedAt;
 final  List<BackupHabit> _habits;
@override List<BackupHabit> get habits {
  if (_habits is EqualUnmodifiableListView) return _habits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_habits);
}

 final  List<BackupCheckIn> _checkIns;
@override List<BackupCheckIn> get checkIns {
  if (_checkIns is EqualUnmodifiableListView) return _checkIns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checkIns);
}


/// Create a copy of BackupDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupDocumentCopyWith<_BackupDocument> get copyWith => __$BackupDocumentCopyWithImpl<_BackupDocument>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupDocument&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&const DeepCollectionEquality().equals(other.habits, _habits)&&const DeepCollectionEquality().equals(other.checkIns, _checkIns));
}


@override
int get hashCode {
    return Object.hash(runtimeType,exportedAt,const DeepCollectionEquality().hash(_habits),const DeepCollectionEquality().hash(_checkIns));
}

@override
String toString() {
    return 'BackupDocument(exportedAt: $exportedAt, habits: $habits, checkIns: $checkIns)';
}


}

/// @nodoc
abstract mixin class _$BackupDocumentCopyWith<$Res> implements $BackupDocumentCopyWith<$Res> {
  factory _$BackupDocumentCopyWith(_BackupDocument value, $Res Function(_BackupDocument) _then) = __$BackupDocumentCopyWithImpl;
@override @useResult
$Res call({
 DateTime exportedAt, List<BackupHabit> habits, List<BackupCheckIn> checkIns
});




}
/// @nodoc
class __$BackupDocumentCopyWithImpl<$Res>
    implements _$BackupDocumentCopyWith<$Res> {
  __$BackupDocumentCopyWithImpl(this._self, this._then);

  final _BackupDocument _self;
  final $Res Function(_BackupDocument) _then;

/// Create a copy of BackupDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exportedAt = null,Object? habits = null,Object? checkIns = null,}) {
  return _then(_BackupDocument(
exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,habits: null == habits ? _self._habits : habits // ignore: cast_nullable_to_non_nullable
as List<BackupHabit>,checkIns: null == checkIns ? _self._checkIns : checkIns // ignore: cast_nullable_to_non_nullable
as List<BackupCheckIn>,
  ));
}


}

// dart format on
