import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

part 'monitor_location_feature.g.dart';

@JsonSerializable()
class MonitorLocationFeature {
  @JsonKey(name: 'monitorId')
  int? monitorId;

  @JsonKey(name: 'featureId')
  FeatureDetail? featureDetail;

  @JsonKey(name: 'idle')
  double? idle;

  @JsonKey(name: 'operational')
  double? operational;

  @JsonKey(name: 'caution')
  double? caution;

  MonitorLocationFeature({
    this.monitorId,
    this.featureDetail,
    this.idle,
    this.operational,
    this.caution,
  });

  factory MonitorLocationFeature.fromJson(Map<String, dynamic> json) =>
      _$MonitorLocationFeatureFromJson(json);

  Map<String, dynamic> toJson() => _$MonitorLocationFeatureToJson(this);
}

@JsonSerializable()
class FeatureDetail {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'featureName')
  String? featureName;

  @JsonKey(name: 'displayName')
  String? displayName;

  @JsonKey(name: 'featureCode')
  String? featureCode;

  @JsonKey(name: 'unit')
  String? unit;

  @JsonKey(name: 'unitAbbreviation')
  String? unitAbbreviation;

  FeatureDetail({
    this.id,
    this.featureName,
    this.displayName,
    this.featureCode,
    this.unit,
    this.unitAbbreviation,
  });

  factory FeatureDetail.fromJson(Map<String, dynamic> json) =>
      _$FeatureDetailFromJson(json);

  Map<String, dynamic> toJson() => _$FeatureDetailToJson(this);
}

List<MonitorLocationFeature> monitorLocationFeatureFromJson(String str) {
  final jsonData = json.decode(str) as List<dynamic>;
  return jsonData
      .map((item) => MonitorLocationFeature.fromJson(item as Map<String, dynamic>))
      .toList();
}

String monitorLocationFeatureToJson(List<MonitorLocationFeature> data) {
  final jsonData = data.map((item) => item.toJson()).toList();
  return json.encode(jsonData);
}