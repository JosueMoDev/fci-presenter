// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_reference.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BibleReference {

 BibleBook get book; int get chapter; int? get verse;
/// Create a copy of BibleReference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BibleReferenceCopyWith<BibleReference> get copyWith => _$BibleReferenceCopyWithImpl<BibleReference>(this as BibleReference, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BibleReference;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BibleReference&&(identical(other.book, _this.book) || other.book == _this.book)&&(identical(other.chapter, _this.chapter) || other.chapter == _this.chapter)&&(identical(other.verse, _this.verse) || other.verse == _this.verse));
}


@override
int get hashCode {
  final _this = this as BibleReference;
  return Object.hash(runtimeType,_this.book,_this.chapter,_this.verse);
}

@override
String toString() {
  final _this = this as BibleReference;
  return 'BibleReference(book: ${_this.book}, chapter: ${_this.chapter}, verse: ${_this.verse})';
}


}

/// @nodoc
abstract mixin class $BibleReferenceCopyWith<$Res>  {
  factory $BibleReferenceCopyWith(BibleReference value, $Res Function(BibleReference) _then) = _$BibleReferenceCopyWithImpl;
@useResult
$Res call({
 BibleBook book, int chapter, int? verse
});


$BibleBookCopyWith<$Res> get book;

}
/// @nodoc
class _$BibleReferenceCopyWithImpl<$Res>
    implements $BibleReferenceCopyWith<$Res> {
  _$BibleReferenceCopyWithImpl(this._self, this._then);

  final BibleReference _self;
  final $Res Function(BibleReference) _then;

/// Create a copy of BibleReference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? book = null,Object? chapter = null,Object? verse = freezed,}) {
  return _then(BibleReference(
book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BibleBook,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: freezed == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of BibleReference
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleBookCopyWith<$Res> get book {
  
  return $BibleBookCopyWith<$Res>(_self.book, (value) {
    return _then(_self.copyWith(book: value));
  });
}
}


/// Adds pattern-matching-related methods to [BibleReference].
extension BibleReferencePatterns on BibleReference {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BibleReference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BibleReference() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BibleReference value)  $default,){
final _that = this;
switch (_that) {
case _BibleReference():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BibleReference value)?  $default,){
final _that = this;
switch (_that) {
case _BibleReference() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BibleBook book,  int chapter,  int? verse)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BibleReference() when $default != null:
return $default(_that.book,_that.chapter,_that.verse);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BibleBook book,  int chapter,  int? verse)  $default,) {final _that = this;
switch (_that) {
case _BibleReference():
return $default(_that.book,_that.chapter,_that.verse);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BibleBook book,  int chapter,  int? verse)?  $default,) {final _that = this;
switch (_that) {
case _BibleReference() when $default != null:
return $default(_that.book,_that.chapter,_that.verse);case _:
  return null;

}
}

}

/// @nodoc


class _BibleReference implements BibleReference {
  const _BibleReference({required this.book, required this.chapter, this.verse});
  

@override final  BibleBook book;
@override final  int chapter;
@override final  int? verse;

/// Create a copy of BibleReference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BibleReferenceCopyWith<_BibleReference> get copyWith => __$BibleReferenceCopyWithImpl<_BibleReference>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BibleReference&&(identical(other.book, book) || other.book == book)&&(identical(other.chapter, chapter) || other.chapter == chapter)&&(identical(other.verse, verse) || other.verse == verse));
}


@override
int get hashCode {
    return Object.hash(runtimeType,book,chapter,verse);
}

@override
String toString() {
    return 'BibleReference(book: $book, chapter: $chapter, verse: $verse)';
}


}

/// @nodoc
abstract mixin class _$BibleReferenceCopyWith<$Res> implements $BibleReferenceCopyWith<$Res> {
  factory _$BibleReferenceCopyWith(_BibleReference value, $Res Function(_BibleReference) _then) = __$BibleReferenceCopyWithImpl;
@override @useResult
$Res call({
 BibleBook book, int chapter, int? verse
});


@override $BibleBookCopyWith<$Res> get book;

}
/// @nodoc
class __$BibleReferenceCopyWithImpl<$Res>
    implements _$BibleReferenceCopyWith<$Res> {
  __$BibleReferenceCopyWithImpl(this._self, this._then);

  final _BibleReference _self;
  final $Res Function(_BibleReference) _then;

/// Create a copy of BibleReference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? book = null,Object? chapter = null,Object? verse = freezed,}) {
  return _then(_BibleReference(
book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BibleBook,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: freezed == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of BibleReference
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleBookCopyWith<$Res> get book {
  
  return $BibleBookCopyWith<$Res>(_self.book, (value) {
    return _then(_self.copyWith(book: value));
  });
}
}

// dart format on
