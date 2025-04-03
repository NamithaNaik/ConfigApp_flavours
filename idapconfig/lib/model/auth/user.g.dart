// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      id: (json['id'] as num).toInt(),
      userName: json['userName'] as String?,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      language: json['language'] as String,
      scopeSelector:
          ScopeSelector.fromJson(json['scopeSelector'] as Map<String, dynamic>),
      admin: json['admin'] as bool,
      loggedIn: json['loggedIn'] as bool,
      unitPreference: json['unitPreference'] as String?,
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'userName': instance.userName,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'email': instance.email,
      'phoneNumber': instance.phoneNumber,
      'language': instance.language,
      'scopeSelector': instance.scopeSelector.toJson(),
      'admin': instance.admin,
      'loggedIn': instance.loggedIn,
      'unitPreference': instance.unitPreference,
    };

ScopeSelector _$ScopeSelectorFromJson(Map<String, dynamic> json) =>
    ScopeSelector(
      subOrganizations: (json['subOrganizations'] as List<dynamic>)
          .map((e) => SubOrganization.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ScopeSelectorToJson(ScopeSelector instance) =>
    <String, dynamic>{
      'subOrganizations':
          instance.subOrganizations.map((e) => e.toJson()).toList(),
    };

SubOrganization _$SubOrganizationFromJson(Map<String, dynamic> json) =>
    SubOrganization(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      organizationType: json['organizationType'] as String,
      plants: (json['plants'] as List<dynamic>)
          .map((e) => Plant.fromJson(e as Map<String, dynamic>))
          .toList(),
      defaultLanguage: json['defaultLanguage'] as String,
      fftWaveformEnable: json['fftWaveformEnable'] as bool,
      smsEnable: json['smsEnable'] as bool,
      odrEnable: json['odrEnable'] as bool,
      fftAnnotationEnable: json['fftAnnotationEnable'] as bool,
      root: json['root'] as bool,
    );

Map<String, dynamic> _$SubOrganizationToJson(SubOrganization instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'organizationType': instance.organizationType,
      'plants': instance.plants,
      'defaultLanguage': instance.defaultLanguage,
      'fftWaveformEnable': instance.fftWaveformEnable,
      'smsEnable': instance.smsEnable,
      'odrEnable': instance.odrEnable,
      'fftAnnotationEnable': instance.fftAnnotationEnable,
      'root': instance.root,
    };

Plant _$PlantFromJson(Map<String, dynamic> json) => Plant(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      permissions: json['permissions'] as String?,
    );

Map<String, dynamic> _$PlantToJson(Plant instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'permissions': instance.permissions,
    };
