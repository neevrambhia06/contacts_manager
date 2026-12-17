// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Contact {

/// Generated on the device, so a contact has a stable id before (and
/// whether or not) the server ever gives it one.
 String get localId; int? get remoteId; String get firstName; String? get lastName; String? get email; String? get phone; String? get imageUrl; String? get city; String? get company; DateTime? get birthDate; String? get gender; SyncStatus get syncStatus;/// True for contacts created on this device. It stays true after the
/// create has synced, because dummyjson does not store them. Later updates
/// and deletes have nothing to change on the server, so they are not sent.
 bool get isLocalOnly; DateTime get updatedAt;
/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactCopyWith<Contact> get copyWith => _$ContactCopyWithImpl<Contact>(this as Contact, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Contact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Contact&&(identical(other.localId, _this.localId) || other.localId == _this.localId)&&(identical(other.remoteId, _this.remoteId) || other.remoteId == _this.remoteId)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.company, _this.company) || other.company == _this.company)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.syncStatus, _this.syncStatus) || other.syncStatus == _this.syncStatus)&&(identical(other.isLocalOnly, _this.isLocalOnly) || other.isLocalOnly == _this.isLocalOnly)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Contact;
  return Object.hash(runtimeType,_this.localId,_this.remoteId,_this.firstName,_this.lastName,_this.email,_this.phone,_this.imageUrl,_this.city,_this.company,_this.birthDate,_this.gender,_this.syncStatus,_this.isLocalOnly,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Contact;
  return 'Contact(localId: ${_this.localId}, remoteId: ${_this.remoteId}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, phone: ${_this.phone}, imageUrl: ${_this.imageUrl}, city: ${_this.city}, company: ${_this.company}, birthDate: ${_this.birthDate}, gender: ${_this.gender}, syncStatus: ${_this.syncStatus}, isLocalOnly: ${_this.isLocalOnly}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ContactCopyWith<$Res>  {
  factory $ContactCopyWith(Contact value, $Res Function(Contact) _then) = _$ContactCopyWithImpl;
@useResult
$Res call({
 String localId, int? remoteId, String firstName, String? lastName, String? email, String? phone, String? imageUrl, String? city, String? company, DateTime? birthDate, String? gender, SyncStatus syncStatus, bool isLocalOnly, DateTime updatedAt
});




}
/// @nodoc
class _$ContactCopyWithImpl<$Res>
    implements $ContactCopyWith<$Res> {
  _$ContactCopyWithImpl(this._self, this._then);

  final Contact _self;
  final $Res Function(Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? localId = null,Object? remoteId = freezed,Object? firstName = null,Object? lastName = freezed,Object? email = freezed,Object? phone = freezed,Object? imageUrl = freezed,Object? city = freezed,Object? company = freezed,Object? birthDate = freezed,Object? gender = freezed,Object? syncStatus = null,Object? isLocalOnly = null,Object? updatedAt = null,}) {
  return _then(Contact(
localId: null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,remoteId: freezed == remoteId ? _self.remoteId : remoteId // ignore: cast_nullable_to_non_nullable
as int?,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as SyncStatus,isLocalOnly: null == isLocalOnly ? _self.isLocalOnly : isLocalOnly // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Contact].
extension ContactPatterns on Contact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Contact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Contact value)  $default,){
final _that = this;
switch (_that) {
case _Contact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Contact value)?  $default,){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String localId,  int? remoteId,  String firstName,  String? lastName,  String? email,  String? phone,  String? imageUrl,  String? city,  String? company,  DateTime? birthDate,  String? gender,  SyncStatus syncStatus,  bool isLocalOnly,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.localId,_that.remoteId,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.city,_that.company,_that.birthDate,_that.gender,_that.syncStatus,_that.isLocalOnly,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String localId,  int? remoteId,  String firstName,  String? lastName,  String? email,  String? phone,  String? imageUrl,  String? city,  String? company,  DateTime? birthDate,  String? gender,  SyncStatus syncStatus,  bool isLocalOnly,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Contact():
return $default(_that.localId,_that.remoteId,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.city,_that.company,_that.birthDate,_that.gender,_that.syncStatus,_that.isLocalOnly,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String localId,  int? remoteId,  String firstName,  String? lastName,  String? email,  String? phone,  String? imageUrl,  String? city,  String? company,  DateTime? birthDate,  String? gender,  SyncStatus syncStatus,  bool isLocalOnly,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.localId,_that.remoteId,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.city,_that.company,_that.birthDate,_that.gender,_that.syncStatus,_that.isLocalOnly,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Contact extends Contact {
  const _Contact({required this.localId, this.remoteId, required this.firstName, this.lastName, this.email, this.phone, this.imageUrl, this.city, this.company, this.birthDate, this.gender, required this.syncStatus, required this.isLocalOnly, required this.updatedAt}): super._();
  

/// Generated on the device, so a contact has a stable id before (and
/// whether or not) the server ever gives it one.
@override final  String localId;
@override final  int? remoteId;
@override final  String firstName;
@override final  String? lastName;
@override final  String? email;
@override final  String? phone;
@override final  String? imageUrl;
@override final  String? city;
@override final  String? company;
@override final  DateTime? birthDate;
@override final  String? gender;
@override final  SyncStatus syncStatus;
/// True for contacts created on this device. It stays true after the
/// create has synced, because dummyjson does not store them. Later updates
/// and deletes have nothing to change on the server, so they are not sent.
@override final  bool isLocalOnly;
@override final  DateTime updatedAt;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactCopyWith<_Contact> get copyWith => __$ContactCopyWithImpl<_Contact>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Contact&&(identical(other.localId, localId) || other.localId == localId)&&(identical(other.remoteId, remoteId) || other.remoteId == remoteId)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.city, city) || other.city == city)&&(identical(other.company, company) || other.company == company)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.syncStatus, syncStatus) || other.syncStatus == syncStatus)&&(identical(other.isLocalOnly, isLocalOnly) || other.isLocalOnly == isLocalOnly)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,localId,remoteId,firstName,lastName,email,phone,imageUrl,city,company,birthDate,gender,syncStatus,isLocalOnly,updatedAt);
}

