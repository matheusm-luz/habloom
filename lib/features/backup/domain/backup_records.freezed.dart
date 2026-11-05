// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_records.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BackupHabit {

 String get id; DateTime get createdAt; DateTime get updatedAt; String get name; String get iconKey; String get scheduleType; int get weekdaysMask; LocalDate get startDate; int get sortOrder; DateTime? get deletedAt; DateTime? get archivedAt; LocalTime? get reminderTime;
/// Create a copy of BackupHabit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupHabitCopyWith<BackupHabit> get copyWith => _$BackupHabitCopyWithImpl<BackupHabit>(this as BackupHabit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BackupHabit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupHabit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.iconKey, _this.iconKey) || other.iconKey == _this.iconKey)&&(identical(other.scheduleType, _this.scheduleType) || other.scheduleType == _this.scheduleType)&&(identical(other.weekdaysMask, _this.weekdaysMask) || other.weekdaysMask == _this.weekdaysMask)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.archivedAt, _this.archivedAt) || other.archivedAt == _this.archivedAt)&&(identical(other.reminderTime, _this.reminderTime) || other.reminderTime == _this.reminderTime));
}


@override
int get hashCode {
  final _this = this as BackupHabit;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.updatedAt,_this.name,_this.iconKey,_this.scheduleType,_this.weekdaysMask,_this.startDate,_this.sortOrder,_this.deletedAt,_this.archivedAt,_this.reminderTime);
}

@override
String toString() {
  final _this = this as BackupHabit;
  return 'BackupHabit(id: ${_this.id}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, name: ${_this.name}, iconKey: ${_this.iconKey}, scheduleType: ${_this.scheduleType}, weekdaysMask: ${_this.weekdaysMask}, startDate: ${_this.startDate}, sortOrder: ${_this.sortOrder}, deletedAt: ${_this.deletedAt}, archivedAt: ${_this.archivedAt}, reminderTime: ${_this.reminderTime})';
}


}

/// @nodoc
abstract mixin class $BackupHabitCopyWith<$Res>  {
  factory $BackupHabitCopyWith(BackupHabit value, $Res Function(BackupHabit) _then) = _$BackupHabitCopyWithImpl;
@useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, String name, String iconKey, String scheduleType, int weekdaysMask, LocalDate startDate, int sortOrder, DateTime? deletedAt, DateTime? archivedAt, LocalTime? reminderTime
});




}
/// @nodoc
class _$BackupHabitCopyWithImpl<$Res>
    implements $BackupHabitCopyWith<$Res> {
  _$BackupHabitCopyWithImpl(this._self, this._then);

  final BackupHabit _self;
  final $Res Function(BackupHabit) _then;

/// Create a copy of BackupHabit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? name = null,Object? iconKey = null,Object? scheduleType = null,Object? weekdaysMask = null,Object? startDate = null,Object? sortOrder = null,Object? deletedAt = freezed,Object? archivedAt = freezed,Object? reminderTime = freezed,}) {
  return _then(BackupHabit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,iconKey: null == iconKey ? _self.iconKey : iconKey // ignore: cast_nullable_to_non_nullable
as String,scheduleType: null == scheduleType ? _self.scheduleType : scheduleType // ignore: cast_nullable_to_non_nullable
as String,weekdaysMask: null == weekdaysMask ? _self.weekdaysMask : weekdaysMask // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as LocalDate,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTime: freezed == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as LocalTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupHabit].
extension BackupHabitPatterns on BackupHabit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupHabit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupHabit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupHabit value)  $default,){
final _that = this;
switch (_that) {
case _BackupHabit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupHabit value)?  $default,){
final _that = this;
switch (_that) {
case _BackupHabit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  String name,  String iconKey,  String scheduleType,  int weekdaysMask,  LocalDate startDate,  int sortOrder,  DateTime? deletedAt,  DateTime? archivedAt,  LocalTime? reminderTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupHabit() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.name,_that.iconKey,_that.scheduleType,_that.weekdaysMask,_that.startDate,_that.sortOrder,_that.deletedAt,_that.archivedAt,_that.reminderTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  String name,  String iconKey,  String scheduleType,  int weekdaysMask,  LocalDate startDate,  int sortOrder,  DateTime? deletedAt,  DateTime? archivedAt,  LocalTime? reminderTime)  $default,) {final _that = this;
switch (_that) {
case _BackupHabit():
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.name,_that.iconKey,_that.scheduleType,_that.weekdaysMask,_that.startDate,_that.sortOrder,_that.deletedAt,_that.archivedAt,_that.reminderTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime createdAt,  DateTime updatedAt,  String name,  String iconKey,  String scheduleType,  int weekdaysMask,  LocalDate startDate,  int sortOrder,  DateTime? deletedAt,  DateTime? archivedAt,  LocalTime? reminderTime)?  $default,) {final _that = this;
switch (_that) {
case _BackupHabit() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.name,_that.iconKey,_that.scheduleType,_that.weekdaysMask,_that.startDate,_that.sortOrder,_that.deletedAt,_that.archivedAt,_that.reminderTime);case _:
  return null;

}
}

}

