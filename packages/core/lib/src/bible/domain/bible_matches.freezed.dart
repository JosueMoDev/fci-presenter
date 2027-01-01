// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_matches.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VerseMatch {

 BibleBook get book; int get chapter; VerseText get verse;
/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerseMatchCopyWith<VerseMatch> get copyWith => _$VerseMatchCopyWithImpl<VerseMatch>(this as VerseMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VerseMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerseMatch&&(identical(other.book, _this.book) || other.book == _this.book)&&(identical(other.chapter, _this.chapter) || other.chapter == _this.chapter)&&(identical(other.verse, _this.verse) || other.verse == _this.verse));
}


@override
int get hashCode {
  final _this = this as VerseMatch;
  return Object.hash(runtimeType,_this.book,_this.chapter,_this.verse);
}

@override
String toString() {
  final _this = this as VerseMatch;
  return 'VerseMatch(book: ${_this.book}, chapter: ${_this.chapter}, verse: ${_this.verse})';
}


}

/// @nodoc
abstract mixin class $VerseMatchCopyWith<$Res>  {
  factory $VerseMatchCopyWith(VerseMatch value, $Res Function(VerseMatch) _then) = _$VerseMatchCopyWithImpl;
@useResult
$Res call({
 BibleBook book, int chapter, VerseText verse
});


$BibleBookCopyWith<$Res> get book;$VerseTextCopyWith<$Res> get verse;

}
/// @nodoc
class _$VerseMatchCopyWithImpl<$Res>
    implements $VerseMatchCopyWith<$Res> {
  _$VerseMatchCopyWithImpl(this._self, this._then);

  final VerseMatch _self;
  final $Res Function(VerseMatch) _then;

/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? book = null,Object? chapter = null,Object? verse = null,}) {
  return _then(VerseMatch(
book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BibleBook,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as VerseText,
  ));
}
/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleBookCopyWith<$Res> get book {
  
  return $BibleBookCopyWith<$Res>(_self.book, (value) {
    return _then(_self.copyWith(book: value));
  });
}/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VerseTextCopyWith<$Res> get verse {
  
  return $VerseTextCopyWith<$Res>(_self.verse, (value) {
    return _then(_self.copyWith(verse: value));
  });
}
}


/// Adds pattern-matching-related methods to [VerseMatch].
extension VerseMatchPatterns on VerseMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerseMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerseMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerseMatch value)  $default,){
final _that = this;
switch (_that) {
case _VerseMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerseMatch value)?  $default,){
final _that = this;
switch (_that) {
case _VerseMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BibleBook book,  int chapter,  VerseText verse)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerseMatch() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BibleBook book,  int chapter,  VerseText verse)  $default,) {final _that = this;
switch (_that) {
case _VerseMatch():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BibleBook book,  int chapter,  VerseText verse)?  $default,) {final _that = this;
switch (_that) {
case _VerseMatch() when $default != null:
return $default(_that.book,_that.chapter,_that.verse);case _:
  return null;

}
}

}

/// @nodoc


class _VerseMatch extends VerseMatch {
  const _VerseMatch({required this.book, required this.chapter, required this.verse}): super._();
  

@override final  BibleBook book;
@override final  int chapter;
@override final  VerseText verse;

/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerseMatchCopyWith<_VerseMatch> get copyWith => __$VerseMatchCopyWithImpl<_VerseMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerseMatch&&(identical(other.book, book) || other.book == book)&&(identical(other.chapter, chapter) || other.chapter == chapter)&&(identical(other.verse, verse) || other.verse == verse));
}


@override
int get hashCode {
    return Object.hash(runtimeType,book,chapter,verse);
}

@override
String toString() {
    return 'VerseMatch(book: $book, chapter: $chapter, verse: $verse)';
}


}

/// @nodoc
abstract mixin class _$VerseMatchCopyWith<$Res> implements $VerseMatchCopyWith<$Res> {
  factory _$VerseMatchCopyWith(_VerseMatch value, $Res Function(_VerseMatch) _then) = __$VerseMatchCopyWithImpl;
@override @useResult
$Res call({
 BibleBook book, int chapter, VerseText verse
});


@override $BibleBookCopyWith<$Res> get book;@override $VerseTextCopyWith<$Res> get verse;

}
/// @nodoc
class __$VerseMatchCopyWithImpl<$Res>
    implements _$VerseMatchCopyWith<$Res> {
  __$VerseMatchCopyWithImpl(this._self, this._then);

  final _VerseMatch _self;
  final $Res Function(_VerseMatch) _then;

/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? book = null,Object? chapter = null,Object? verse = null,}) {
  return _then(_VerseMatch(
book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BibleBook,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as VerseText,
  ));
}

