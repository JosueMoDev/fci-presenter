// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServicePlan {

 List<ServiceItem> get items; String get welcome; Sermon get sermon; Visitors get visitors; bool get canRecover;
/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicePlanCopyWith<ServicePlan> get copyWith => _$ServicePlanCopyWithImpl<ServicePlan>(this as ServicePlan, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServicePlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicePlan&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.welcome, _this.welcome) || other.welcome == _this.welcome)&&(identical(other.sermon, _this.sermon) || other.sermon == _this.sermon)&&(identical(other.visitors, _this.visitors) || other.visitors == _this.visitors)&&(identical(other.canRecover, _this.canRecover) || other.canRecover == _this.canRecover));
}


@override
int get hashCode {
  final _this = this as ServicePlan;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.welcome,_this.sermon,_this.visitors,_this.canRecover);
}

@override
String toString() {
  final _this = this as ServicePlan;
  return 'ServicePlan(items: ${_this.items}, welcome: ${_this.welcome}, sermon: ${_this.sermon}, visitors: ${_this.visitors}, canRecover: ${_this.canRecover})';
}


}

/// @nodoc
abstract mixin class $ServicePlanCopyWith<$Res>  {
  factory $ServicePlanCopyWith(ServicePlan value, $Res Function(ServicePlan) _then) = _$ServicePlanCopyWithImpl;
@useResult
$Res call({
 List<ServiceItem> items, String welcome, Sermon sermon, Visitors visitors, bool canRecover
});


$SermonCopyWith<$Res> get sermon;$VisitorsCopyWith<$Res> get visitors;

}
/// @nodoc
class _$ServicePlanCopyWithImpl<$Res>
    implements $ServicePlanCopyWith<$Res> {
  _$ServicePlanCopyWithImpl(this._self, this._then);

  final ServicePlan _self;
  final $Res Function(ServicePlan) _then;

/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? welcome = null,Object? sermon = null,Object? visitors = null,Object? canRecover = null,}) {
  return _then(ServicePlan(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ServiceItem>,welcome: null == welcome ? _self.welcome : welcome // ignore: cast_nullable_to_non_nullable
as String,sermon: null == sermon ? _self.sermon : sermon // ignore: cast_nullable_to_non_nullable
as Sermon,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as Visitors,canRecover: null == canRecover ? _self.canRecover : canRecover // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SermonCopyWith<$Res> get sermon {
  
  return $SermonCopyWith<$Res>(_self.sermon, (value) {
    return _then(_self.copyWith(sermon: value));
  });
}/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VisitorsCopyWith<$Res> get visitors {
  
  return $VisitorsCopyWith<$Res>(_self.visitors, (value) {
    return _then(_self.copyWith(visitors: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServicePlan].
extension ServicePlanPatterns on ServicePlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServicePlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServicePlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServicePlan value)  $default,){
final _that = this;
switch (_that) {
case _ServicePlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServicePlan value)?  $default,){
final _that = this;
switch (_that) {
case _ServicePlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ServiceItem> items,  String welcome,  Sermon sermon,  Visitors visitors,  bool canRecover)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServicePlan() when $default != null:
return $default(_that.items,_that.welcome,_that.sermon,_that.visitors,_that.canRecover);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ServiceItem> items,  String welcome,  Sermon sermon,  Visitors visitors,  bool canRecover)  $default,) {final _that = this;
switch (_that) {
case _ServicePlan():
return $default(_that.items,_that.welcome,_that.sermon,_that.visitors,_that.canRecover);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ServiceItem> items,  String welcome,  Sermon sermon,  Visitors visitors,  bool canRecover)?  $default,) {final _that = this;
switch (_that) {
case _ServicePlan() when $default != null:
return $default(_that.items,_that.welcome,_that.sermon,_that.visitors,_that.canRecover);case _:
  return null;

}
}

}

/// @nodoc


class _ServicePlan extends ServicePlan {
  const _ServicePlan({ List<ServiceItem> items = const <ServiceItem>[], this.welcome = defaultWelcome, this.sermon = const Sermon(), this.visitors = const Visitors(), this.canRecover = false}): _items = items,super._();
  

 final  List<ServiceItem> _items;
@override@JsonKey() List<ServiceItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  String welcome;
@override@JsonKey() final  Sermon sermon;
@override@JsonKey() final  Visitors visitors;
@override@JsonKey() final  bool canRecover;

/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServicePlanCopyWith<_ServicePlan> get copyWith => __$ServicePlanCopyWithImpl<_ServicePlan>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServicePlan&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.welcome, welcome) || other.welcome == welcome)&&(identical(other.sermon, sermon) || other.sermon == sermon)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.canRecover, canRecover) || other.canRecover == canRecover));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),welcome,sermon,visitors,canRecover);
}

@override
String toString() {
    return 'ServicePlan(items: $items, welcome: $welcome, sermon: $sermon, visitors: $visitors, canRecover: $canRecover)';
}


}

/// @nodoc
abstract mixin class _$ServicePlanCopyWith<$Res> implements $ServicePlanCopyWith<$Res> {
  factory _$ServicePlanCopyWith(_ServicePlan value, $Res Function(_ServicePlan) _then) = __$ServicePlanCopyWithImpl;
@override @useResult
$Res call({
 List<ServiceItem> items, String welcome, Sermon sermon, Visitors visitors, bool canRecover
});


@override $SermonCopyWith<$Res> get sermon;@override $VisitorsCopyWith<$Res> get visitors;

}
/// @nodoc
class __$ServicePlanCopyWithImpl<$Res>
    implements _$ServicePlanCopyWith<$Res> {
  __$ServicePlanCopyWithImpl(this._self, this._then);

  final _ServicePlan _self;
  final $Res Function(_ServicePlan) _then;

/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? welcome = null,Object? sermon = null,Object? visitors = null,Object? canRecover = null,}) {
  return _then(_ServicePlan(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ServiceItem>,welcome: null == welcome ? _self.welcome : welcome // ignore: cast_nullable_to_non_nullable
as String,sermon: null == sermon ? _self.sermon : sermon // ignore: cast_nullable_to_non_nullable
as Sermon,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as Visitors,canRecover: null == canRecover ? _self.canRecover : canRecover // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SermonCopyWith<$Res> get sermon {
  
  return $SermonCopyWith<$Res>(_self.sermon, (value) {
    return _then(_self.copyWith(sermon: value));
  });
}/// Create a copy of ServicePlan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VisitorsCopyWith<$Res> get visitors {
  
  return $VisitorsCopyWith<$Res>(_self.visitors, (value) {
    return _then(_self.copyWith(visitors: value));
  });
}
}

// dart format on
