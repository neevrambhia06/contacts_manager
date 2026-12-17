// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_search_notifier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactSearchState {

/// Empty when the user is not searching.
 String get query; List<Contact> get contacts; bool get isSearching;/// The server could not be asked, so only saved contacts were searched.
 bool get isOffline;
/// Create a copy of ContactSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactSearchStateCopyWith<ContactSearchState> get copyWith => _$ContactSearchStateCopyWithImpl<ContactSearchState>(this as ContactSearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContactSearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactSearchState&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.contacts, _this.contacts)&&(identical(other.isSearching, _this.isSearching) || other.isSearching == _this.isSearching)&&(identical(other.isOffline, _this.isOffline) || other.isOffline == _this.isOffline));
}


@override
int get hashCode {
  final _this = this as ContactSearchState;
  return Object.hash(runtimeType,_this.query,const DeepCollectionEquality().hash(_this.contacts),_this.isSearching,_this.isOffline);
}

@override
String toString() {
  final _this = this as ContactSearchState;
  return 'ContactSearchState(query: ${_this.query}, contacts: ${_this.contacts}, isSearching: ${_this.isSearching}, isOffline: ${_this.isOffline})';
}


}

/// @nodoc
abstract mixin class $ContactSearchStateCopyWith<$Res>  {
  factory $ContactSearchStateCopyWith(ContactSearchState value, $Res Function(ContactSearchState) _then) = _$ContactSearchStateCopyWithImpl;
@useResult
$Res call({
 String query, List<Contact> contacts, bool isSearching, bool isOffline
});




}
/// @nodoc
class _$ContactSearchStateCopyWithImpl<$Res>
    implements $ContactSearchStateCopyWith<$Res> {
  _$ContactSearchStateCopyWithImpl(this._self, this._then);

  final ContactSearchState _self;
  final $Res Function(ContactSearchState) _then;

/// Create a copy of ContactSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? contacts = null,Object? isSearching = null,Object? isOffline = null,}) {
  return _then(ContactSearchState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,isSearching: null == isSearching ? _self.isSearching : isSearching // ignore: cast_nullable_to_non_nullable
as bool,isOffline: null == isOffline ? _self.isOffline : isOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactSearchState].
extension ContactSearchStatePatterns on ContactSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactSearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactSearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactSearchState value)  $default,){
final _that = this;
switch (_that) {
case _ContactSearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactSearchState value)?  $default,){
final _that = this;
switch (_that) {
case _ContactSearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  List<Contact> contacts,  bool isSearching,  bool isOffline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactSearchState() when $default != null:
return $default(_that.query,_that.contacts,_that.isSearching,_that.isOffline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  List<Contact> contacts,  bool isSearching,  bool isOffline)  $default,) {final _that = this;
switch (_that) {
case _ContactSearchState():
return $default(_that.query,_that.contacts,_that.isSearching,_that.isOffline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  List<Contact> contacts,  bool isSearching,  bool isOffline)?  $default,) {final _that = this;
switch (_that) {
case _ContactSearchState() when $default != null:
return $default(_that.query,_that.contacts,_that.isSearching,_that.isOffline);case _:
  return null;

}
}

}

/// @nodoc


class _ContactSearchState implements ContactSearchState {
  const _ContactSearchState({this.query = '',  List<Contact> contacts = const [], this.isSearching = false, this.isOffline = false}): _contacts = contacts;
  

/// Empty when the user is not searching.
@override@JsonKey() final  String query;
 final  List<Contact> _contacts;
@override@JsonKey() List<Contact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

@override@JsonKey() final  bool isSearching;
/// The server could not be asked, so only saved contacts were searched.
@override@JsonKey() final  bool isOffline;

/// Create a copy of ContactSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactSearchStateCopyWith<_ContactSearchState> get copyWith => __$ContactSearchStateCopyWithImpl<_ContactSearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactSearchState&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.contacts, _contacts)&&(identical(other.isSearching, isSearching) || other.isSearching == isSearching)&&(identical(other.isOffline, isOffline) || other.isOffline == isOffline));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,const DeepCollectionEquality().hash(_contacts),isSearching,isOffline);
}

@override
String toString() {
    return 'ContactSearchState(query: $query, contacts: $contacts, isSearching: $isSearching, isOffline: $isOffline)';
}


}

/// @nodoc
abstract mixin class _$ContactSearchStateCopyWith<$Res> implements $ContactSearchStateCopyWith<$Res> {
  factory _$ContactSearchStateCopyWith(_ContactSearchState value, $Res Function(_ContactSearchState) _then) = __$ContactSearchStateCopyWithImpl;
@override @useResult
$Res call({
 String query, List<Contact> contacts, bool isSearching, bool isOffline
});




}
/// @nodoc
class __$ContactSearchStateCopyWithImpl<$Res>
    implements _$ContactSearchStateCopyWith<$Res> {
  __$ContactSearchStateCopyWithImpl(this._self, this._then);

  final _ContactSearchState _self;
  final $Res Function(_ContactSearchState) _then;

/// Create a copy of ContactSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? contacts = null,Object? isSearching = null,Object? isOffline = null,}) {
  return _then(_ContactSearchState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,isSearching: null == isSearching ? _self.isSearching : isSearching // ignore: cast_nullable_to_non_nullable
as bool,isOffline: null == isOffline ? _self.isOffline : isOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
