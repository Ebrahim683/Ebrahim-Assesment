// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesState {

 List<Notice> get notices; NoticeFilter get filter; String? get selectedCategory; String? get expandedNoticeId; Set<String> get inFlightReadIds; bool get isMarkingAllRead; bool get isNextRequestArmed; Failure? get error;
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesStateCopyWith<NoticesState> get copyWith => _$NoticesStateCopyWithImpl<NoticesState>(this as NoticesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesState&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.selectedCategory, _this.selectedCategory) || other.selectedCategory == _this.selectedCategory)&&(identical(other.expandedNoticeId, _this.expandedNoticeId) || other.expandedNoticeId == _this.expandedNoticeId)&&const DeepCollectionEquality().equals(other.inFlightReadIds, _this.inFlightReadIds)&&(identical(other.isMarkingAllRead, _this.isMarkingAllRead) || other.isMarkingAllRead == _this.isMarkingAllRead)&&(identical(other.isNextRequestArmed, _this.isNextRequestArmed) || other.isNextRequestArmed == _this.isNextRequestArmed)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as NoticesState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notices),_this.filter,_this.selectedCategory,_this.expandedNoticeId,const DeepCollectionEquality().hash(_this.inFlightReadIds),_this.isMarkingAllRead,_this.isNextRequestArmed,_this.error);
}

@override
String toString() {
  final _this = this as NoticesState;
  return 'NoticesState(notices: ${_this.notices}, filter: ${_this.filter}, selectedCategory: ${_this.selectedCategory}, expandedNoticeId: ${_this.expandedNoticeId}, inFlightReadIds: ${_this.inFlightReadIds}, isMarkingAllRead: ${_this.isMarkingAllRead}, isNextRequestArmed: ${_this.isNextRequestArmed}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $NoticesStateCopyWith<$Res>  {
  factory $NoticesStateCopyWith(NoticesState value, $Res Function(NoticesState) _then) = _$NoticesStateCopyWithImpl;
@useResult
$Res call({
 List<Notice> notices, NoticeFilter filter, String? selectedCategory, String? expandedNoticeId, Set<String> inFlightReadIds, bool isMarkingAllRead, bool isNextRequestArmed, Failure? error
});


$FailureCopyWith<$Res>? get error;

}
/// @nodoc
class _$NoticesStateCopyWithImpl<$Res>
    implements $NoticesStateCopyWith<$Res> {
  _$NoticesStateCopyWithImpl(this._self, this._then);

  final NoticesState _self;
  final $Res Function(NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notices = null,Object? filter = null,Object? selectedCategory = freezed,Object? expandedNoticeId = freezed,Object? inFlightReadIds = null,Object? isMarkingAllRead = null,Object? isNextRequestArmed = null,Object? error = freezed,}) {
  return _then(NoticesState(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String?,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,inFlightReadIds: null == inFlightReadIds ? _self.inFlightReadIds : inFlightReadIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isMarkingAllRead: null == isMarkingAllRead ? _self.isMarkingAllRead : isMarkingAllRead // ignore: cast_nullable_to_non_nullable
as bool,isNextRequestArmed: null == isNextRequestArmed ? _self.isNextRequestArmed : isNextRequestArmed // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoticesState].
extension NoticesStatePatterns on NoticesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> notices,  NoticeFilter filter,  String? selectedCategory,  String? expandedNoticeId,  Set<String> inFlightReadIds,  bool isMarkingAllRead,  bool isNextRequestArmed,  Failure? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.notices,_that.filter,_that.selectedCategory,_that.expandedNoticeId,_that.inFlightReadIds,_that.isMarkingAllRead,_that.isNextRequestArmed,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> notices,  NoticeFilter filter,  String? selectedCategory,  String? expandedNoticeId,  Set<String> inFlightReadIds,  bool isMarkingAllRead,  bool isNextRequestArmed,  Failure? error)  $default,) {final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that.notices,_that.filter,_that.selectedCategory,_that.expandedNoticeId,_that.inFlightReadIds,_that.isMarkingAllRead,_that.isNextRequestArmed,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> notices,  NoticeFilter filter,  String? selectedCategory,  String? expandedNoticeId,  Set<String> inFlightReadIds,  bool isMarkingAllRead,  bool isNextRequestArmed,  Failure? error)?  $default,) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.notices,_that.filter,_that.selectedCategory,_that.expandedNoticeId,_that.inFlightReadIds,_that.isMarkingAllRead,_that.isNextRequestArmed,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesState extends NoticesState {
  const _NoticesState({required  List<Notice> notices, required this.filter, required this.selectedCategory, required this.expandedNoticeId, required  Set<String> inFlightReadIds, required this.isMarkingAllRead, required this.isNextRequestArmed, this.error}): _notices = notices,_inFlightReadIds = inFlightReadIds,super._();
  

