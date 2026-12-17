import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_dto.freezed.dart';
part 'contact_dto.g.dart';

/// A user as dummyjson sends it, flattened to the fields the app uses.
///
/// Read-only: what we send to the API is built from a `ContactDraft`.
@Freezed(toJson: false)
abstract class ContactDto with _$ContactDto {
  const factory ContactDto({
    required int id,
    @JsonKey(fromJson: _textOrEmpty) required String firstName,
    @JsonKey(fromJson: _textOrNull) String? lastName,
    @JsonKey(fromJson: _textOrNull) String? email,
    @JsonKey(fromJson: _textOrNull) String? phone,
    @JsonKey(name: 'image', fromJson: _textOrNull) String? imageUrl,
    @JsonKey(readValue: _readCity, fromJson: _textOrNull) String? city,
    @JsonKey(readValue: _readCompany, fromJson: _textOrNull) String? company,

    /// Kept as text because it is not valid ISO 8601, e.g. "1996-5-30".
    @JsonKey(fromJson: _textOrNull) String? birthDate,
    @JsonKey(fromJson: _textOrNull) String? gender,
  }) = _ContactDto;

  factory ContactDto.fromJson(Map<String, dynamic> json) =>
      _$ContactDtoFromJson(json);
}

/// Blank text and values of the wrong type both count as missing, so one odd
/// field cannot fail a whole page.
String? _textOrNull(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

String _textOrEmpty(Object? value) => _textOrNull(value) ?? '';

Object? _readCity(Map<dynamic, dynamic> json, String _) =>
    _readNested(json['address'], 'city');

Object? _readCompany(Map<dynamic, dynamic> json, String _) =>
    _readNested(json['company'], 'name');

Object? _readNested(Object? parent, String key) =>
    parent is Map ? parent[key] : null;
