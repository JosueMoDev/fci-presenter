// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'related_song.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RelatedSong {

 Song get song; List<String> get labels; String? get phrase;
/// Create a copy of RelatedSong
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RelatedSongCopyWith<RelatedSong> get copyWith => _$RelatedSongCopyWithImpl<RelatedSong>(this as RelatedSong, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RelatedSong;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RelatedSong&&(identical(other.song, _this.song) || other.song == _this.song)&&const DeepCollectionEquality().equals(other.labels, _this.labels)&&(identical(other.phrase, _this.phrase) || other.phrase == _this.phrase));
}


@override
int get hashCode {
  final _this = this as RelatedSong;
  return Object.hash(runtimeType,_this.song,const DeepCollectionEquality().hash(_this.labels),_this.phrase);
}

@override
String toString() {
  final _this = this as RelatedSong;
  return 'RelatedSong(song: ${_this.song}, labels: ${_this.labels}, phrase: ${_this.phrase})';
}


}

/// @nodoc
abstract mixin class $RelatedSongCopyWith<$Res>  {
  factory $RelatedSongCopyWith(RelatedSong value, $Res Function(RelatedSong) _then) = _$RelatedSongCopyWithImpl;
@useResult
$Res call({
 Song song, List<String> labels, String? phrase
});


$SongCopyWith<$Res> get song;

}
/// @nodoc
class _$RelatedSongCopyWithImpl<$Res>
    implements $RelatedSongCopyWith<$Res> {
  _$RelatedSongCopyWithImpl(this._self, this._then);

  final RelatedSong _self;
  final $Res Function(RelatedSong) _then;

/// Create a copy of RelatedSong
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? song = null,Object? labels = null,Object? phrase = freezed,}) {
  return _then(RelatedSong(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,phrase: freezed == phrase ? _self.phrase : phrase // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of RelatedSong
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongCopyWith<$Res> get song {
  
  return $SongCopyWith<$Res>(_self.song, (value) {
    return _then(_self.copyWith(song: value));
  });
}
}


/// Adds pattern-matching-related methods to [RelatedSong].
extension RelatedSongPatterns on RelatedSong {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RelatedSong value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RelatedSong() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RelatedSong value)  $default,){
final _that = this;
switch (_that) {
case _RelatedSong():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RelatedSong value)?  $default,){
final _that = this;
switch (_that) {
case _RelatedSong() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Song song,  List<String> labels,  String? phrase)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RelatedSong() when $default != null:
return $default(_that.song,_that.labels,_that.phrase);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Song song,  List<String> labels,  String? phrase)  $default,) {final _that = this;
switch (_that) {
case _RelatedSong():
return $default(_that.song,_that.labels,_that.phrase);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Song song,  List<String> labels,  String? phrase)?  $default,) {final _that = this;
switch (_that) {
case _RelatedSong() when $default != null:
return $default(_that.song,_that.labels,_that.phrase);case _:
  return null;

}
}

}

/// @nodoc


class _RelatedSong implements RelatedSong {
  const _RelatedSong({required this.song, required  List<String> labels, this.phrase}): _labels = labels;
  

@override final  Song song;
 final  List<String> _labels;
@override List<String> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}

@override final  String? phrase;

/// Create a copy of RelatedSong
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RelatedSongCopyWith<_RelatedSong> get copyWith => __$RelatedSongCopyWithImpl<_RelatedSong>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RelatedSong&&(identical(other.song, song) || other.song == song)&&const DeepCollectionEquality().equals(other.labels, _labels)&&(identical(other.phrase, phrase) || other.phrase == phrase));
}


@override
int get hashCode {
    return Object.hash(runtimeType,song,const DeepCollectionEquality().hash(_labels),phrase);
}

@override
String toString() {
    return 'RelatedSong(song: $song, labels: $labels, phrase: $phrase)';
}


}

/// @nodoc
abstract mixin class _$RelatedSongCopyWith<$Res> implements $RelatedSongCopyWith<$Res> {
  factory _$RelatedSongCopyWith(_RelatedSong value, $Res Function(_RelatedSong) _then) = __$RelatedSongCopyWithImpl;
@override @useResult
$Res call({
 Song song, List<String> labels, String? phrase
});


@override $SongCopyWith<$Res> get song;

}
/// @nodoc
class __$RelatedSongCopyWithImpl<$Res>
    implements _$RelatedSongCopyWith<$Res> {
  __$RelatedSongCopyWithImpl(this._self, this._then);

  final _RelatedSong _self;
  final $Res Function(_RelatedSong) _then;

/// Create a copy of RelatedSong
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? song = null,Object? labels = null,Object? phrase = freezed,}) {
  return _then(_RelatedSong(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,phrase: freezed == phrase ? _self.phrase : phrase // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of RelatedSong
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
