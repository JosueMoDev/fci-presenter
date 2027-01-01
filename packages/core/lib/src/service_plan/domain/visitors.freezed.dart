// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'visitors.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Visitors {

 String get message; List<String> get names; bool get passesAlone;
/// Create a copy of Visitors
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisitorsCopyWith<Visitors> get copyWith => _$VisitorsCopyWithImpl<Visitors>(this as Visitors, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Visitors;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Visitors&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.names, _this.names)&&(identical(other.passesAlone, _this.passesAlone) || other.passesAlone == _this.passesAlone));
}


@override
int get hashCode {
  final _this = this as Visitors;
  return Object.hash(runtimeType,_this.message,const DeepCollectionEquality().hash(_this.names),_this.passesAlone);
}

@override
String toString() {
  final _this = this as Visitors;
  return 'Visitors(message: ${_this.message}, names: ${_this.names}, passesAlone: ${_this.passesAlone})';
}


}

/// @nodoc
abstract mixin class $VisitorsCopyWith<$Res>  {
  factory $VisitorsCopyWith(Visitors value, $Res Function(Visitors) _then) = _$VisitorsCopyWithImpl;
@useResult
$Res call({
 String message, List<String> names, bool passesAlone
});




}
/// @nodoc
class _$VisitorsCopyWithImpl<$Res>
    implements $VisitorsCopyWith<$Res> {
  _$VisitorsCopyWithImpl(this._self, this._then);

  final Visitors _self;
  final $Res Function(Visitors) _then;

/// Create a copy of Visitors
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? names = null,Object? passesAlone = null,}) {
  return _then(Visitors(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as List<String>,passesAlone: null == passesAlone ? _self.passesAlone : passesAlone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Visitors].
extension VisitorsPatterns on Visitors {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Visitors value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Visitors() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Visitors value)  $default,){
final _that = this;
switch (_that) {
case _Visitors():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Visitors value)?  $default,){
final _that = this;
switch (_that) {
case _Visitors() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message,  List<String> names,  bool passesAlone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Visitors() when $default != null:
return $default(_that.message,_that.names,_that.passesAlone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message,  List<String> names,  bool passesAlone)  $default,) {final _that = this;
switch (_that) {
case _Visitors():
return $default(_that.message,_that.names,_that.passesAlone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message,  List<String> names,  bool passesAlone)?  $default,) {final _that = this;
switch (_that) {
case _Visitors() when $default != null:
return $default(_that.message,_that.names,_that.passesAlone);case _:
  return null;

}
}

}

/// @nodoc


class _Visitors extends Visitors {
  const _Visitors({this.message = Visitors.defaultMessage,  List<String> names = const <String>[], this.passesAlone = true}): _names = names,super._();
  

@override@JsonKey() final  String message;
 final  List<String> _names;
@override@JsonKey() List<String> get names {
  if (_names is EqualUnmodifiableListView) return _names;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_names);
}

@override@JsonKey() final  bool passesAlone;

/// Create a copy of Visitors
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisitorsCopyWith<_Visitors> get copyWith => __$VisitorsCopyWithImpl<_Visitors>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Visitors&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.names, _names)&&(identical(other.passesAlone, passesAlone) || other.passesAlone == passesAlone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,const DeepCollectionEquality().hash(_names),passesAlone);
}

@override
String toString() {
    return 'Visitors(message: $message, names: $names, passesAlone: $passesAlone)';
}


}

/// @nodoc
abstract mixin class _$VisitorsCopyWith<$Res> implements $VisitorsCopyWith<$Res> {
  factory _$VisitorsCopyWith(_Visitors value, $Res Function(_Visitors) _then) = __$VisitorsCopyWithImpl;
@override @useResult
$Res call({
 String message, List<String> names, bool passesAlone
});




}
/// @nodoc
class __$VisitorsCopyWithImpl<$Res>
    implements _$VisitorsCopyWith<$Res> {
  __$VisitorsCopyWithImpl(this._self, this._then);

  final _Visitors _self;
  final $Res Function(_Visitors) _then;

/// Create a copy of Visitors
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? names = null,Object? passesAlone = null,}) {
  return _then(_Visitors(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,names: null == names ? _self._names : names // ignore: cast_nullable_to_non_nullable
as List<String>,passesAlone: null == passesAlone ? _self.passesAlone : passesAlone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
