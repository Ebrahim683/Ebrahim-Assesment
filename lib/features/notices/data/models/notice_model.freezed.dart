// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NoticeModel {

 String? get id; String? get category;@JsonKey(name: 'title_en') String? get titleEn;@JsonKey(name: 'title_bn') String? get titleBn;@JsonKey(name: 'body_en') String? get bodyEn;@JsonKey(name: 'body_bn') String? get bodyBn;@JsonKey(name: 'published_at') DateTime? get publishedAt;@JsonKey(name: 'is_read') bool? get isRead;@JsonKey(name: 'attachment_url') String? get attachmentUrl;@JsonKey(name: 'attachment_label_en') String? get attachmentLabelEn;@JsonKey(name: 'attachment_label_bn') String? get attachmentLabelBn;
/// Create a copy of NoticeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeModelCopyWith<NoticeModel> get copyWith => _$NoticeModelCopyWithImpl<NoticeModel>(this as NoticeModel, _$identity);

  /// Serializes this NoticeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticeModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.titleEn, _this.titleEn) || other.titleEn == _this.titleEn)&&(identical(other.titleBn, _this.titleBn) || other.titleBn == _this.titleBn)&&(identical(other.bodyEn, _this.bodyEn) || other.bodyEn == _this.bodyEn)&&(identical(other.bodyBn, _this.bodyBn) || other.bodyBn == _this.bodyBn)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead)&&(identical(other.attachmentUrl, _this.attachmentUrl) || other.attachmentUrl == _this.attachmentUrl)&&(identical(other.attachmentLabelEn, _this.attachmentLabelEn) || other.attachmentLabelEn == _this.attachmentLabelEn)&&(identical(other.attachmentLabelBn, _this.attachmentLabelBn) || other.attachmentLabelBn == _this.attachmentLabelBn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticeModel;
  return Object.hash(runtimeType,_this.id,_this.category,_this.titleEn,_this.titleBn,_this.bodyEn,_this.bodyBn,_this.publishedAt,_this.isRead,_this.attachmentUrl,_this.attachmentLabelEn,_this.attachmentLabelBn);
}

@override
String toString() {
  final _this = this as NoticeModel;
  return 'NoticeModel(id: ${_this.id}, category: ${_this.category}, titleEn: ${_this.titleEn}, titleBn: ${_this.titleBn}, bodyEn: ${_this.bodyEn}, bodyBn: ${_this.bodyBn}, publishedAt: ${_this.publishedAt}, isRead: ${_this.isRead}, attachmentUrl: ${_this.attachmentUrl}, attachmentLabelEn: ${_this.attachmentLabelEn}, attachmentLabelBn: ${_this.attachmentLabelBn})';
}


}