/// @nodoc


class _BackupHabit extends BackupHabit {
  const _BackupHabit({required this.id, required this.createdAt, required this.updatedAt, required this.name, required this.iconKey, required this.scheduleType, required this.weekdaysMask, required this.startDate, required this.sortOrder, this.deletedAt, this.archivedAt, this.reminderTime}): super._();
  

@override final  String id;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String name;
@override final  String iconKey;
@override final  String scheduleType;
@override final  int weekdaysMask;
@override final  LocalDate startDate;
@override final  int sortOrder;
@override final  DateTime? deletedAt;
@override final  DateTime? archivedAt;
@override final  LocalTime? reminderTime;

/// Create a copy of BackupHabit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupHabitCopyWith<_BackupHabit> get copyWith => __$BackupHabitCopyWithImpl<_BackupHabit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupHabit&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.name, name) || other.name == name)&&(identical(other.iconKey, iconKey) || other.iconKey == iconKey)&&(identical(other.scheduleType, scheduleType) || other.scheduleType == scheduleType)&&(identical(other.weekdaysMask, weekdaysMask) || other.weekdaysMask == weekdaysMask)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt)&&(identical(other.reminderTime, reminderTime) || other.reminderTime == reminderTime));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,updatedAt,name,iconKey,scheduleType,weekdaysMask,startDate,sortOrder,deletedAt,archivedAt,reminderTime);
}

@override
String toString() {
    return 'BackupHabit(id: $id, createdAt: $createdAt, updatedAt: $updatedAt, name: $name, iconKey: $iconKey, scheduleType: $scheduleType, weekdaysMask: $weekdaysMask, startDate: $startDate, sortOrder: $sortOrder, deletedAt: $deletedAt, archivedAt: $archivedAt, reminderTime: $reminderTime)';
}


}

/// @nodoc
abstract mixin class _$BackupHabitCopyWith<$Res> implements $BackupHabitCopyWith<$Res> {
  factory _$BackupHabitCopyWith(_BackupHabit value, $Res Function(_BackupHabit) _then) = __$BackupHabitCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, String name, String iconKey, String scheduleType, int weekdaysMask, LocalDate startDate, int sortOrder, DateTime? deletedAt, DateTime? archivedAt, LocalTime? reminderTime
});




}
/// @nodoc
class __$BackupHabitCopyWithImpl<$Res>
    implements _$BackupHabitCopyWith<$Res> {
  __$BackupHabitCopyWithImpl(this._self, this._then);

  final _BackupHabit _self;
  final $Res Function(_BackupHabit) _then;

/// Create a copy of BackupHabit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? name = null,Object? iconKey = null,Object? scheduleType = null,Object? weekdaysMask = null,Object? startDate = null,Object? sortOrder = null,Object? deletedAt = freezed,Object? archivedAt = freezed,Object? reminderTime = freezed,}) {
  return _then(_BackupHabit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,iconKey: null == iconKey ? _self.iconKey : iconKey // ignore: cast_nullable_to_non_nullable
as String,scheduleType: null == scheduleType ? _self.scheduleType : scheduleType // ignore: cast_nullable_to_non_nullable
as String,weekdaysMask: null == weekdaysMask ? _self.weekdaysMask : weekdaysMask // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as LocalDate,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTime: freezed == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as LocalTime?,
  ));
}


}

