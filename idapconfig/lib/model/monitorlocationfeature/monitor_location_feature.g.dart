// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monitor_location_feature.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MonitorLocationFeature _$MonitorLocationFeatureFromJson(
        Map<String, dynamic> json) =>
    MonitorLocationFeature(
      monitorId: (json['monitorId'] as num?)?.toInt(),
      featureDetail: json['featureId'] == null
          ? null
          : FeatureDetail.fromJson(json['featureId'] as Map<String, dynamic>),
      idle: (json['idle'] as num?)?.toDouble(),
      operational: (json['operational'] as num?)?.toDouble(),
      caution: (json['caution'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$MonitorLocationFeatureToJson(
        MonitorLocationFeature instance) =>
    <String, dynamic>{
      'monitorId': instance.monitorId,
      'featureId': instance.featureDetail,
      'idle': instance.idle,
      'operational': instance.operational,
      'caution': instance.caution,
    };

FeatureDetail _$FeatureDetailFromJson(Map<String, dynamic> json) =>
    FeatureDetail(
      id: (json['id'] as num?)?.toInt(),
      featureName: json['featureName'] as String?,
      displayName: json['displayName'] as String?,
      featureCode: json['featureCode'] as String?,
      unit: json['unit'] as String?,
      unitAbbreviation: json['unitAbbreviation'] as String?,
    );

Map<String, dynamic> _$FeatureDetailToJson(FeatureDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'featureName': instance.featureName,
      'displayName': instance.displayName,
      'featureCode': instance.featureCode,
      'unit': instance.unit,
      'unitAbbreviation': instance.unitAbbreviation,
    };