/// @nodoc
abstract mixin class $NoticeModelCopyWith<$Res>  {
  factory $NoticeModelCopyWith(NoticeModel value, $Res Function(NoticeModel) _then) = _$NoticeModelCopyWithImpl;
@useResult
$Res call({
 String? id, String? category,@JsonKey(name: 'title_en') String? titleEn,@JsonKey(name: 'title_bn') String? titleBn,@JsonKey(name: 'body_en') String? bodyEn,@JsonKey(name: 'body_bn') String? bodyBn,@JsonKey(name: 'published_at') DateTime? publishedAt,@JsonKey(name: 'is_read') bool? isRead,@JsonKey(name: 'attachment_url') String? attachmentUrl,@JsonKey(name: 'attachment_label_en') String? attachmentLabelEn,@JsonKey(name: 'attachment_label_bn') String? attachmentLabelBn
});




}
/// @nodoc
class _$NoticeModelCopyWithImpl<$Res>
    implements $NoticeModelCopyWith<$Res> {
  _$NoticeModelCopyWithImpl(this._self, this._then);

  final NoticeModel _self;
  final $Res Function(NoticeModel) _then;

/// Create a copy of NoticeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? category = freezed,Object? titleEn = freezed,Object? titleBn = freezed,Object? bodyEn = freezed,Object? bodyBn = freezed,Object? publishedAt = freezed,Object? isRead = freezed,Object? attachmentUrl = freezed,Object? attachmentLabelEn = freezed,Object? attachmentLabelBn = freezed,}) {
  return _then(NoticeModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,titleEn: freezed == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String?,titleBn: freezed == titleBn ? _self.titleBn : titleBn // ignore: cast_nullable_to_non_nullable
as String?,bodyEn: freezed == bodyEn ? _self.bodyEn : bodyEn // ignore: cast_nullable_to_non_nullable
as String?,bodyBn: freezed == bodyBn ? _self.bodyBn : bodyBn // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isRead: freezed == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool?,attachmentUrl: freezed == attachmentUrl ? _self.attachmentUrl : attachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,attachmentLabelEn: freezed == attachmentLabelEn ? _self.attachmentLabelEn : attachmentLabelEn // ignore: cast_nullable_to_non_nullable
as String?,attachmentLabelBn: freezed == attachmentLabelBn ? _self.attachmentLabelBn : attachmentLabelBn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeModel].
extension NoticeModelPatterns on NoticeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeModel value)  $default,){
final _that = this;
switch (_that) {
case _NoticeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeModel value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? category, @JsonKey(name: 'title_en')  String? titleEn, @JsonKey(name: 'title_bn')  String? titleBn, @JsonKey(name: 'body_en')  String? bodyEn, @JsonKey(name: 'body_bn')  String? bodyBn, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(name: 'is_read')  bool? isRead, @JsonKey(name: 'attachment_url')  String? attachmentUrl, @JsonKey(name: 'attachment_label_en')  String? attachmentLabelEn, @JsonKey(name: 'attachment_label_bn')  String? attachmentLabelBn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeModel() when $default != null:
return $default(_that.id,_that.category,_that.titleEn,_that.titleBn,_that.bodyEn,_that.bodyBn,_that.publishedAt,_that.isRead,_that.attachmentUrl,_that.attachmentLabelEn,_that.attachmentLabelBn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? category, @JsonKey(name: 'title_en')  String? titleEn, @JsonKey(name: 'title_bn')  String? titleBn, @JsonKey(name: 'body_en')  String? bodyEn, @JsonKey(name: 'body_bn')  String? bodyBn, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(name: 'is_read')  bool? isRead, @JsonKey(name: 'attachment_url')  String? attachmentUrl, @JsonKey(name: 'attachment_label_en')  String? attachmentLabelEn, @JsonKey(name: 'attachment_label_bn')  String? attachmentLabelBn)  $default,) {final _that = this;
switch (_that) {
case _NoticeModel():
return $default(_that.id,_that.category,_that.titleEn,_that.titleBn,_that.bodyEn,_that.bodyBn,_that.publishedAt,_that.isRead,_that.attachmentUrl,_that.attachmentLabelEn,_that.attachmentLabelBn);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? category, @JsonKey(name: 'title_en')  String? titleEn, @JsonKey(name: 'title_bn')  String? titleBn, @JsonKey(name: 'body_en')  String? bodyEn, @JsonKey(name: 'body_bn')  String? bodyBn, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(name: 'is_read')  bool? isRead, @JsonKey(name: 'attachment_url')  String? attachmentUrl, @JsonKey(name: 'attachment_label_en')  String? attachmentLabelEn, @JsonKey(name: 'attachment_label_bn')  String? attachmentLabelBn)?  $default,) {final _that = this;
switch (_that) {
case _NoticeModel() when $default != null:
return $default(_that.id,_that.category,_that.titleEn,_that.titleBn,_that.bodyEn,_that.bodyBn,_that.publishedAt,_that.isRead,_that.attachmentUrl,_that.attachmentLabelEn,_that.attachmentLabelBn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticeModel implements NoticeModel {
  const _NoticeModel({this.id, this.category, @JsonKey(name: 'title_en') this.titleEn, @JsonKey(name: 'title_bn') this.titleBn, @JsonKey(name: 'body_en') this.bodyEn, @JsonKey(name: 'body_bn') this.bodyBn, @JsonKey(name: 'published_at') this.publishedAt, @JsonKey(name: 'is_read') this.isRead, @JsonKey(name: 'attachment_url') this.attachmentUrl, @JsonKey(name: 'attachment_label_en') this.attachmentLabelEn, @JsonKey(name: 'attachment_label_bn') this.attachmentLabelBn});
  factory _NoticeModel.fromJson(Map<String, dynamic> json) => _$NoticeModelFromJson(json);

@override final  String? id;
@override final  String? category;
@override@JsonKey(name: 'title_en') final  String? titleEn;
@override@JsonKey(name: 'title_bn') final  String? titleBn;
@override@JsonKey(name: 'body_en') final  String? bodyEn;
@override@JsonKey(name: 'body_bn') final  String? bodyBn;
@override@JsonKey(name: 'published_at') final  DateTime? publishedAt;
@override@JsonKey(name: 'is_read') final  bool? isRead;
@override@JsonKey(name: 'attachment_url') final  String? attachmentUrl;
@override@JsonKey(name: 'attachment_label_en') final  String? attachmentLabelEn;
@override@JsonKey(name: 'attachment_label_bn') final  String? attachmentLabelBn;

/// Create a copy of NoticeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeModelCopyWith<_NoticeModel> get copyWith => __$NoticeModelCopyWithImpl<_NoticeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticeModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.titleEn, titleEn) || other.titleEn == titleEn)&&(identical(other.titleBn, titleBn) || other.titleBn == titleBn)&&(identical(other.bodyEn, bodyEn) || other.bodyEn == bodyEn)&&(identical(other.bodyBn, bodyBn) || other.bodyBn == bodyBn)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.attachmentUrl, attachmentUrl) || other.attachmentUrl == attachmentUrl)&&(identical(other.attachmentLabelEn, attachmentLabelEn) || other.attachmentLabelEn == attachmentLabelEn)&&(identical(other.attachmentLabelBn, attachmentLabelBn) || other.attachmentLabelBn == attachmentLabelBn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,category,titleEn,titleBn,bodyEn,bodyBn,publishedAt,isRead,attachmentUrl,attachmentLabelEn,attachmentLabelBn);
}

@override
String toString() {
    return 'NoticeModel(id: $id, category: $category, titleEn: $titleEn, titleBn: $titleBn, bodyEn: $bodyEn, bodyBn: $bodyBn, publishedAt: $publishedAt, isRead: $isRead, attachmentUrl: $attachmentUrl, attachmentLabelEn: $attachmentLabelEn, attachmentLabelBn: $attachmentLabelBn)';
}


}

/// @nodoc
abstract mixin class _$NoticeModelCopyWith<$Res> implements $NoticeModelCopyWith<$Res> {
  factory _$NoticeModelCopyWith(_NoticeModel value, $Res Function(_NoticeModel) _then) = __$NoticeModelCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? category,@JsonKey(name: 'title_en') String? titleEn,@JsonKey(name: 'title_bn') String? titleBn,@JsonKey(name: 'body_en') String? bodyEn,@JsonKey(name: 'body_bn') String? bodyBn,@JsonKey(name: 'published_at') DateTime? publishedAt,@JsonKey(name: 'is_read') bool? isRead,@JsonKey(name: 'attachment_url') String? attachmentUrl,@JsonKey(name: 'attachment_label_en') String? attachmentLabelEn,@JsonKey(name: 'attachment_label_bn') String? attachmentLabelBn
});




}
/// @nodoc
class __$NoticeModelCopyWithImpl<$Res>
    implements _$NoticeModelCopyWith<$Res> {
  __$NoticeModelCopyWithImpl(this._self, this._then);

  final _NoticeModel _self;
  final $Res Function(_NoticeModel) _then;

/// Create a copy of NoticeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? category = freezed,Object? titleEn = freezed,Object? titleBn = freezed,Object? bodyEn = freezed,Object? bodyBn = freezed,Object? publishedAt = freezed,Object? isRead = freezed,Object? attachmentUrl = freezed,Object? attachmentLabelEn = freezed,Object? attachmentLabelBn = freezed,}) {
  return _then(_NoticeModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,titleEn: freezed == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String?,titleBn: freezed == titleBn ? _self.titleBn : titleBn // ignore: cast_nullable_to_non_nullable
as String?,bodyEn: freezed == bodyEn ? _self.bodyEn : bodyEn // ignore: cast_nullable_to_non_nullable
as String?,bodyBn: freezed == bodyBn ? _self.bodyBn : bodyBn // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isRead: freezed == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool?,attachmentUrl: freezed == attachmentUrl ? _self.attachmentUrl : attachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,attachmentLabelEn: freezed == attachmentLabelEn ? _self.attachmentLabelEn : attachmentLabelEn // ignore: cast_nullable_to_non_nullable
as String?,attachmentLabelBn: freezed == attachmentLabelBn ? _self.attachmentLabelBn : attachmentLabelBn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
