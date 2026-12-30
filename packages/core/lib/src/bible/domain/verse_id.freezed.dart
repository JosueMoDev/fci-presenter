// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'verse_id.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VerseId {

 String get versionId; String get bookId; int get chapter; int get verse; int get lastVerse; Set<int> get skipped;
/// Create a copy of VerseId
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerseIdCopyWith<VerseId> get copyWith => _$VerseIdCopyWithImpl<VerseId>(this as VerseId, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VerseId;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerseId&&(identical(other.versionId, _this.versionId) || other.versionId == _this.versionId)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.chapter, _this.chapter) || other.chapter == _this.chapter)&&(identical(other.verse, _this.verse) || other.verse == _this.verse)&&(identical(other.lastVerse, _this.lastVerse) || other.lastVerse == _this.lastVerse)&&const DeepCollectionEquality().equals(other.skipped, _this.skipped));
}


@override
int get hashCode {
  final _this = this as VerseId;
  return Object.hash(runtimeType,_this.versionId,_this.bookId,_this.chapter,_this.verse,_this.lastVerse,const DeepCollectionEquality().hash(_this.skipped));
}



}

/// @nodoc
abstract mixin class $VerseIdCopyWith<$Res>  {
  factory $VerseIdCopyWith(VerseId value, $Res Function(VerseId) _then) = _$VerseIdCopyWithImpl;
@useResult
$Res call({
 String versionId, String bookId, int chapter, int verse, int lastVerse, Set<int> skipped
});




}
/// @nodoc
class _$VerseIdCopyWithImpl<$Res>
    implements $VerseIdCopyWith<$Res> {
  _$VerseIdCopyWithImpl(this._self, this._then);

  final VerseId _self;
  final $Res Function(VerseId) _then;

/// Create a copy of VerseId
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? versionId = null,Object? bookId = null,Object? chapter = null,Object? verse = null,Object? lastVerse = null,Object? skipped = null,}) {
  return _then(VerseId(
versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int,lastVerse: null == lastVerse ? _self.lastVerse : lastVerse // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as Set<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [VerseId].
extension VerseIdPatterns on VerseId {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerseId value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerseId() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerseId value)  $default,){
final _that = this;
switch (_that) {
case _VerseId():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerseId value)?  $default,){
final _that = this;
switch (_that) {
case _VerseId() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String versionId,  String bookId,  int chapter,  int verse,  int lastVerse,  Set<int> skipped)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerseId() when $default != null:
return $default(_that.versionId,_that.bookId,_that.chapter,_that.verse,_that.lastVerse,_that.skipped);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String versionId,  String bookId,  int chapter,  int verse,  int lastVerse,  Set<int> skipped)  $default,) {final _that = this;
switch (_that) {
case _VerseId():
return $default(_that.versionId,_that.bookId,_that.chapter,_that.verse,_that.lastVerse,_that.skipped);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String versionId,  String bookId,  int chapter,  int verse,  int lastVerse,  Set<int> skipped)?  $default,) {final _that = this;
switch (_that) {
case _VerseId() when $default != null:
return $default(_that.versionId,_that.bookId,_that.chapter,_that.verse,_that.lastVerse,_that.skipped);case _:
  return null;

}
}

}

/// @nodoc


class _VerseId extends VerseId {
  const _VerseId({required this.versionId, required this.bookId, required this.chapter, required this.verse, required this.lastVerse,  Set<int> skipped = const <int>{}}): _skipped = skipped,super._();
  

@override final  String versionId;
@override final  String bookId;
@override final  int chapter;
@override final  int verse;
@override final  int lastVerse;
 final  Set<int> _skipped;
@override@JsonKey() Set<int> get skipped {
  if (_skipped is EqualUnmodifiableSetView) return _skipped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_skipped);
}


/// Create a copy of VerseId
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerseIdCopyWith<_VerseId> get copyWith => __$VerseIdCopyWithImpl<_VerseId>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerseId&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.chapter, chapter) || other.chapter == chapter)&&(identical(other.verse, verse) || other.verse == verse)&&(identical(other.lastVerse, lastVerse) || other.lastVerse == lastVerse)&&const DeepCollectionEquality().equals(other.skipped, _skipped));
}


@override
int get hashCode {
    return Object.hash(runtimeType,versionId,bookId,chapter,verse,lastVerse,const DeepCollectionEquality().hash(_skipped));
}



}

/// @nodoc
abstract mixin class _$VerseIdCopyWith<$Res> implements $VerseIdCopyWith<$Res> {
  factory _$VerseIdCopyWith(_VerseId value, $Res Function(_VerseId) _then) = __$VerseIdCopyWithImpl;
@override @useResult
$Res call({
 String versionId, String bookId, int chapter, int verse, int lastVerse, Set<int> skipped
});




}
/// @nodoc
class __$VerseIdCopyWithImpl<$Res>
    implements _$VerseIdCopyWith<$Res> {
  __$VerseIdCopyWithImpl(this._self, this._then);

  final _VerseId _self;
  final $Res Function(_VerseId) _then;

/// Create a copy of VerseId
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? versionId = null,Object? bookId = null,Object? chapter = null,Object? verse = null,Object? lastVerse = null,Object? skipped = null,}) {
  return _then(_VerseId(
versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int,lastVerse: null == lastVerse ? _self.lastVerse : lastVerse // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self._skipped : skipped // ignore: cast_nullable_to_non_nullable
as Set<int>,
  ));
}


}

// dart format on