/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleBookCopyWith<$Res> get book {
  
  return $BibleBookCopyWith<$Res>(_self.book, (value) {
    return _then(_self.copyWith(book: value));
  });
}/// Create a copy of VerseMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VerseTextCopyWith<$Res> get verse {
  
  return $VerseTextCopyWith<$Res>(_self.verse, (value) {
    return _then(_self.copyWith(verse: value));
  });
}
}

/// @nodoc
mixin _$BibleMatches {

 List<VerseMatch> get shown; int get total;
/// Create a copy of BibleMatches
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BibleMatchesCopyWith<BibleMatches> get copyWith => _$BibleMatchesCopyWithImpl<BibleMatches>(this as BibleMatches, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BibleMatches;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BibleMatches&&const DeepCollectionEquality().equals(other.shown, _this.shown)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as BibleMatches;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.shown),_this.total);
}

@override
String toString() {
  final _this = this as BibleMatches;
  return 'BibleMatches(shown: ${_this.shown}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $BibleMatchesCopyWith<$Res>  {
  factory $BibleMatchesCopyWith(BibleMatches value, $Res Function(BibleMatches) _then) = _$BibleMatchesCopyWithImpl;
@useResult
$Res call({
 List<VerseMatch> shown, int total
});




}
/// @nodoc
class _$BibleMatchesCopyWithImpl<$Res>
    implements $BibleMatchesCopyWith<$Res> {
  _$BibleMatchesCopyWithImpl(this._self, this._then);

  final BibleMatches _self;
  final $Res Function(BibleMatches) _then;

/// Create a copy of BibleMatches
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shown = null,Object? total = null,}) {
  return _then(BibleMatches(
shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as List<VerseMatch>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BibleMatches].
extension BibleMatchesPatterns on BibleMatches {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BibleMatches value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BibleMatches() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BibleMatches value)  $default,){
final _that = this;
switch (_that) {
case _BibleMatches():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BibleMatches value)?  $default,){
final _that = this;
switch (_that) {
case _BibleMatches() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<VerseMatch> shown,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BibleMatches() when $default != null:
return $default(_that.shown,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<VerseMatch> shown,  int total)  $default,) {final _that = this;
switch (_that) {
case _BibleMatches():
return $default(_that.shown,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<VerseMatch> shown,  int total)?  $default,) {final _that = this;
switch (_that) {
case _BibleMatches() when $default != null:
return $default(_that.shown,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _BibleMatches implements BibleMatches {
  const _BibleMatches({ List<VerseMatch> shown = const <VerseMatch>[], this.total = 0}): _shown = shown;
  

 final  List<VerseMatch> _shown;
@override@JsonKey() List<VerseMatch> get shown {
  if (_shown is EqualUnmodifiableListView) return _shown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shown);
}

@override@JsonKey() final  int total;

/// Create a copy of BibleMatches
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BibleMatchesCopyWith<_BibleMatches> get copyWith => __$BibleMatchesCopyWithImpl<_BibleMatches>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BibleMatches&&const DeepCollectionEquality().equals(other.shown, _shown)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_shown),total);
}

@override
String toString() {
    return 'BibleMatches(shown: $shown, total: $total)';
}


}

/// @nodoc
abstract mixin class _$BibleMatchesCopyWith<$Res> implements $BibleMatchesCopyWith<$Res> {
  factory _$BibleMatchesCopyWith(_BibleMatches value, $Res Function(_BibleMatches) _then) = __$BibleMatchesCopyWithImpl;
@override @useResult
$Res call({
 List<VerseMatch> shown, int total
});




}
/// @nodoc
class __$BibleMatchesCopyWithImpl<$Res>
    implements _$BibleMatchesCopyWith<$Res> {
  __$BibleMatchesCopyWithImpl(this._self, this._then);

  final _BibleMatches _self;
  final $Res Function(_BibleMatches) _then;

/// Create a copy of BibleMatches
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shown = null,Object? total = null,}) {
  return _then(_BibleMatches(
shown: null == shown ? _self._shown : shown // ignore: cast_nullable_to_non_nullable
as List<VerseMatch>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