/// @nodoc
mixin _$BackupCheckIn {

 String get id; DateTime get createdAt; DateTime get updatedAt; String get habitId; LocalDate get date; DateTime get completedAt; DateTime? get deletedAt;
/// Create a copy of BackupCheckIn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupCheckInCopyWith<BackupCheckIn> get copyWith => _$BackupCheckInCopyWithImpl<BackupCheckIn>(this as BackupCheckIn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BackupCheckIn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupCheckIn&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.habitId, _this.habitId) || other.habitId == _this.habitId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}


@override
int get hashCode {
  final _this = this as BackupCheckIn;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.updatedAt,_this.habitId,_this.date,_this.completedAt,_this.deletedAt);
}

@override
String toString() {
  final _this = this as BackupCheckIn;
  return 'BackupCheckIn(id: ${_this.id}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, habitId: ${_this.habitId}, date: ${_this.date}, completedAt: ${_this.completedAt}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $BackupCheckInCopyWith<$Res>  {
  factory $BackupCheckInCopyWith(BackupCheckIn value, $Res Function(BackupCheckIn) _then) = _$BackupCheckInCopyWithImpl;
@useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, String habitId, LocalDate date, DateTime completedAt, DateTime? deletedAt
});




}
/// @nodoc
class _$BackupCheckInCopyWithImpl<$Res>
    implements $BackupCheckInCopyWith<$Res> {
  _$BackupCheckInCopyWithImpl(this._self, this._then);

  final BackupCheckIn _self;
  final $Res Function(BackupCheckIn) _then;

/// Create a copy of BackupCheckIn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? habitId = null,Object? date = null,Object? completedAt = null,Object? deletedAt = freezed,}) {
  return _then(BackupCheckIn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,habitId: null == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LocalDate,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupCheckIn].
extension BackupCheckInPatterns on BackupCheckIn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupCheckIn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupCheckIn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupCheckIn value)  $default,){
final _that = this;
switch (_that) {
case _BackupCheckIn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupCheckIn value)?  $default,){
final _that = this;
switch (_that) {
case _BackupCheckIn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  String habitId,  LocalDate date,  DateTime completedAt,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupCheckIn() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.habitId,_that.date,_that.completedAt,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  String habitId,  LocalDate date,  DateTime completedAt,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _BackupCheckIn():
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.habitId,_that.date,_that.completedAt,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime createdAt,  DateTime updatedAt,  String habitId,  LocalDate date,  DateTime completedAt,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _BackupCheckIn() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.habitId,_that.date,_that.completedAt,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc


class _BackupCheckIn extends BackupCheckIn {
  const _BackupCheckIn({required this.id, required this.createdAt, required this.updatedAt, required this.habitId, required this.date, required this.completedAt, this.deletedAt}): super._();
  

@override final  String id;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String habitId;
@override final  LocalDate date;
@override final  DateTime completedAt;
@override final  DateTime? deletedAt;

/// Create a copy of BackupCheckIn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupCheckInCopyWith<_BackupCheckIn> get copyWith => __$BackupCheckInCopyWithImpl<_BackupCheckIn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupCheckIn&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.habitId, habitId) || other.habitId == habitId)&&(identical(other.date, date) || other.date == date)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,updatedAt,habitId,date,completedAt,deletedAt);
}

@override
String toString() {
    return 'BackupCheckIn(id: $id, createdAt: $createdAt, updatedAt: $updatedAt, habitId: $habitId, date: $date, completedAt: $completedAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$BackupCheckInCopyWith<$Res> implements $BackupCheckInCopyWith<$Res> {
  factory _$BackupCheckInCopyWith(_BackupCheckIn value, $Res Function(_BackupCheckIn) _then) = __$BackupCheckInCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, String habitId, LocalDate date, DateTime completedAt, DateTime? deletedAt
});




}
/// @nodoc
class __$BackupCheckInCopyWithImpl<$Res>
    implements _$BackupCheckInCopyWith<$Res> {
  __$BackupCheckInCopyWithImpl(this._self, this._then);

  final _BackupCheckIn _self;
  final $Res Function(_BackupCheckIn) _then;

/// Create a copy of BackupCheckIn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? habitId = null,Object? date = null,Object? completedAt = null,Object? deletedAt = freezed,}) {
  return _then(_BackupCheckIn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,habitId: null == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LocalDate,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
