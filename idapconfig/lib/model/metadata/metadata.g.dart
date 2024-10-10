// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Metadata _$MetadataFromJson(Map<String, dynamic> json) => Metadata(
      orientations: (json['orientations'] as List<dynamic>?)
          ?.map((e) => Orientation.fromJson(e as Map<String, dynamic>))
          .toList(),
      monitoringLocationTypes: (json['monitoringLocationTypes']
              as List<dynamic>?)
          ?.map(
              (e) => MonitoringLocationType.fromJson(e as Map<String, dynamic>))
          .toList(),
      linesOfResolutions: (json['linesOfResolutions'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      maximumFrequencies: (json['maximumFrequencies'] as List<dynamic>?)
          ?.map((e) => (e as num).toDouble())
          .toList(),
      dataSendPeriodDetails: (json['dataSendPeriodDetails'] as List<dynamic>?)
          ?.map((e) => DataSendPeriodDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      acquisitionTypes: (json['acquisitionTypes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      revolutions: (json['revolutions'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      averaging: (json['averaging'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      averages: (json['averages'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      windows:
          (json['windows'] as List<dynamic>?)?.map((e) => e as String).toList(),
      overlappings: (json['overlappings'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$MetadataToJson(Metadata instance) => <String, dynamic>{
      'orientations': instance.orientations,
      'monitoringLocationTypes': instance.monitoringLocationTypes,
      'linesOfResolutions': instance.linesOfResolutions,
      'maximumFrequencies': instance.maximumFrequencies,
      'dataSendPeriodDetails': instance.dataSendPeriodDetails,
      'acquisitionTypes': instance.acquisitionTypes,
      'revolutions': instance.revolutions,
      'averaging': instance.averaging,
      'averages': instance.averages,
      'windows': instance.windows,
      'overlappings': instance.overlappings,
    };

Orientation _$OrientationFromJson(Map<String, dynamic> json) => Orientation(
      code: json['code'] as String?,
      displayLabel: json['displayLabel'] as String?,
      labelX: json['labelX'] as String?,
      labelY: json['labelY'] as String?,
      labelZ: json['labelZ'] as String?,
    );

Map<String, dynamic> _$OrientationToJson(Orientation instance) =>
    <String, dynamic>{
      'code': instance.code,
      'displayLabel': instance.displayLabel,
      'labelX': instance.labelX,
      'labelY': instance.labelY,
      'labelZ': instance.labelZ,
    };

MonitoringLocationType _$MonitoringLocationTypeFromJson(
        Map<String, dynamic> json) =>
    MonitoringLocationType(
      id: (json['id'] as num?)?.toInt(),
      code: json['code'] as String?,
      displayName: json['displayName'] as String?,
    );

Map<String, dynamic> _$MonitoringLocationTypeToJson(
        MonitoringLocationType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'displayName': instance.displayName,
    };

DataSendPeriodDetail _$DataSendPeriodDetailFromJson(
        Map<String, dynamic> json) =>
    DataSendPeriodDetail(
      fmax: (json['fmax'] as num?)?.toDouble(),
      lor: (json['lor'] as num?)?.toInt(),
      dsp: (json['dsp'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DataSendPeriodDetailToJson(
        DataSendPeriodDetail instance) =>
    <String, dynamic>{
      'fmax': instance.fmax,
      'lor': instance.lor,
      'dsp': instance.dsp,
    };
