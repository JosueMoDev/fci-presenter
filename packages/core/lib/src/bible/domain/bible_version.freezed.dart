// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_version.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BibleVersion {

 String get id; String get abbreviation; String get title; String get publisher; String get copyright;
/// Create a copy of BibleVersion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BibleVersionCopyWith<BibleVersion> get copyWith => _$BibleVersionCopyWithImpl<BibleVersion>(this as BibleVersion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BibleVersion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BibleVersion&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.abbreviation, _this.abbreviation) || other.abbreviation == _this.abbreviation)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.publisher, _this.publisher) || other.publisher == _this.publisher)&&(identical(other.copyright, _this.copyright) || other.copyright == _this.copyright));
}


@override
int get hashCode {
  final _this = this as BibleVersion;
  return Object.hash(runtimeType,_this.id,_this.abbreviation,_this.title,_this.publisher,_this.copyright);
}

@override
String toString() {
  final _this = this as BibleVersion;
  return 'BibleVersion(id: ${_this.id}, abbreviation: ${_this.abbreviation}, title: ${_this.title}, publisher: ${_this.publisher}, copyright: ${_this.copyright})';
}


}

/// @nodoc
abstract mixin class $BibleVersionCopyWith<$Res>  {
  factory $BibleVersionCopyWith(BibleVersion value, $Res Function(BibleVersion) _then) = _$BibleVersionCopyWithImpl;
@useResult
$Res call({
 String id, String abbreviation, String title, String publisher, String copyright
});




}
/// @nodoc
class _$BibleVersionCopyWithImpl<$Res>
    implements $BibleVersionCopyWith<$Res> {
  _$BibleVersionCopyWithImpl(this._self, this._then);

  final BibleVersion _self;
  final $Res Function(BibleVersion) _then;

/// Create a copy of BibleVersion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? abbreviation = null,Object? title = null,Object? publisher = null,Object? copyright = null,}) {
  return _then(BibleVersion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,abbreviation: null == abbreviation ? _self.abbreviation : abbreviation // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publisher: null == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String,copyright: null == copyright ? _self.copyright : copyright // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BibleVersion].
extension BibleVersionPatterns on BibleVersion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BibleVersion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BibleVersion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BibleVersion value)  $default,){
final _that = this;
switch (_that) {
case _BibleVersion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BibleVersion value)?  $default,){
final _that = this;
switch (_that) {
case _BibleVersion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String abbreviation,  String title,  String publisher,  String copyright)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BibleVersion() when $default != null:
return $default(_that.id,_that.abbreviation,_that.title,_that.publisher,_that.copyright);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String abbreviation,  String title,  String publisher,  String copyright)  $default,) {final _that = this;
switch (_that) {
case _BibleVersion():
return $default(_that.id,_that.abbreviation,_that.title,_that.publisher,_that.copyright);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String abbreviation,  String title,  String publisher,  String copyright)?  $default,) {final _that = this;
switch (_that) {
case _BibleVersion() when $default != null:
return $default(_that.id,_that.abbreviation,_that.title,_that.publisher,_that.copyright);case _:
  return null;

}
}

}

/// @nodoc


class _BibleVersion implements BibleVersion {
  const _BibleVersion({required this.id, required this.abbreviation, required this.title, this.publisher = '', this.copyright = ''});
  

@override final  String id;
@override final  String abbreviation;
@override final  String title;
@override@JsonKey() final  String publisher;
@override@JsonKey() final  String copyright;

/// Create a copy of BibleVersion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BibleVersionCopyWith<_BibleVersion> get copyWith => __$BibleVersionCopyWithImpl<_BibleVersion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BibleVersion&&(identical(other.id, id) || other.id == id)&&(identical(other.abbreviation, abbreviation) || other.abbreviation == abbreviation)&&(identical(other.title, title) || other.title == title)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.copyright, copyright) || other.copyright == copyright));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,abbreviation,title,publisher,copyright);
}

@override
String toString() {
    return 'BibleVersion(id: $id, abbreviation: $abbreviation, title: $title, publisher: $publisher, copyright: $copyright)';
}


}

/// @nodoc
abstract mixin class _$BibleVersionCopyWith<$Res> implements $BibleVersionCopyWith<$Res> {
  factory _$BibleVersionCopyWith(_BibleVersion value, $Res Function(_BibleVersion) _then) = __$BibleVersionCopyWithImpl;
@override @useResult
$Res call({
 String id, String abbreviation, String title, String publisher, String copyright
});




}
/// @nodoc
class __$BibleVersionCopyWithImpl<$Res>
    implements _$BibleVersionCopyWith<$Res> {
  __$BibleVersionCopyWithImpl(this._self, this._then);

  final _BibleVersion _self;
  final $Res Function(_BibleVersion) _then;

/// Create a copy of BibleVersion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? abbreviation = null,Object? title = null,Object? publisher = null,Object? copyright = null,}) {
  return _then(_BibleVersion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,abbreviation: null == abbreviation ? _self.abbreviation : abbreviation // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publisher: null == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String,copyright: null == copyright ? _self.copyright : copyright // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
