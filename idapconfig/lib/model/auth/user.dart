import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable(explicitToJson: true)
class User {
  final int id;
  final String? userName;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phoneNumber;
  final String language;
  final ScopeSelector scopeSelector;
  final bool admin;
  final bool loggedIn;
  final String? unitPreference;

  User({
    required this.id,
    this.userName,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phoneNumber,
    required this.language,
    required this.scopeSelector,
    required this.admin,
    required this.loggedIn,
    this.unitPreference,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ScopeSelector {
  final List<SubOrganization> subOrganizations;

  ScopeSelector({required this.subOrganizations});

  factory ScopeSelector.fromJson(Map<String, dynamic> json) => _$ScopeSelectorFromJson(json);
  Map<String, dynamic> toJson() => _$ScopeSelectorToJson(this);
}

@JsonSerializable()
class SubOrganization {
  final int id;
  final String name;
  final String organizationType;
  final List<Plant> plants;
  final String defaultLanguage;
  final bool fftWaveformEnable;
  final bool smsEnable;
  final bool odrEnable;
  final bool fftAnnotationEnable;
  final bool root;

  SubOrganization({
    required this.id,
    required this.name,
    required this.organizationType,
    required this.plants,
    required this.defaultLanguage,
    required this.fftWaveformEnable,
    required this.smsEnable,
    required this.odrEnable,
    required this.fftAnnotationEnable,
    required this.root,
  });

  factory SubOrganization.fromJson(Map<String, dynamic> json) => _$SubOrganizationFromJson(json);
  Map<String, dynamic> toJson() => _$SubOrganizationToJson(this);
}

@JsonSerializable()
class Plant {
  final int? id;
  final String? name;
  final String? permissions;

  Plant({
    this.id,
    this.name,
    this.permissions,
  });

  factory Plant.fromJson(Map<String, dynamic> json) => _$PlantFromJson(json);
  Map<String, dynamic> toJson() => _$PlantToJson(this);
}