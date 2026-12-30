// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_chapter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VerseText {

 int get verse; String get label; String get text;
/// Create a copy of VerseText
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerseTextCopyWith<VerseText> get copyWith => _$VerseTextCopyWithImpl<VerseText>(this as VerseText, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VerseText;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerseText&&(identical(other.verse, _this.verse) || other.verse == _this.verse)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.text, _this.text) || other.text == _this.text));
}


@override
int get hashCode {
  final _this = this as VerseText;
  return Object.hash(runtimeType,_this.verse,_this.label,_this.text);
}

@override
String toString() {
  final _this = this as VerseText;
  return 'VerseText(verse: ${_this.verse}, label: ${_this.label}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $VerseTextCopyWith<$Res>  {
  factory $VerseTextCopyWith(VerseText value, $Res Function(VerseText) _then) = _$VerseTextCopyWithImpl;
@useResult
$Res call({
 int verse, String label, String text
});




}
/// @nodoc
class _$VerseTextCopyWithImpl<$Res>
    implements $VerseTextCopyWith<$Res> {
  _$VerseTextCopyWithImpl(this._self, this._then);

  final VerseText _self;
  final $Res Function(VerseText) _then;

/// Create a copy of VerseText
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verse = null,Object? label = null,Object? text = null,}) {
  return _then(VerseText(
verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [VerseText].
extension VerseTextPatterns on VerseText {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerseText value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerseText() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerseText value)  $default,){
final _that = this;
switch (_that) {
case _VerseText():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerseText value)?  $default,){
final _that = this;
switch (_that) {
case _VerseText() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int verse,  String label,  String text)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerseText() when $default != null:
return $default(_that.verse,_that.label,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int verse,  String label,  String text)  $default,) {final _that = this;
switch (_that) {
case _VerseText():
return $default(_that.verse,_that.label,_that.text);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int verse,  String label,  String text)?  $default,) {final _that = this;
switch (_that) {
case _VerseText() when $default != null:
return $default(_that.verse,_that.label,_that.text);case _:
  return null;

}
}

}

/// @nodoc


class _VerseText extends VerseText {
  const _VerseText({required this.verse, required this.label, required this.text}): super._();
  

@override final  int verse;
@override final  String label;
@override final  String text;

/// Create a copy of VerseText
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerseTextCopyWith<_VerseText> get copyWith => __$VerseTextCopyWithImpl<_VerseText>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerseText&&(identical(other.verse, verse) || other.verse == verse)&&(identical(other.label, label) || other.label == label)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,verse,label,text);
}

@override
String toString() {
    return 'VerseText(verse: $verse, label: $label, text: $text)';
}


}

