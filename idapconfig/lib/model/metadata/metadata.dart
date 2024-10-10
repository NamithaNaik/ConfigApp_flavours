import 'package:json_annotation/json_annotation.dart';

part 'metadata.g.dart';

@JsonSerializable()
class Metadata {
  Metadata({
    this.orientations,
    this.monitoringLocationTypes,
    this.linesOfResolutions,
    this.maximumFrequencies,
    this.dataSendPeriodDetails,
    this.acquisitionTypes,
    this.revolutions,
    this.averaging,
    this.averages,
    this.windows,
    this.overlappings,
  });

  @JsonKey(name: 'orientations')
  final List<Orientation>? orientations;

  @JsonKey(name: 'monitoringLocationTypes')
  final List<MonitoringLocationType>? monitoringLocationTypes;

  @JsonKey(name: 'linesOfResolutions')
  final List<int>? linesOfResolutions;

  @JsonKey(name: 'maximumFrequencies')
  final List<double>? maximumFrequencies;

  @JsonKey(name: 'dataSendPeriodDetails')
  final List<DataSendPeriodDetail>? dataSendPeriodDetails;

  @JsonKey(name: 'acquisitionTypes')
  final List<String>? acquisitionTypes;

  @JsonKey(name: 'revolutions')
  final List<int>? revolutions;

  @JsonKey(name: 'averaging')
  final List<String>? averaging;

  @JsonKey(name: 'averages')
  final List<int>? averages;

  @JsonKey(name: 'windows')
  final List<String>? windows;

  @JsonKey(name: 'overlappings')
  final List<String>? overlappings;

  factory Metadata.fromJson(Map<String, dynamic> json) => _$MetadataFromJson(json);

  Map<String, dynamic> toJson() => _$MetadataToJson(this);
}

@JsonSerializable()
class Orientation {
  Orientation({
    this.code,
    this.displayLabel,
    this.labelX,
    this.labelY,
    this.labelZ,
  });

  @JsonKey(name: 'code')
  final String? code;

  @JsonKey(name: 'displayLabel')
  final String? displayLabel;

  @JsonKey(name: 'labelX')
  final String? labelX;

  @JsonKey(name: 'labelY')
  final String? labelY;

  @JsonKey(name: 'labelZ')
  final String? labelZ;

  factory Orientation.fromJson(Map<String, dynamic> json) => _$OrientationFromJson(json);

  Map<String, dynamic> toJson() => _$OrientationToJson(this);
}

@JsonSerializable()
class MonitoringLocationType {
  MonitoringLocationType({
    this.id,
    this.code,
    this.displayName,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'code')
  final String? code;

  @JsonKey(name: 'displayName')
  final String? displayName;

  factory MonitoringLocationType.fromJson(Map<String, dynamic> json) => _$MonitoringLocationTypeFromJson(json);

  Map<String, dynamic> toJson() => _$MonitoringLocationTypeToJson(this);
}

@JsonSerializable()
class DataSendPeriodDetail {
  DataSendPeriodDetail({
    this.fmax,
    this.lor,
    this.dsp,
  });

  @JsonKey(name: 'fmax')
  final double? fmax;

  @JsonKey(name: 'lor')
  final int? lor;

  @JsonKey(name: 'dsp')
  final int? dsp;

  factory DataSendPeriodDetail.fromJson(Map<String, dynamic> json) => _$DataSendPeriodDetailFromJson(json);

  Map<String, dynamic> toJson() => _$DataSendPeriodDetailToJson(this);
}