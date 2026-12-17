// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_list_notifier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactListState {

 List<Contact> get contacts; bool get isLoading;/// Whether the server may have more pages.
 bool get hasMore;/// Why the last page did not load. The contacts are still shown.
 Failure? get failure;
/// Create a copy of ContactListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactListStateCopyWith<ContactListState> get copyWith => _$ContactListStateCopyWithImpl<ContactListState>(this as ContactListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContactListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactListState&&const DeepCollectionEquality().equals(other.contacts, _this.contacts)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ContactListState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.contacts),_this.isLoading,_this.hasMore,_this.failure);
}

@override
String toString() {
  final _this = this as ContactListState;
  return 'ContactListState(contacts: ${_this.contacts}, isLoading: ${_this.isLoading}, hasMore: ${_this.hasMore}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ContactListStateCopyWith<$Res>  {
  factory $ContactListStateCopyWith(ContactListState value, $Res Function(ContactListState) _then) = _$ContactListStateCopyWithImpl;
@useResult
$Res call({
 List<Contact> contacts, bool isLoading, bool hasMore, Failure? failure
});




}
/// @nodoc
class _$ContactListStateCopyWithImpl<$Res>
    implements $ContactListStateCopyWith<$Res> {
  _$ContactListStateCopyWithImpl(this._self, this._then);

  final ContactListState _self;
  final $Res Function(ContactListState) _then;

/// Create a copy of ContactListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? contacts = null,Object? isLoading = null,Object? hasMore = null,Object? failure = freezed,}) {
  return _then(ContactListState(
contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactListState].
extension ContactListStatePatterns on ContactListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactListState value)  $default,){
final _that = this;
switch (_that) {
case _ContactListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactListState value)?  $default,){
final _that = this;
switch (_that) {
case _ContactListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Contact> contacts,  bool isLoading,  bool hasMore,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactListState() when $default != null:
return $default(_that.contacts,_that.isLoading,_that.hasMore,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Contact> contacts,  bool isLoading,  bool hasMore,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ContactListState():
return $default(_that.contacts,_that.isLoading,_that.hasMore,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Contact> contacts,  bool isLoading,  bool hasMore,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ContactListState() when $default != null:
return $default(_that.contacts,_that.isLoading,_that.hasMore,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ContactListState implements ContactListState {
  const _ContactListState({ List<Contact> contacts = const [], this.isLoading = true, this.hasMore = true, this.failure}): _contacts = contacts;
  

 final  List<Contact> _contacts;
@override@JsonKey() List<Contact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

@override@JsonKey() final  bool isLoading;
/// Whether the server may have more pages.
@override@JsonKey() final  bool hasMore;
/// Why the last page did not load. The contacts are still shown.
@override final  Failure? failure;

/// Create a copy of ContactListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactListStateCopyWith<_ContactListState> get copyWith => __$ContactListStateCopyWithImpl<_ContactListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactListState&&const DeepCollectionEquality().equals(other.contacts, _contacts)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_contacts),isLoading,hasMore,failure);
}

@override
String toString() {
    return 'ContactListState(contacts: $contacts, isLoading: $isLoading, hasMore: $hasMore, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ContactListStateCopyWith<$Res> implements $ContactListStateCopyWith<$Res> {
  factory _$ContactListStateCopyWith(_ContactListState value, $Res Function(_ContactListState) _then) = __$ContactListStateCopyWithImpl;
@override @useResult
$Res call({
 List<Contact> contacts, bool isLoading, bool hasMore, Failure? failure
});




}
/// @nodoc
class __$ContactListStateCopyWithImpl<$Res>
    implements _$ContactListStateCopyWith<$Res> {
  __$ContactListStateCopyWithImpl(this._self, this._then);

  final _ContactListState _self;
  final $Res Function(_ContactListState) _then;

/// Create a copy of ContactListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? contacts = null,Object? isLoading = null,Object? hasMore = null,Object? failure = freezed,}) {
  return _then(_ContactListState(
contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
