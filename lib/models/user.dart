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
  final String phone;
  final String website;
  final Company company;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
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
