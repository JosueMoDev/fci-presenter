// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_origin.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContentOrigin {

 String get module; String get id;
/// Create a copy of ContentOrigin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentOriginCopyWith<ContentOrigin> get copyWith => _$ContentOriginCopyWithImpl<ContentOrigin>(this as ContentOrigin, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContentOrigin;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentOrigin&&(identical(other.module, _this.module) || other.module == _this.module)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as ContentOrigin;
  return Object.hash(runtimeType,_this.module,_this.id);
}

@override
String toString() {
  final _this = this as ContentOrigin;
  return 'ContentOrigin(module: ${_this.module}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $ContentOriginCopyWith<$Res>  {
  factory $ContentOriginCopyWith(ContentOrigin value, $Res Function(ContentOrigin) _then) = _$ContentOriginCopyWithImpl;
@useResult
$Res call({
 String module, String id
});




}
/// @nodoc
class _$ContentOriginCopyWithImpl<$Res>
    implements $ContentOriginCopyWith<$Res> {
  _$ContentOriginCopyWithImpl(this._self, this._then);

  final ContentOrigin _self;
  final $Res Function(ContentOrigin) _then;

/// Create a copy of ContentOrigin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? module = null,Object? id = null,}) {
  return _then(ContentOrigin(
module: null == module ? _self.module : module // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentOrigin].
extension ContentOriginPatterns on ContentOrigin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentOrigin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentOrigin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentOrigin value)  $default,){
final _that = this;
switch (_that) {
case _ContentOrigin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentOrigin value)?  $default,){
final _that = this;
switch (_that) {
case _ContentOrigin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String module,  String id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentOrigin() when $default != null:
return $default(_that.module,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String module,  String id)  $default,) {final _that = this;
switch (_that) {
case _ContentOrigin():
return $default(_that.module,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String module,  String id)?  $default,) {final _that = this;
switch (_that) {
case _ContentOrigin() when $default != null:
return $default(_that.module,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _ContentOrigin implements ContentOrigin {
  const _ContentOrigin({required this.module, required this.id});
  

@override final  String module;
@override final  String id;

/// Create a copy of ContentOrigin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentOriginCopyWith<_ContentOrigin> get copyWith => __$ContentOriginCopyWithImpl<_ContentOrigin>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentOrigin&&(identical(other.module, module) || other.module == module)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,module,id);
}

@override
String toString() {
    return 'ContentOrigin(module: $module, id: $id)';
}


}

/// @nodoc
abstract mixin class _$ContentOriginCopyWith<$Res> implements $ContentOriginCopyWith<$Res> {
  factory _$ContentOriginCopyWith(_ContentOrigin value, $Res Function(_ContentOrigin) _then) = __$ContentOriginCopyWithImpl;
@override @useResult
$Res call({
 String module, String id
});




}
/// @nodoc
class __$ContentOriginCopyWithImpl<$Res>
    implements _$ContentOriginCopyWith<$Res> {
  __$ContentOriginCopyWithImpl(this._self, this._then);

  final _ContentOrigin _self;
  final $Res Function(_ContentOrigin) _then;

/// Create a copy of ContentOrigin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? module = null,Object? id = null,}) {
  return _then(_ContentOrigin(
module: null == module ? _self.module : module // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
