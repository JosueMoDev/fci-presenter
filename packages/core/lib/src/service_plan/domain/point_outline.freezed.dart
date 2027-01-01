// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'point_outline.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutlineLine {

 String get id; StyledText get text; bool get isSubpoint;
/// Create a copy of OutlineLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutlineLineCopyWith<OutlineLine> get copyWith => _$OutlineLineCopyWithImpl<OutlineLine>(this as OutlineLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutlineLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutlineLine&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.isSubpoint, _this.isSubpoint) || other.isSubpoint == _this.isSubpoint));
}


@override
int get hashCode {
  final _this = this as OutlineLine;
  return Object.hash(runtimeType,_this.id,_this.text,_this.isSubpoint);
}

@override
String toString() {
  final _this = this as OutlineLine;
  return 'OutlineLine(id: ${_this.id}, text: ${_this.text}, isSubpoint: ${_this.isSubpoint})';
}


}

/// @nodoc
abstract mixin class $OutlineLineCopyWith<$Res>  {
  factory $OutlineLineCopyWith(OutlineLine value, $Res Function(OutlineLine) _then) = _$OutlineLineCopyWithImpl;
@useResult
$Res call({
 String id, StyledText text, bool isSubpoint
});


$StyledTextCopyWith<$Res> get text;

}
/// @nodoc
class _$OutlineLineCopyWithImpl<$Res>
    implements $OutlineLineCopyWith<$Res> {
  _$OutlineLineCopyWithImpl(this._self, this._then);

  final OutlineLine _self;
  final $Res Function(OutlineLine) _then;

/// Create a copy of OutlineLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? isSubpoint = null,}) {
  return _then(OutlineLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as StyledText,isSubpoint: null == isSubpoint ? _self.isSubpoint : isSubpoint // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of OutlineLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StyledTextCopyWith<$Res> get text {
  
  return $StyledTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}
}


/// Adds pattern-matching-related methods to [OutlineLine].
extension OutlineLinePatterns on OutlineLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutlineLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutlineLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutlineLine value)  $default,){
final _that = this;
switch (_that) {
case _OutlineLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutlineLine value)?  $default,){
final _that = this;
switch (_that) {
case _OutlineLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  StyledText text,  bool isSubpoint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutlineLine() when $default != null:
return $default(_that.id,_that.text,_that.isSubpoint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  StyledText text,  bool isSubpoint)  $default,) {final _that = this;
switch (_that) {
case _OutlineLine():
return $default(_that.id,_that.text,_that.isSubpoint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  StyledText text,  bool isSubpoint)?  $default,) {final _that = this;
switch (_that) {
case _OutlineLine() when $default != null:
return $default(_that.id,_that.text,_that.isSubpoint);case _:
  return null;

}
}

}

/// @nodoc


class _OutlineLine implements OutlineLine {
  const _OutlineLine({required this.id, this.text = const StyledText(''), this.isSubpoint = false});
  

@override final  String id;
@override@JsonKey() final  StyledText text;
@override@JsonKey() final  bool isSubpoint;

/// Create a copy of OutlineLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutlineLineCopyWith<_OutlineLine> get copyWith => __$OutlineLineCopyWithImpl<_OutlineLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutlineLine&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.isSubpoint, isSubpoint) || other.isSubpoint == isSubpoint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,text,isSubpoint);
}

@override
String toString() {
    return 'OutlineLine(id: $id, text: $text, isSubpoint: $isSubpoint)';
}


}

