// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'styled_text.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TextMark {

 TextFormat get format; int get start; int get end;
/// Create a copy of TextMark
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextMarkCopyWith<TextMark> get copyWith => _$TextMarkCopyWithImpl<TextMark>(this as TextMark, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TextMark;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TextMark&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as TextMark;
  return Object.hash(runtimeType,_this.format,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as TextMark;
  return 'TextMark(format: ${_this.format}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $TextMarkCopyWith<$Res>  {
  factory $TextMarkCopyWith(TextMark value, $Res Function(TextMark) _then) = _$TextMarkCopyWithImpl;
@useResult
$Res call({
 TextFormat format, int start, int end
});




}
/// @nodoc
class _$TextMarkCopyWithImpl<$Res>
    implements $TextMarkCopyWith<$Res> {
  _$TextMarkCopyWithImpl(this._self, this._then);

  final TextMark _self;
  final $Res Function(TextMark) _then;

/// Create a copy of TextMark
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? start = null,Object? end = null,}) {
  return _then(TextMark(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TextFormat,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TextMark].
extension TextMarkPatterns on TextMark {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TextMark value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TextMark() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TextMark value)  $default,){
final _that = this;
switch (_that) {
case _TextMark():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TextMark value)?  $default,){
final _that = this;
switch (_that) {
case _TextMark() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TextFormat format,  int start,  int end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TextMark() when $default != null:
return $default(_that.format,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TextFormat format,  int start,  int end)  $default,) {final _that = this;
switch (_that) {
case _TextMark():
return $default(_that.format,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TextFormat format,  int start,  int end)?  $default,) {final _that = this;
switch (_that) {
case _TextMark() when $default != null:
return $default(_that.format,_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc


class _TextMark implements TextMark {
  const _TextMark({required this.format, required this.start, required this.end});
  

@override final  TextFormat format;
@override final  int start;
@override final  int end;

/// Create a copy of TextMark
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TextMarkCopyWith<_TextMark> get copyWith => __$TextMarkCopyWithImpl<_TextMark>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TextMark&&(identical(other.format, format) || other.format == format)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode {
    return Object.hash(runtimeType,format,start,end);
}

@override
String toString() {
    return 'TextMark(format: $format, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$TextMarkCopyWith<$Res> implements $TextMarkCopyWith<$Res> {
  factory _$TextMarkCopyWith(_TextMark value, $Res Function(_TextMark) _then) = __$TextMarkCopyWithImpl;
@override @useResult
$Res call({
 TextFormat format, int start, int end
});




}
/// @nodoc
class __$TextMarkCopyWithImpl<$Res>
    implements _$TextMarkCopyWith<$Res> {
  __$TextMarkCopyWithImpl(this._self, this._then);

  final _TextMark _self;
  final $Res Function(_TextMark) _then;

/// Create a copy of TextMark
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? start = null,Object? end = null,}) {
  return _then(_TextMark(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TextFormat,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$StyledText {

 String get text; List<TextMark> get marks;
/// Create a copy of StyledText
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StyledTextCopyWith<StyledText> get copyWith => _$StyledTextCopyWithImpl<StyledText>(this as StyledText, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StyledText;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StyledText&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.marks, _this.marks));
}


@override
int get hashCode {
  final _this = this as StyledText;
  return Object.hash(runtimeType,_this.text,const DeepCollectionEquality().hash(_this.marks));
}

@override
String toString() {
  final _this = this as StyledText;
  return 'StyledText(text: ${_this.text}, marks: ${_this.marks})';
}


}

/// @nodoc
abstract mixin class $StyledTextCopyWith<$Res>  {
  factory $StyledTextCopyWith(StyledText value, $Res Function(StyledText) _then) = _$StyledTextCopyWithImpl;
@useResult
$Res call({
 String text, List<TextMark> marks
});




}
/// @nodoc
class _$StyledTextCopyWithImpl<$Res>
    implements $StyledTextCopyWith<$Res> {
  _$StyledTextCopyWithImpl(this._self, this._then);

  final StyledText _self;
  final $Res Function(StyledText) _then;

/// Create a copy of StyledText
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? marks = null,}) {
  return _then(StyledText(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<TextMark>,
  ));
}

}


/// Adds pattern-matching-related methods to [StyledText].
extension StyledTextPatterns on StyledText {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StyledText value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StyledText() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StyledText value)  $default,){
final _that = this;
switch (_that) {
case _StyledText():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StyledText value)?  $default,){
final _that = this;
switch (_that) {
case _StyledText() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  List<TextMark> marks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StyledText() when $default != null:
return $default(_that.text,_that.marks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  List<TextMark> marks)  $default,) {final _that = this;
switch (_that) {
case _StyledText():
return $default(_that.text,_that.marks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  List<TextMark> marks)?  $default,) {final _that = this;
switch (_that) {
case _StyledText() when $default != null:
return $default(_that.text,_that.marks);case _:
  return null;

}
}

}

/// @nodoc


class _StyledText extends StyledText {
  const _StyledText(this.text, { List<TextMark> marks = const <TextMark>[]}): _marks = marks,super._();
  

@override final  String text;
 final  List<TextMark> _marks;
@override@JsonKey() List<TextMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}


/// Create a copy of StyledText
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StyledTextCopyWith<_StyledText> get copyWith => __$StyledTextCopyWithImpl<_StyledText>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StyledText&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.marks, _marks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,const DeepCollectionEquality().hash(_marks));
}

@override
String toString() {
    return 'StyledText(text: $text, marks: $marks)';
}


}

/// @nodoc
abstract mixin class _$StyledTextCopyWith<$Res> implements $StyledTextCopyWith<$Res> {
  factory _$StyledTextCopyWith(_StyledText value, $Res Function(_StyledText) _then) = __$StyledTextCopyWithImpl;
@override @useResult
$Res call({
 String text, List<TextMark> marks
});




}
/// @nodoc
class __$StyledTextCopyWithImpl<$Res>
    implements _$StyledTextCopyWith<$Res> {
  __$StyledTextCopyWithImpl(this._self, this._then);

  final _StyledText _self;
  final $Res Function(_StyledText) _then;

/// Create a copy of StyledText
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? marks = null,}) {
  return _then(_StyledText(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<TextMark>,
  ));
}


}

// dart format on
