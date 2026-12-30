// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_search.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookSearch {

 List<BibleBook> get books; List<String> get numbers;
/// Create a copy of BookSearch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookSearchCopyWith<BookSearch> get copyWith => _$BookSearchCopyWithImpl<BookSearch>(this as BookSearch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookSearch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookSearch&&const DeepCollectionEquality().equals(other.books, _this.books)&&const DeepCollectionEquality().equals(other.numbers, _this.numbers));
}


@override
int get hashCode {
  final _this = this as BookSearch;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.books),const DeepCollectionEquality().hash(_this.numbers));
}

@override
String toString() {
  final _this = this as BookSearch;
  return 'BookSearch(books: ${_this.books}, numbers: ${_this.numbers})';
}


}

/// @nodoc
abstract mixin class $BookSearchCopyWith<$Res>  {
  factory $BookSearchCopyWith(BookSearch value, $Res Function(BookSearch) _then) = _$BookSearchCopyWithImpl;
@useResult
$Res call({
 List<BibleBook> books, List<String> numbers
});




}
/// @nodoc
class _$BookSearchCopyWithImpl<$Res>
    implements $BookSearchCopyWith<$Res> {
  _$BookSearchCopyWithImpl(this._self, this._then);

  final BookSearch _self;
  final $Res Function(BookSearch) _then;

/// Create a copy of BookSearch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? books = null,Object? numbers = null,}) {
  return _then(BookSearch(
books: null == books ? _self.books : books // ignore: cast_nullable_to_non_nullable
as List<BibleBook>,numbers: null == numbers ? _self.numbers : numbers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [BookSearch].
extension BookSearchPatterns on BookSearch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookSearch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookSearch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookSearch value)  $default,){
final _that = this;
switch (_that) {
case _BookSearch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookSearch value)?  $default,){
final _that = this;
switch (_that) {
case _BookSearch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BibleBook> books,  List<String> numbers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookSearch() when $default != null:
return $default(_that.books,_that.numbers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BibleBook> books,  List<String> numbers)  $default,) {final _that = this;
switch (_that) {
case _BookSearch():
return $default(_that.books,_that.numbers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BibleBook> books,  List<String> numbers)?  $default,) {final _that = this;
switch (_that) {
case _BookSearch() when $default != null:
return $default(_that.books,_that.numbers);case _:
  return null;

}
}

}

/// @nodoc


class _BookSearch extends BookSearch {
  const _BookSearch({required  List<BibleBook> books,  List<String> numbers = const []}): _books = books,_numbers = numbers,super._();
  

 final  List<BibleBook> _books;
@override List<BibleBook> get books {
  if (_books is EqualUnmodifiableListView) return _books;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_books);
}

 final  List<String> _numbers;
@override@JsonKey() List<String> get numbers {
  if (_numbers is EqualUnmodifiableListView) return _numbers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_numbers);
}


/// Create a copy of BookSearch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookSearchCopyWith<_BookSearch> get copyWith => __$BookSearchCopyWithImpl<_BookSearch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookSearch&&const DeepCollectionEquality().equals(other.books, _books)&&const DeepCollectionEquality().equals(other.numbers, _numbers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_books),const DeepCollectionEquality().hash(_numbers));
}

@override
String toString() {
    return 'BookSearch(books: $books, numbers: $numbers)';
}


}

/// @nodoc
abstract mixin class _$BookSearchCopyWith<$Res> implements $BookSearchCopyWith<$Res> {
  factory _$BookSearchCopyWith(_BookSearch value, $Res Function(_BookSearch) _then) = __$BookSearchCopyWithImpl;
@override @useResult
$Res call({
 List<BibleBook> books, List<String> numbers
});




}
/// @nodoc
class __$BookSearchCopyWithImpl<$Res>
    implements _$BookSearchCopyWith<$Res> {
  __$BookSearchCopyWithImpl(this._self, this._then);

  final _BookSearch _self;
  final $Res Function(_BookSearch) _then;

/// Create a copy of BookSearch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? books = null,Object? numbers = null,}) {
  return _then(_BookSearch(
books: null == books ? _self._books : books // ignore: cast_nullable_to_non_nullable
as List<BibleBook>,numbers: null == numbers ? _self._numbers : numbers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