/// @nodoc
abstract mixin class _$VerseTextCopyWith<$Res> implements $VerseTextCopyWith<$Res> {
  factory _$VerseTextCopyWith(_VerseText value, $Res Function(_VerseText) _then) = __$VerseTextCopyWithImpl;
@override @useResult
$Res call({
 int verse, String label, String text
});




}
/// @nodoc
class __$VerseTextCopyWithImpl<$Res>
    implements _$VerseTextCopyWith<$Res> {
  __$VerseTextCopyWithImpl(this._self, this._then);

  final _VerseText _self;
  final $Res Function(_VerseText) _then;

/// Create a copy of VerseText
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verse = null,Object? label = null,Object? text = null,}) {
  return _then(_VerseText(
verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ChapterBlock {

 String get heading; List<VerseText> get verses;
/// Create a copy of ChapterBlock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChapterBlockCopyWith<ChapterBlock> get copyWith => _$ChapterBlockCopyWithImpl<ChapterBlock>(this as ChapterBlock, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChapterBlock;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChapterBlock&&(identical(other.heading, _this.heading) || other.heading == _this.heading)&&const DeepCollectionEquality().equals(other.verses, _this.verses));
}


@override
int get hashCode {
  final _this = this as ChapterBlock;
  return Object.hash(runtimeType,_this.heading,const DeepCollectionEquality().hash(_this.verses));
}

@override
String toString() {
  final _this = this as ChapterBlock;
  return 'ChapterBlock(heading: ${_this.heading}, verses: ${_this.verses})';
}


}

/// @nodoc
abstract mixin class $ChapterBlockCopyWith<$Res>  {
  factory $ChapterBlockCopyWith(ChapterBlock value, $Res Function(ChapterBlock) _then) = _$ChapterBlockCopyWithImpl;
@useResult
$Res call({
 String heading, List<VerseText> verses
});




}
/// @nodoc
class _$ChapterBlockCopyWithImpl<$Res>
    implements $ChapterBlockCopyWith<$Res> {
  _$ChapterBlockCopyWithImpl(this._self, this._then);

  final ChapterBlock _self;
  final $Res Function(ChapterBlock) _then;

/// Create a copy of ChapterBlock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? heading = null,Object? verses = null,}) {
  return _then(ChapterBlock(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,verses: null == verses ? _self.verses : verses // ignore: cast_nullable_to_non_nullable
as List<VerseText>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChapterBlock].
extension ChapterBlockPatterns on ChapterBlock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChapterBlock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChapterBlock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChapterBlock value)  $default,){
final _that = this;
switch (_that) {
case _ChapterBlock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChapterBlock value)?  $default,){
final _that = this;
switch (_that) {
case _ChapterBlock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String heading,  List<VerseText> verses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChapterBlock() when $default != null:
return $default(_that.heading,_that.verses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String heading,  List<VerseText> verses)  $default,) {final _that = this;
switch (_that) {
case _ChapterBlock():
return $default(_that.heading,_that.verses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String heading,  List<VerseText> verses)?  $default,) {final _that = this;
switch (_that) {
case _ChapterBlock() when $default != null:
return $default(_that.heading,_that.verses);case _:
  return null;

}
}

}

/// @nodoc


class _ChapterBlock implements ChapterBlock {
  const _ChapterBlock({this.heading = '',  List<VerseText> verses = const <VerseText>[]}): _verses = verses;
  

@override@JsonKey() final  String heading;
 final  List<VerseText> _verses;
@override@JsonKey() List<VerseText> get verses {
  if (_verses is EqualUnmodifiableListView) return _verses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_verses);
}


/// Create a copy of ChapterBlock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChapterBlockCopyWith<_ChapterBlock> get copyWith => __$ChapterBlockCopyWithImpl<_ChapterBlock>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChapterBlock&&(identical(other.heading, heading) || other.heading == heading)&&const DeepCollectionEquality().equals(other.verses, _verses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,heading,const DeepCollectionEquality().hash(_verses));
}

@override
String toString() {
    return 'ChapterBlock(heading: $heading, verses: $verses)';
}


}

/// @nodoc
abstract mixin class _$ChapterBlockCopyWith<$Res> implements $ChapterBlockCopyWith<$Res> {
  factory _$ChapterBlockCopyWith(_ChapterBlock value, $Res Function(_ChapterBlock) _then) = __$ChapterBlockCopyWithImpl;
@override @useResult
$Res call({
 String heading, List<VerseText> verses
});




}
/// @nodoc
class __$ChapterBlockCopyWithImpl<$Res>
    implements _$ChapterBlockCopyWith<$Res> {
  __$ChapterBlockCopyWithImpl(this._self, this._then);

  final _ChapterBlock _self;
  final $Res Function(_ChapterBlock) _then;

/// Create a copy of ChapterBlock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? heading = null,Object? verses = null,}) {
  return _then(_ChapterBlock(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,verses: null == verses ? _self._verses : verses // ignore: cast_nullable_to_non_nullable
as List<VerseText>,
  ));
}


}

/// @nodoc
mixin _$BibleChapter {

 BibleVersion get version; BibleBook get book; int get number; List<ChapterBlock> get blocks;
/// Create a copy of BibleChapter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BibleChapterCopyWith<BibleChapter> get copyWith => _$BibleChapterCopyWithImpl<BibleChapter>(this as BibleChapter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BibleChapter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BibleChapter&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.book, _this.book) || other.book == _this.book)&&(identical(other.number, _this.number) || other.number == _this.number)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks));
}


@override
int get hashCode {
  final _this = this as BibleChapter;
  return Object.hash(runtimeType,_this.version,_this.book,_this.number,const DeepCollectionEquality().hash(_this.blocks));
}

@override
String toString() {
  final _this = this as BibleChapter;
  return 'BibleChapter(version: ${_this.version}, book: ${_this.book}, number: ${_this.number}, blocks: ${_this.blocks})';
}


}

