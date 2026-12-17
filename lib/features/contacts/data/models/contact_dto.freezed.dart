// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContactDto {

 int get id;@JsonKey(fromJson: _textOrEmpty) String get firstName;@JsonKey(fromJson: _textOrNull) String? get lastName;@JsonKey(fromJson: _textOrNull) String? get email;@JsonKey(fromJson: _textOrNull) String? get phone;@JsonKey(name: 'image', fromJson: _textOrNull) String? get imageUrl;@JsonKey(readValue: _readCity, fromJson: _textOrNull) String? get city;@JsonKey(readValue: _readCompany, fromJson: _textOrNull) String? get company;/// Kept as text because it is not valid ISO 8601, e.g. "1996-5-30".
@JsonKey(fromJson: _textOrNull) String? get birthDate;@JsonKey(fromJson: _textOrNull) String? get gender;
/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactDtoCopyWith<ContactDto> get copyWith => _$ContactDtoCopyWithImpl<ContactDto>(this as ContactDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContactDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.company, _this.company) || other.company == _this.company)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.gender, _this.gender) || other.gender == _this.gender));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContactDto;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.email,_this.phone,_this.imageUrl,_this.city,_this.company,_this.birthDate,_this.gender);
}

@override
String toString() {
  final _this = this as ContactDto;
  return 'ContactDto(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, phone: ${_this.phone}, imageUrl: ${_this.imageUrl}, city: ${_this.city}, company: ${_this.company}, birthDate: ${_this.birthDate}, gender: ${_this.gender})';
}


}

/// @nodoc
abstract mixin class $ContactDtoCopyWith<$Res>  {
  factory $ContactDtoCopyWith(ContactDto value, $Res Function(ContactDto) _then) = _$ContactDtoCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(fromJson: _textOrEmpty) String firstName,@JsonKey(fromJson: _textOrNull) String? lastName,@JsonKey(fromJson: _textOrNull) String? email,@JsonKey(fromJson: _textOrNull) String? phone,@JsonKey(name: 'image', fromJson: _textOrNull) String? imageUrl,@JsonKey(readValue: _readCity, fromJson: _textOrNull) String? city,@JsonKey(readValue: _readCompany, fromJson: _textOrNull) String? company,@JsonKey(fromJson: _textOrNull) String? birthDate,@JsonKey(fromJson: _textOrNull) String? gender
});




}
/// @nodoc
class _$ContactDtoCopyWithImpl<$Res>
    implements $ContactDtoCopyWith<$Res> {
  _$ContactDtoCopyWithImpl(this._self, this._then);

  final ContactDto _self;
  final $Res Function(ContactDto) _then;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = freezed,Object? email = freezed,Object? phone = freezed,Object? imageUrl = freezed,Object? city = freezed,Object? company = freezed,Object? birthDate = freezed,Object? gender = freezed,}) {
  return _then(ContactDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactDto].
extension ContactDtoPatterns on ContactDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactDto value)  $default,){
final _that = this;
switch (_that) {
case _ContactDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactDto value)?  $default,){
final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(fromJson: _textOrEmpty)  String firstName, @JsonKey(fromJson: _textOrNull)  String? lastName, @JsonKey(fromJson: _textOrNull)  String? email, @JsonKey(fromJson: _textOrNull)  String? phone, @JsonKey(name: 'image', fromJson: _textOrNull)  String? imageUrl, @JsonKey(readValue: _readCity, fromJson: _textOrNull)  String? city, @JsonKey(readValue: _readCompany, fromJson: _textOrNull)  String? company, @JsonKey(fromJson: _textOrNull)  String? birthDate, @JsonKey(fromJson: _textOrNull)  String? gender)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.city,_that.company,_that.birthDate,_that.gender);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(fromJson: _textOrEmpty)  String firstName, @JsonKey(fromJson: _textOrNull)  String? lastName, @JsonKey(fromJson: _textOrNull)  String? email, @JsonKey(fromJson: _textOrNull)  String? phone, @JsonKey(name: 'image', fromJson: _textOrNull)  String? imageUrl, @JsonKey(readValue: _readCity, fromJson: _textOrNull)  String? city, @JsonKey(readValue: _readCompany, fromJson: _textOrNull)  String? company, @JsonKey(fromJson: _textOrNull)  String? birthDate, @JsonKey(fromJson: _textOrNull)  String? gender)  $default,) {final _that = this;
switch (_that) {
case _ContactDto():
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.city,_that.company,_that.birthDate,_that.gender);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(fromJson: _textOrEmpty)  String firstName, @JsonKey(fromJson: _textOrNull)  String? lastName, @JsonKey(fromJson: _textOrNull)  String? email, @JsonKey(fromJson: _textOrNull)  String? phone, @JsonKey(name: 'image', fromJson: _textOrNull)  String? imageUrl, @JsonKey(readValue: _readCity, fromJson: _textOrNull)  String? city, @JsonKey(readValue: _readCompany, fromJson: _textOrNull)  String? company, @JsonKey(fromJson: _textOrNull)  String? birthDate, @JsonKey(fromJson: _textOrNull)  String? gender)?  $default,) {final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.city,_that.company,_that.birthDate,_that.gender);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ContactDto implements ContactDto {
  const _ContactDto({required this.id, @JsonKey(fromJson: _textOrEmpty) required this.firstName, @JsonKey(fromJson: _textOrNull) this.lastName, @JsonKey(fromJson: _textOrNull) this.email, @JsonKey(fromJson: _textOrNull) this.phone, @JsonKey(name: 'image', fromJson: _textOrNull) this.imageUrl, @JsonKey(readValue: _readCity, fromJson: _textOrNull) this.city, @JsonKey(readValue: _readCompany, fromJson: _textOrNull) this.company, @JsonKey(fromJson: _textOrNull) this.birthDate, @JsonKey(fromJson: _textOrNull) this.gender});
  factory _ContactDto.fromJson(Map<String, dynamic> json) => _$ContactDtoFromJson(json);

@override final  int id;
@override@JsonKey(fromJson: _textOrEmpty) final  String firstName;
@override@JsonKey(fromJson: _textOrNull) final  String? lastName;
@override@JsonKey(fromJson: _textOrNull) final  String? email;
@override@JsonKey(fromJson: _textOrNull) final  String? phone;
@override@JsonKey(name: 'image', fromJson: _textOrNull) final  String? imageUrl;
@override@JsonKey(readValue: _readCity, fromJson: _textOrNull) final  String? city;
@override@JsonKey(readValue: _readCompany, fromJson: _textOrNull) final  String? company;
/// Kept as text because it is not valid ISO 8601, e.g. "1996-5-30".
@override@JsonKey(fromJson: _textOrNull) final  String? birthDate;
@override@JsonKey(fromJson: _textOrNull) final  String? gender;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactDtoCopyWith<_ContactDto> get copyWith => __$ContactDtoCopyWithImpl<_ContactDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactDto&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.city, city) || other.city == city)&&(identical(other.company, company) || other.company == company)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.gender, gender) || other.gender == gender));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,email,phone,imageUrl,city,company,birthDate,gender);
}

