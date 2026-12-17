// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContactDto _$ContactDtoFromJson(Map<String, dynamic> json) => _ContactDto(
  id: (json['id'] as num).toInt(),
  firstName: _textOrEmpty(json['firstName']),
  lastName: _textOrNull(json['lastName']),
  email: _textOrNull(json['email']),
  phone: _textOrNull(json['phone']),
  imageUrl: _textOrNull(json['image']),
  city: _textOrNull(_readCity(json, 'city')),
  company: _textOrNull(_readCompany(json, 'company')),
  birthDate: _textOrNull(json['birthDate']),
  gender: _textOrNull(json['gender']),
);