/// @nodoc
abstract mixin class _$OutlineLineCopyWith<$Res> implements $OutlineLineCopyWith<$Res> {
  factory _$OutlineLineCopyWith(_OutlineLine value, $Res Function(_OutlineLine) _then) = __$OutlineLineCopyWithImpl;
@override @useResult
$Res call({
 String id, StyledText text, bool isSubpoint
});


@override $StyledTextCopyWith<$Res> get text;

}
/// @nodoc
class __$OutlineLineCopyWithImpl<$Res>
    implements _$OutlineLineCopyWith<$Res> {
  __$OutlineLineCopyWithImpl(this._self, this._then);

  final _OutlineLine _self;
  final $Res Function(_OutlineLine) _then;

/// Create a copy of OutlineLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? isSubpoint = null,}) {
  return _then(_OutlineLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as StyledText,isSubpoint: null == isSubpoint ? _self.isSubpoint : isSubpoint // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of OutlineLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StyledTextCopyWith<$Res> get text {
  
  return $StyledTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}
}

/// @nodoc
mixin _$PointOutline {

 List<OutlineLine> get lines;
/// Create a copy of PointOutline
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PointOutlineCopyWith<PointOutline> get copyWith => _$PointOutlineCopyWithImpl<PointOutline>(this as PointOutline, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PointOutline;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PointOutline&&const DeepCollectionEquality().equals(other.lines, _this.lines));
}


@override
int get hashCode {
  final _this = this as PointOutline;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.lines));
}

@override
String toString() {
  final _this = this as PointOutline;
  return 'PointOutline(lines: ${_this.lines})';
}


}

/// @nodoc
abstract mixin class $PointOutlineCopyWith<$Res>  {
  factory $PointOutlineCopyWith(PointOutline value, $Res Function(PointOutline) _then) = _$PointOutlineCopyWithImpl;
@useResult
$Res call({
 List<OutlineLine> lines
});




}
/// @nodoc
class _$PointOutlineCopyWithImpl<$Res>
    implements $PointOutlineCopyWith<$Res> {
  _$PointOutlineCopyWithImpl(this._self, this._then);

  final PointOutline _self;
  final $Res Function(PointOutline) _then;

/// Create a copy of PointOutline
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,}) {
  return _then(PointOutline(
null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<OutlineLine>,
  ));
}

}


/// Adds pattern-matching-related methods to [PointOutline].
extension PointOutlinePatterns on PointOutline {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PointOutline value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PointOutline() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PointOutline value)  $default,){
final _that = this;
switch (_that) {
case _PointOutline():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PointOutline value)?  $default,){
final _that = this;
switch (_that) {
case _PointOutline() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OutlineLine> lines)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PointOutline() when $default != null:
return $default(_that.lines);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OutlineLine> lines)  $default,) {final _that = this;
switch (_that) {
case _PointOutline():
return $default(_that.lines);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OutlineLine> lines)?  $default,) {final _that = this;
switch (_that) {
case _PointOutline() when $default != null:
return $default(_that.lines);case _:
  return null;

}
}

}

/// @nodoc


class _PointOutline extends PointOutline {
  const _PointOutline( List<OutlineLine> lines): _lines = lines,super._();
  

 final  List<OutlineLine> _lines;
@override List<OutlineLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of PointOutline
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PointOutlineCopyWith<_PointOutline> get copyWith => __$PointOutlineCopyWithImpl<_PointOutline>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PointOutline&&const DeepCollectionEquality().equals(other.lines, _lines));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines));
}

@override
String toString() {
    return 'PointOutline(lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$PointOutlineCopyWith<$Res> implements $PointOutlineCopyWith<$Res> {
  factory _$PointOutlineCopyWith(_PointOutline value, $Res Function(_PointOutline) _then) = __$PointOutlineCopyWithImpl;
@override @useResult
$Res call({
 List<OutlineLine> lines
});




}
/// @nodoc
class __$PointOutlineCopyWithImpl<$Res>
    implements _$PointOutlineCopyWith<$Res> {
  __$PointOutlineCopyWithImpl(this._self, this._then);

  final _PointOutline _self;
  final $Res Function(_PointOutline) _then;

/// Create a copy of PointOutline
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,}) {
  return _then(_PointOutline(
null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<OutlineLine>,
  ));
}


}

// dart format on
