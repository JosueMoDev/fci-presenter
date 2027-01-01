// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'song_match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SongMatch {

 Song get song; int? get lineIndex; bool get isSimilar;
/// Create a copy of SongMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongMatchCopyWith<SongMatch> get copyWith => _$SongMatchCopyWithImpl<SongMatch>(this as SongMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SongMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SongMatch&&(identical(other.song, _this.song) || other.song == _this.song)&&(identical(other.lineIndex, _this.lineIndex) || other.lineIndex == _this.lineIndex)&&(identical(other.isSimilar, _this.isSimilar) || other.isSimilar == _this.isSimilar));
}


@override
int get hashCode {
  final _this = this as SongMatch;
  return Object.hash(runtimeType,_this.song,_this.lineIndex,_this.isSimilar);
}

@override
String toString() {
  final _this = this as SongMatch;
  return 'SongMatch(song: ${_this.song}, lineIndex: ${_this.lineIndex}, isSimilar: ${_this.isSimilar})';
}


}

/// @nodoc
abstract mixin class $SongMatchCopyWith<$Res>  {
  factory $SongMatchCopyWith(SongMatch value, $Res Function(SongMatch) _then) = _$SongMatchCopyWithImpl;
@useResult
$Res call({
 Song song, int? lineIndex, bool isSimilar
});


$SongCopyWith<$Res> get song;

}
/// @nodoc
class _$SongMatchCopyWithImpl<$Res>
    implements $SongMatchCopyWith<$Res> {
  _$SongMatchCopyWithImpl(this._self, this._then);

  final SongMatch _self;
  final $Res Function(SongMatch) _then;

/// Create a copy of SongMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? song = null,Object? lineIndex = freezed,Object? isSimilar = null,}) {
  return _then(SongMatch(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,lineIndex: freezed == lineIndex ? _self.lineIndex : lineIndex // ignore: cast_nullable_to_non_nullable
as int?,isSimilar: null == isSimilar ? _self.isSimilar : isSimilar // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SongMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongCopyWith<$Res> get song {
  
  return $SongCopyWith<$Res>(_self.song, (value) {
    return _then(_self.copyWith(song: value));
  });
}
}


/// Adds pattern-matching-related methods to [SongMatch].
extension SongMatchPatterns on SongMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SongMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SongMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SongMatch value)  $default,){
final _that = this;
switch (_that) {
case _SongMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SongMatch value)?  $default,){
final _that = this;
switch (_that) {
case _SongMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Song song,  int? lineIndex,  bool isSimilar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SongMatch() when $default != null:
return $default(_that.song,_that.lineIndex,_that.isSimilar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Song song,  int? lineIndex,  bool isSimilar)  $default,) {final _that = this;
switch (_that) {
case _SongMatch():
return $default(_that.song,_that.lineIndex,_that.isSimilar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Song song,  int? lineIndex,  bool isSimilar)?  $default,) {final _that = this;
switch (_that) {
case _SongMatch() when $default != null:
return $default(_that.song,_that.lineIndex,_that.isSimilar);case _:
  return null;

}
}

}

/// @nodoc


class _SongMatch implements SongMatch {
  const _SongMatch({required this.song, this.lineIndex, this.isSimilar = false});
  

@override final  Song song;
@override final  int? lineIndex;
@override@JsonKey() final  bool isSimilar;

/// Create a copy of SongMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SongMatchCopyWith<_SongMatch> get copyWith => __$SongMatchCopyWithImpl<_SongMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SongMatch&&(identical(other.song, song) || other.song == song)&&(identical(other.lineIndex, lineIndex) || other.lineIndex == lineIndex)&&(identical(other.isSimilar, isSimilar) || other.isSimilar == isSimilar));
}


@override
int get hashCode {
    return Object.hash(runtimeType,song,lineIndex,isSimilar);
}

@override
String toString() {
    return 'SongMatch(song: $song, lineIndex: $lineIndex, isSimilar: $isSimilar)';
}


}

/// @nodoc
abstract mixin class _$SongMatchCopyWith<$Res> implements $SongMatchCopyWith<$Res> {
  factory _$SongMatchCopyWith(_SongMatch value, $Res Function(_SongMatch) _then) = __$SongMatchCopyWithImpl;
@override @useResult
$Res call({
 Song song, int? lineIndex, bool isSimilar
});


@override $SongCopyWith<$Res> get song;

}
/// @nodoc
class __$SongMatchCopyWithImpl<$Res>
    implements _$SongMatchCopyWith<$Res> {
  __$SongMatchCopyWithImpl(this._self, this._then);

  final _SongMatch _self;
  final $Res Function(_SongMatch) _then;

/// Create a copy of SongMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? song = null,Object? lineIndex = freezed,Object? isSimilar = null,}) {
  return _then(_SongMatch(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,lineIndex: freezed == lineIndex ? _self.lineIndex : lineIndex // ignore: cast_nullable_to_non_nullable
as int?,isSimilar: null == isSimilar ? _self.isSimilar : isSimilar // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SongMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongCopyWith<$Res> get song {
  
  return $SongCopyWith<$Res>(_self.song, (value) {
    return _then(_self.copyWith(song: value));
  });
}
}

// dart format on