@override
String toString() {
    return 'Contact(localId: $localId, remoteId: $remoteId, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, imageUrl: $imageUrl, city: $city, company: $company, birthDate: $birthDate, gender: $gender, syncStatus: $syncStatus, isLocalOnly: $isLocalOnly, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ContactCopyWith<$Res> implements $ContactCopyWith<$Res> {
  factory _$ContactCopyWith(_Contact value, $Res Function(_Contact) _then) = __$ContactCopyWithImpl;
@override @useResult
$Res call({
 String localId, int? remoteId, String firstName, String? lastName, String? email, String? phone, String? imageUrl, String? city, String? company, DateTime? birthDate, String? gender, SyncStatus syncStatus, bool isLocalOnly, DateTime updatedAt
});




}
/// @nodoc
class __$ContactCopyWithImpl<$Res>
    implements _$ContactCopyWith<$Res> {
  __$ContactCopyWithImpl(this._self, this._then);

  final _Contact _self;
  final $Res Function(_Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? localId = null,Object? remoteId = freezed,Object? firstName = null,Object? lastName = freezed,Object? email = freezed,Object? phone = freezed,Object? imageUrl = freezed,Object? city = freezed,Object? company = freezed,Object? birthDate = freezed,Object? gender = freezed,Object? syncStatus = null,Object? isLocalOnly = null,Object? updatedAt = null,}) {
  return _then(_Contact(
localId: null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,remoteId: freezed == remoteId ? _self.remoteId : remoteId // ignore: cast_nullable_to_non_nullable
as int?,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as SyncStatus,isLocalOnly: null == isLocalOnly ? _self.isLocalOnly : isLocalOnly // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