@override
String toString() {
    return 'ContactDto(id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, imageUrl: $imageUrl, city: $city, company: $company, birthDate: $birthDate, gender: $gender)';
}


}

/// @nodoc
abstract mixin class _$ContactDtoCopyWith<$Res> implements $ContactDtoCopyWith<$Res> {
  factory _$ContactDtoCopyWith(_ContactDto value, $Res Function(_ContactDto) _then) = __$ContactDtoCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(fromJson: _textOrEmpty) String firstName,@JsonKey(fromJson: _textOrNull) String? lastName,@JsonKey(fromJson: _textOrNull) String? email,@JsonKey(fromJson: _textOrNull) String? phone,@JsonKey(name: 'image', fromJson: _textOrNull) String? imageUrl,@JsonKey(readValue: _readCity, fromJson: _textOrNull) String? city,@JsonKey(readValue: _readCompany, fromJson: _textOrNull) String? company,@JsonKey(fromJson: _textOrNull) String? birthDate,@JsonKey(fromJson: _textOrNull) String? gender
});




}
/// @nodoc
class __$ContactDtoCopyWithImpl<$Res>
    implements _$ContactDtoCopyWith<$Res> {
  __$ContactDtoCopyWithImpl(this._self, this._then);

  final _ContactDto _self;
  final $Res Function(_ContactDto) _then;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = freezed,Object? email = freezed,Object? phone = freezed,Object? imageUrl = freezed,Object? city = freezed,Object? company = freezed,Object? birthDate = freezed,Object? gender = freezed,}) {
  return _then(_ContactDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
