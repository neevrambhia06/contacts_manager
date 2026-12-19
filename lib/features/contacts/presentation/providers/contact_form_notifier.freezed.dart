// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_form_notifier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactFormState {

/// What the form showed when it opened.
 Map<ContactField, String> get initialTexts; Map<ContactField, String> get texts;/// The fields that may show an error: those the user has left, or all of
/// them after trying to save.
 Set<ContactField> get checkedFields;/// Stays true after a successful save, until the screen has closed.
 bool get isSubmitting;
/// Create a copy of ContactFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactFormStateCopyWith<ContactFormState> get copyWith => _$ContactFormStateCopyWithImpl<ContactFormState>(this as ContactFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContactFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactFormState&&const DeepCollectionEquality().equals(other.initialTexts, _this.initialTexts)&&const DeepCollectionEquality().equals(other.texts, _this.texts)&&const DeepCollectionEquality().equals(other.checkedFields, _this.checkedFields)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting));
}


@override
int get hashCode {
  final _this = this as ContactFormState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.initialTexts),const DeepCollectionEquality().hash(_this.texts),const DeepCollectionEquality().hash(_this.checkedFields),_this.isSubmitting);
}

@override
String toString() {
  final _this = this as ContactFormState;
  return 'ContactFormState(initialTexts: ${_this.initialTexts}, texts: ${_this.texts}, checkedFields: ${_this.checkedFields}, isSubmitting: ${_this.isSubmitting})';
}


}

/// @nodoc
abstract mixin class $ContactFormStateCopyWith<$Res>  {
  factory $ContactFormStateCopyWith(ContactFormState value, $Res Function(ContactFormState) _then) = _$ContactFormStateCopyWithImpl;
@useResult
$Res call({
 Map<ContactField, String> initialTexts, Map<ContactField, String> texts, Set<ContactField> checkedFields, bool isSubmitting
});




}
/// @nodoc
class _$ContactFormStateCopyWithImpl<$Res>
    implements $ContactFormStateCopyWith<$Res> {
  _$ContactFormStateCopyWithImpl(this._self, this._then);

  final ContactFormState _self;
  final $Res Function(ContactFormState) _then;

/// Create a copy of ContactFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? initialTexts = null,Object? texts = null,Object? checkedFields = null,Object? isSubmitting = null,}) {
  return _then(ContactFormState(
initialTexts: null == initialTexts ? _self.initialTexts : initialTexts // ignore: cast_nullable_to_non_nullable
as Map<ContactField, String>,texts: null == texts ? _self.texts : texts // ignore: cast_nullable_to_non_nullable
as Map<ContactField, String>,checkedFields: null == checkedFields ? _self.checkedFields : checkedFields // ignore: cast_nullable_to_non_nullable
as Set<ContactField>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactFormState].
extension ContactFormStatePatterns on ContactFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactFormState value)  $default,){
final _that = this;
switch (_that) {
case _ContactFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactFormState value)?  $default,){
final _that = this;
switch (_that) {
case _ContactFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<ContactField, String> initialTexts,  Map<ContactField, String> texts,  Set<ContactField> checkedFields,  bool isSubmitting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactFormState() when $default != null:
return $default(_that.initialTexts,_that.texts,_that.checkedFields,_that.isSubmitting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<ContactField, String> initialTexts,  Map<ContactField, String> texts,  Set<ContactField> checkedFields,  bool isSubmitting)  $default,) {final _that = this;
switch (_that) {
case _ContactFormState():
return $default(_that.initialTexts,_that.texts,_that.checkedFields,_that.isSubmitting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<ContactField, String> initialTexts,  Map<ContactField, String> texts,  Set<ContactField> checkedFields,  bool isSubmitting)?  $default,) {final _that = this;
switch (_that) {
case _ContactFormState() when $default != null:
return $default(_that.initialTexts,_that.texts,_that.checkedFields,_that.isSubmitting);case _:
  return null;

}
}

}

/// @nodoc


class _ContactFormState extends ContactFormState {
  const _ContactFormState({required  Map<ContactField, String> initialTexts, required  Map<ContactField, String> texts,  Set<ContactField> checkedFields = const {}, this.isSubmitting = false}): _initialTexts = initialTexts,_texts = texts,_checkedFields = checkedFields,super._();
  

/// What the form showed when it opened.
 final  Map<ContactField, String> _initialTexts;
/// What the form showed when it opened.
@override Map<ContactField, String> get initialTexts {
  if (_initialTexts is EqualUnmodifiableMapView) return _initialTexts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_initialTexts);
}

 final  Map<ContactField, String> _texts;
@override Map<ContactField, String> get texts {
  if (_texts is EqualUnmodifiableMapView) return _texts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_texts);
}

/// The fields that may show an error: those the user has left, or all of
/// them after trying to save.
 final  Set<ContactField> _checkedFields;
/// The fields that may show an error: those the user has left, or all of
/// them after trying to save.
@override@JsonKey() Set<ContactField> get checkedFields {
  if (_checkedFields is EqualUnmodifiableSetView) return _checkedFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_checkedFields);
}

/// Stays true after a successful save, until the screen has closed.
@override@JsonKey() final  bool isSubmitting;

/// Create a copy of ContactFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactFormStateCopyWith<_ContactFormState> get copyWith => __$ContactFormStateCopyWithImpl<_ContactFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactFormState&&const DeepCollectionEquality().equals(other.initialTexts, _initialTexts)&&const DeepCollectionEquality().equals(other.texts, _texts)&&const DeepCollectionEquality().equals(other.checkedFields, _checkedFields)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_initialTexts),const DeepCollectionEquality().hash(_texts),const DeepCollectionEquality().hash(_checkedFields),isSubmitting);
}

@override
String toString() {
    return 'ContactFormState(initialTexts: $initialTexts, texts: $texts, checkedFields: $checkedFields, isSubmitting: $isSubmitting)';
}


}

/// @nodoc
abstract mixin class _$ContactFormStateCopyWith<$Res> implements $ContactFormStateCopyWith<$Res> {
  factory _$ContactFormStateCopyWith(_ContactFormState value, $Res Function(_ContactFormState) _then) = __$ContactFormStateCopyWithImpl;
@override @useResult
$Res call({
 Map<ContactField, String> initialTexts, Map<ContactField, String> texts, Set<ContactField> checkedFields, bool isSubmitting
});




}
/// @nodoc
class __$ContactFormStateCopyWithImpl<$Res>
    implements _$ContactFormStateCopyWith<$Res> {
  __$ContactFormStateCopyWithImpl(this._self, this._then);

  final _ContactFormState _self;
  final $Res Function(_ContactFormState) _then;

/// Create a copy of ContactFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? initialTexts = null,Object? texts = null,Object? checkedFields = null,Object? isSubmitting = null,}) {
  return _then(_ContactFormState(
initialTexts: null == initialTexts ? _self._initialTexts : initialTexts // ignore: cast_nullable_to_non_nullable
as Map<ContactField, String>,texts: null == texts ? _self._texts : texts // ignore: cast_nullable_to_non_nullable
as Map<ContactField, String>,checkedFields: null == checkedFields ? _self._checkedFields : checkedFields // ignore: cast_nullable_to_non_nullable
as Set<ContactField>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