/// @nodoc
abstract mixin class $BibleChapterCopyWith<$Res>  {
  factory $BibleChapterCopyWith(BibleChapter value, $Res Function(BibleChapter) _then) = _$BibleChapterCopyWithImpl;
@useResult
$Res call({
 BibleVersion version, BibleBook book, int number, List<ChapterBlock> blocks
});


$BibleVersionCopyWith<$Res> get version;$BibleBookCopyWith<$Res> get book;

}
/// @nodoc
class _$BibleChapterCopyWithImpl<$Res>
    implements $BibleChapterCopyWith<$Res> {
  _$BibleChapterCopyWithImpl(this._self, this._then);

  final BibleChapter _self;
  final $Res Function(BibleChapter) _then;

/// Create a copy of BibleChapter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? book = null,Object? number = null,Object? blocks = null,}) {
  return _then(BibleChapter(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as BibleVersion,book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BibleBook,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<ChapterBlock>,
  ));
}
/// Create a copy of BibleChapter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleVersionCopyWith<$Res> get version {
  
  return $BibleVersionCopyWith<$Res>(_self.version, (value) {
    return _then(_self.copyWith(version: value));
  });
}/// Create a copy of BibleChapter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleBookCopyWith<$Res> get book {
  
  return $BibleBookCopyWith<$Res>(_self.book, (value) {
    return _then(_self.copyWith(book: value));
  });
}
}


/// Adds pattern-matching-related methods to [BibleChapter].
extension BibleChapterPatterns on BibleChapter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BibleChapter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BibleChapter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BibleChapter value)  $default,){
final _that = this;
switch (_that) {
case _BibleChapter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BibleChapter value)?  $default,){
final _that = this;
switch (_that) {
case _BibleChapter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BibleVersion version,  BibleBook book,  int number,  List<ChapterBlock> blocks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BibleChapter() when $default != null:
return $default(_that.version,_that.book,_that.number,_that.blocks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BibleVersion version,  BibleBook book,  int number,  List<ChapterBlock> blocks)  $default,) {final _that = this;
switch (_that) {
case _BibleChapter():
return $default(_that.version,_that.book,_that.number,_that.blocks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BibleVersion version,  BibleBook book,  int number,  List<ChapterBlock> blocks)?  $default,) {final _that = this;
switch (_that) {
case _BibleChapter() when $default != null:
return $default(_that.version,_that.book,_that.number,_that.blocks);case _:
  return null;

}
}

}

/// @nodoc


class _BibleChapter extends BibleChapter {
  const _BibleChapter({required this.version, required this.book, required this.number, required  List<ChapterBlock> blocks}): _blocks = blocks,super._();
  

@override final  BibleVersion version;
@override final  BibleBook book;
@override final  int number;
 final  List<ChapterBlock> _blocks;
@override List<ChapterBlock> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}


/// Create a copy of BibleChapter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BibleChapterCopyWith<_BibleChapter> get copyWith => __$BibleChapterCopyWithImpl<_BibleChapter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BibleChapter&&(identical(other.version, version) || other.version == version)&&(identical(other.book, book) || other.book == book)&&(identical(other.number, number) || other.number == number)&&const DeepCollectionEquality().equals(other.blocks, _blocks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,version,book,number,const DeepCollectionEquality().hash(_blocks));
}

@override
String toString() {
    return 'BibleChapter(version: $version, book: $book, number: $number, blocks: $blocks)';
}


}

/// @nodoc
abstract mixin class _$BibleChapterCopyWith<$Res> implements $BibleChapterCopyWith<$Res> {
  factory _$BibleChapterCopyWith(_BibleChapter value, $Res Function(_BibleChapter) _then) = __$BibleChapterCopyWithImpl;
@override @useResult
$Res call({
 BibleVersion version, BibleBook book, int number, List<ChapterBlock> blocks
});


@override $BibleVersionCopyWith<$Res> get version;@override $BibleBookCopyWith<$Res> get book;

}
/// @nodoc
class __$BibleChapterCopyWithImpl<$Res>
    implements _$BibleChapterCopyWith<$Res> {
  __$BibleChapterCopyWithImpl(this._self, this._then);

  final _BibleChapter _self;
  final $Res Function(_BibleChapter) _then;

/// Create a copy of BibleChapter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? book = null,Object? number = null,Object? blocks = null,}) {
  return _then(_BibleChapter(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as BibleVersion,book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BibleBook,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<ChapterBlock>,
  ));
}

/// Create a copy of BibleChapter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleVersionCopyWith<$Res> get version {
  
  return $BibleVersionCopyWith<$Res>(_self.version, (value) {
    return _then(_self.copyWith(version: value));
  });
}/// Create a copy of BibleChapter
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
