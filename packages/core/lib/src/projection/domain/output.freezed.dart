// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'output.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Output {

 String get id; String get name; int get width; int get height; bool get hasOperator;
/// Create a copy of Output
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutputCopyWith<Output> get copyWith => _$OutputCopyWithImpl<Output>(this as Output, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Output;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Output&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.hasOperator, _this.hasOperator) || other.hasOperator == _this.hasOperator));
}


@override
int get hashCode {
  final _this = this as Output;
  return Object.hash(runtimeType,_this.id,_this.name,_this.width,_this.height,_this.hasOperator);
}

@override
String toString() {
  final _this = this as Output;
  return 'Output(id: ${_this.id}, name: ${_this.name}, width: ${_this.width}, height: ${_this.height}, hasOperator: ${_this.hasOperator})';
}


}

/// @nodoc
abstract mixin class $OutputCopyWith<$Res>  {
  factory $OutputCopyWith(Output value, $Res Function(Output) _then) = _$OutputCopyWithImpl;
@useResult
$Res call({
 String id, String name, int width, int height, bool hasOperator
});




}
/// @nodoc
class _$OutputCopyWithImpl<$Res>
    implements $OutputCopyWith<$Res> {
  _$OutputCopyWithImpl(this._self, this._then);

  final Output _self;
  final $Res Function(Output) _then;

/// Create a copy of Output
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? width = null,Object? height = null,Object? hasOperator = null,}) {
  return _then(Output(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,hasOperator: null == hasOperator ? _self.hasOperator : hasOperator // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Output].
extension OutputPatterns on Output {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Output value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Output() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Output value)  $default,){
final _that = this;
switch (_that) {
case _Output():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Output value)?  $default,){
final _that = this;
switch (_that) {
case _Output() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int width,  int height,  bool hasOperator)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Output() when $default != null:
return $default(_that.id,_that.name,_that.width,_that.height,_that.hasOperator);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int width,  int height,  bool hasOperator)  $default,) {final _that = this;
switch (_that) {
case _Output():
return $default(_that.id,_that.name,_that.width,_that.height,_that.hasOperator);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int width,  int height,  bool hasOperator)?  $default,) {final _that = this;
switch (_that) {
case _Output() when $default != null:
return $default(_that.id,_that.name,_that.width,_that.height,_that.hasOperator);case _:
  return null;

}
}

}

/// @nodoc


class _Output implements Output {
  const _Output({required this.id, required this.name, required this.width, required this.height, this.hasOperator = false});
  

@override final  String id;
@override final  String name;
@override final  int width;
@override final  int height;
@override@JsonKey() final  bool hasOperator;

/// Create a copy of Output
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutputCopyWith<_Output> get copyWith => __$OutputCopyWithImpl<_Output>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Output&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.hasOperator, hasOperator) || other.hasOperator == hasOperator));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,width,height,hasOperator);
}

@override
String toString() {
    return 'Output(id: $id, name: $name, width: $width, height: $height, hasOperator: $hasOperator)';
}


}

/// @nodoc
abstract mixin class _$OutputCopyWith<$Res> implements $OutputCopyWith<$Res> {
  factory _$OutputCopyWith(_Output value, $Res Function(_Output) _then) = __$OutputCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int width, int height, bool hasOperator
});




}
/// @nodoc
class __$OutputCopyWithImpl<$Res>
    implements _$OutputCopyWith<$Res> {
  __$OutputCopyWithImpl(this._self, this._then);

  final _Output _self;
  final $Res Function(_Output) _then;

/// Create a copy of Output
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? width = null,Object? height = null,Object? hasOperator = null,}) {
  return _then(_Output(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,hasOperator: null == hasOperator ? _self.hasOperator : hasOperator // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
