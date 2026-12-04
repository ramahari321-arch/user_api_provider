import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

/// Model data untuk user.
///
/// Class ini menggunakan json_serializable untuk generate
/// method fromJson dan toJson secara otomatis.
@JsonSerializable(explicitToJson: true)
class User {
  final int id;
  final String name;
  final String username;
  final String email;
  final Address? address;
  final String phone;
  final String website;
  final Company company;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.address,
    required this.phone,
    required this.website,
    required this.company,
  });

  /// Membuat [User] dari JSON.
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  /// Konversi [User] ke JSON.
  Map<String, dynamic> toJson() => _$UserToJson(this);

  /// Inisial nama untuk avatar.
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}

/// Model untuk alamat user.
@JsonSerializable(explicitToJson: true)
class Address {
  final String street;
  final String suite;
  final String city;
  final String zipcode;
  final Geo geo;

  Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
    required this.geo,
  });

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);

  Map<String, dynamic> toJson() => _$AddressToJson(this);

  /// Alamat lengkap dalam satu baris.
  String get fullAddress => '$street, $suite, $city $zipcode';
}

/// Model untuk koordinat geografis user.
@JsonSerializable()
class Geo {
  final String lat;
  final String lng;

  Geo({
    required this.lat,
    required this.lng,
  });

  factory Geo.fromJson(Map<String, dynamic> json) => _$GeoFromJson(json);

  Map<String, dynamic> toJson() => _$GeoToJson(this);
}

/// Model untuk company.
@JsonSerializable()
class Company {
  final String name;
  final String catchPhrase;
  final String bs;

  Company({
    required this.name,
    required this.catchPhrase,
    required this.bs,
  });

  factory Company.fromJson(Map<String, dynamic> json) =>
      _$CompanyFromJson(json);

  Map<String, dynamic> toJson() => _$CompanyToJson(this);
}
