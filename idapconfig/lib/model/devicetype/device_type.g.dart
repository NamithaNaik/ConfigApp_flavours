// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceType _$DeviceTypeFromJson(Map<String, dynamic> json) => DeviceType(
      id: (json['id'] as num).toInt(),
      organization:
          Organization.fromJson(json['organization'] as Map<String, dynamic>),
      organizationName: json['organizationName'] as String,
      name: json['name'] as String,
      activationDate: (json['activationDate'] as num).toInt(),
      isActive: json['isActive'] as bool,
      sourceLocale: json['sourceLocale'] as String,
      version: (json['version'] as num).toInt(),
      translationColumns: json['translationColumns'] as String,
    );

Map<String, dynamic> _$DeviceTypeToJson(DeviceType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'organization': instance.organization,
      'organizationName': instance.organizationName,
      'name': instance.name,
      'activationDate': instance.activationDate,
      'isActive': instance.isActive,
      'sourceLocale': instance.sourceLocale,
      'version': instance.version,
      'translationColumns': instance.translationColumns,
    };

Organization _$OrganizationFromJson(Map<String, dynamic> json) => Organization(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      organizationType: json['organizationType'] as String,
      specs: json['specs'],
      puveyorName: json['puveyorName'],
      isActive: json['isActive'] as bool,
      accountId: json['accountId'] as String,
      domainName: json['domainName'],
      fftWaveformEnable: json['fftWaveformEnable'] as bool,
      smsEnable: json['smsEnable'] as bool,
      fftAnnotationEnable: json['fftAnnotationEnable'] as bool,
      odrEnable: json['odrEnable'] as bool,
      thirdPartyApps: json['thirdPartyApps'] as List<dynamic>,
      sourceLocale: json['sourceLocale'] as String,
      version: (json['version'] as num).toInt(),
      translationColumns: json['translationColumns'] as String,
      hibernateLazyInitializer: json['hibernateLazyInitializer'],
    );

Map<String, dynamic> _$OrganizationToJson(Organization instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'organizationType': instance.organizationType,
      'specs': instance.specs,
      'puveyorName': instance.puveyorName,
      'isActive': instance.isActive,
      'accountId': instance.accountId,
      'domainName': instance.domainName,
      'fftWaveformEnable': instance.fftWaveformEnable,
      'smsEnable': instance.smsEnable,
      'fftAnnotationEnable': instance.fftAnnotationEnable,
      'odrEnable': instance.odrEnable,
      'thirdPartyApps': instance.thirdPartyApps,
      'sourceLocale': instance.sourceLocale,
      'version': instance.version,
      'translationColumns': instance.translationColumns,
      'hibernateLazyInitializer': instance.hibernateLazyInitializer,
    };