 final  List<Notice> _notices;
@override List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override final  NoticeFilter filter;
@override final  String? selectedCategory;
@override final  String? expandedNoticeId;
 final  Set<String> _inFlightReadIds;
@override Set<String> get inFlightReadIds {
  if (_inFlightReadIds is EqualUnmodifiableSetView) return _inFlightReadIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_inFlightReadIds);
}

@override final  bool isMarkingAllRead;
@override final  bool isNextRequestArmed;
@override final  Failure? error;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesStateCopyWith<_NoticesState> get copyWith => __$NoticesStateCopyWithImpl<_NoticesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesState&&const DeepCollectionEquality().equals(other.notices, _notices)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.expandedNoticeId, expandedNoticeId) || other.expandedNoticeId == expandedNoticeId)&&const DeepCollectionEquality().equals(other.inFlightReadIds, _inFlightReadIds)&&(identical(other.isMarkingAllRead, isMarkingAllRead) || other.isMarkingAllRead == isMarkingAllRead)&&(identical(other.isNextRequestArmed, isNextRequestArmed) || other.isNextRequestArmed == isNextRequestArmed)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notices),filter,selectedCategory,expandedNoticeId,const DeepCollectionEquality().hash(_inFlightReadIds),isMarkingAllRead,isNextRequestArmed,error);
}

@override
String toString() {
    return 'NoticesState(notices: $notices, filter: $filter, selectedCategory: $selectedCategory, expandedNoticeId: $expandedNoticeId, inFlightReadIds: $inFlightReadIds, isMarkingAllRead: $isMarkingAllRead, isNextRequestArmed: $isNextRequestArmed, error: $error)';
}


}

/// @nodoc
abstract mixin class _$NoticesStateCopyWith<$Res> implements $NoticesStateCopyWith<$Res> {
  factory _$NoticesStateCopyWith(_NoticesState value, $Res Function(_NoticesState) _then) = __$NoticesStateCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> notices, NoticeFilter filter, String? selectedCategory, String? expandedNoticeId, Set<String> inFlightReadIds, bool isMarkingAllRead, bool isNextRequestArmed, Failure? error
});


@override $FailureCopyWith<$Res>? get error;

}
/// @nodoc
class __$NoticesStateCopyWithImpl<$Res>
    implements _$NoticesStateCopyWith<$Res> {
  __$NoticesStateCopyWithImpl(this._self, this._then);

  final _NoticesState _self;
  final $Res Function(_NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notices = null,Object? filter = null,Object? selectedCategory = freezed,Object? expandedNoticeId = freezed,Object? inFlightReadIds = null,Object? isMarkingAllRead = null,Object? isNextRequestArmed = null,Object? error = freezed,}) {
  return _then(_NoticesState(
notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String?,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,inFlightReadIds: null == inFlightReadIds ? _self._inFlightReadIds : inFlightReadIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isMarkingAllRead: null == isMarkingAllRead ? _self.isMarkingAllRead : isMarkingAllRead // ignore: cast_nullable_to_non_nullable
as bool,isNextRequestArmed: null == isNextRequestArmed ? _self.isNextRequestArmed : isNextRequestArmed // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}

// dart format on
