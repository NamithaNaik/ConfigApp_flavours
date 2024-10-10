import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:json_annotation/json_annotation.dart';

part 'monitoring_location.g.dart';

@JsonSerializable()
class MonitoringLocation {
  MonitoringLocation({
    this.id,
    this.label,
    this.machines,
    this.deviceName,
    this.machineName,
    this.specs,
    this.activationDate,
    this.isActive,
    this.alarmCount,
    this.state,
    this.devices,
    this.orientation,
    this.monitorSpecsJSON,
    this.rssi,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'label')
  final String? label;

  @JsonKey(name: 'machines')
  final Machine? machines;

  @JsonKey(name: 'deviceName')
  final String? deviceName;

  @JsonKey(name: 'machineName')
  final String? machineName;

  @JsonKey(name: 'specs')
  final String? specs;

  @JsonKey(name: 'activationDate')
  final int? activationDate;

  @JsonKey(name: 'isActive')
  final bool? isActive;

  @JsonKey(name: 'alarmCount')
  final int? alarmCount;

  @JsonKey(name: 'state')
  final String? state;

  @JsonKey(name: 'devices')
  final DeviceIdentifier? devices;

  @JsonKey(name: 'orientation')
  final Orientation? orientation;

  @JsonKey(name: 'monitorSpecsJSON')
  final MonitorSpecs? monitorSpecsJSON;

  @JsonKey(name: 'rssi')
  final int? rssi;

  factory MonitoringLocation.fromJson(Map<String, dynamic> json) => _$MonitoringLocationFromJson(json);

  Map<String, dynamic> toJson() => _$MonitoringLocationToJson(this);
}

@JsonSerializable()
class Machine {
  Machine({
    this.id,
    this.label,
    this.machineGroups,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'label')
  final String? label;

  @JsonKey(name: 'machineGroups')
  final MachineGroup? machineGroups;

  factory Machine.fromJson(Map<String, dynamic> json) => _$MachineFromJson(json);

  Map<String, dynamic> toJson() => _$MachineToJson(this);
}

@JsonSerializable()
class MachineGroup {
  MachineGroup({
    this.id,
    this.name,
    this.areas,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'name')
  final String? name;

  @JsonKey(name: 'areas')
  final Area? areas;

  factory MachineGroup.fromJson(Map<String, dynamic> json) => _$MachineGroupFromJson(json);

  Map<String, dynamic> toJson() => _$MachineGroupToJson(this);
}

@JsonSerializable()
class Area {
  Area({
    this.id,
    this.name,
    this.plants,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'name')
  final String? name;

  @JsonKey(name: 'plants')
  final Plant? plants;

  factory Area.fromJson(Map<String, dynamic> json) => _$AreaFromJson(json);

  Map<String, dynamic> toJson() => _$AreaToJson(this);
}

@JsonSerializable()
class DeviceIdentifier {
  DeviceIdentifier({
    this.deviceIdentifier,
    this.isActive,
  });

  @JsonKey(name: 'deviceIdentifier')
  final String? deviceIdentifier;

  @JsonKey(name: 'isActive')
  final bool? isActive;

  factory DeviceIdentifier.fromJson(Map<String, dynamic> json) => _$DeviceIdentifierFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceIdentifierToJson(this);
}

@JsonSerializable()
class Orientation {
  Orientation({
    this.code,
    this.displayLabel,
  });

  @JsonKey(name: 'code')
  final String? code;

  @JsonKey(name: 'displayLabel')
  final String? displayLabel;

  factory Orientation.fromJson(Map<String, dynamic> json) => _$OrientationFromJson(json);

  Map<String, dynamic> toJson() => _$OrientationToJson(this);
}

@JsonSerializable()
class MonitorSpecs {
  MonitorSpecs({
    this.ledControl,
    this.spectralMonitoring,
    this.additionalAttrs,
    this.conditions,
    this.diagnostics,
    this.features,
  });

  @JsonKey(name: 'led_control')
  final List<int>? ledControl;

  @JsonKey(name: 'spectral_monitoring')
  final SpectralMonitoring? spectralMonitoring;

  @JsonKey(name: 'additional_attrs')
  final AdditionalAttrs? additionalAttrs;

  @JsonKey(name: 'conditions')
  final Conditions? conditions;

  @JsonKey(name: 'diagnostics')
  final List<dynamic>? diagnostics;

  @JsonKey(name: 'features')
  final List<String>? features;

  factory MonitorSpecs.fromJson(Map<String, dynamic> json) => _$MonitorSpecsFromJson(json);

  Map<String, dynamic> toJson() => _$MonitorSpecsToJson(this);
}

@JsonSerializable()
class SpectralMonitoring {
  SpectralMonitoring({
    this.linesOfResolution,
    this.maximumFrequency,
    this.minimumFrequency,
    this.gRange,
    this.numberOfAverages,
    this.overlapPercent,
    this.appId,
    this.acquisitionType,
    this.averaging,
    this.window,
    this.numberOfAverage,
    this.overlapping,
    this.numberOfRevolutions,
  });

  @JsonKey(name: 'lines_of_resolution')
  final int? linesOfResolution;

  @JsonKey(name: 'maximum_frequency')
  final double? maximumFrequency;

  @JsonKey(name: 'minimum_frequency')
  final double? minimumFrequency;

  @JsonKey(name: 'g_range')
  final int? gRange;

  @JsonKey(name: 'number_of_averages')
  final int? numberOfAverages;

  @JsonKey(name: 'overlap_percent')
  final int? overlapPercent;

  @JsonKey(name: 'appId')
  final int? appId;

  @JsonKey(name: 'acquisition_type')
  final dynamic acquisitionType;

  @JsonKey(name: 'averaging')
  final dynamic averaging;

  @JsonKey(name: 'window')
  final dynamic window;

  @JsonKey(name: 'number_of_average')
  final dynamic numberOfAverage;

  @JsonKey(name: 'overlapping')
  final dynamic overlapping;

  @JsonKey(name: 'number_of_revolutions')
  final dynamic numberOfRevolutions;

  factory SpectralMonitoring.fromJson(Map<String, dynamic> json) => _$SpectralMonitoringFromJson(json);

  Map<String, dynamic> toJson() => _$SpectralMonitoringToJson(this);
}

@JsonSerializable()
class AdditionalAttrs {
  AdditionalAttrs({
    this.bearingType,
    this.dsp,
    this.rotatingSpeed,
    this.rotatingSpeedType,
    this.rotatingSpeedRange,
    this.speedOfInterest,
    this.bearingType2,
    this.bearingType3,
    this.bdurTs,
    this.bdurFft,
    this.dcs,
    this.lubricationMethod1,
    this.lubricationMethod2,
    this.lubricationMethod3,
  });

  @JsonKey(name: 'bearing_type')
  final int? bearingType;

  @JsonKey(name: 'dsp')
  final int? dsp;

  @JsonKey(name: 'rotating_speed')
  final double? rotatingSpeed;

  @JsonKey(name: 'rotating_speed_type')
  final String? rotatingSpeedType;

  @JsonKey(name: 'rotating_speed_range')
  final RotatingSpeedRange? rotatingSpeedRange;

  @JsonKey(name: 'speed_of_interest')
  final SpeedOfInterest? speedOfInterest;

  @JsonKey(name: 'bearing_type_2')
  final dynamic bearingType2;

  @JsonKey(name: 'bearing_type_3')
  final dynamic bearingType3;

  @JsonKey(name: 'bdur_ts')
  final dynamic bdurTs;

  @JsonKey(name: 'bdur_fft')
  final dynamic bdurFft;

  @JsonKey(name: 'dcs')
  final dynamic dcs;

  @JsonKey(name: 'lubrication_method_1')
  final dynamic lubricationMethod1;

  @JsonKey(name: 'lubrication_method_2')
  final dynamic lubricationMethod2;

  @JsonKey(name: 'lubrication_method_3')
  final dynamic lubricationMethod3;

  factory AdditionalAttrs.fromJson(Map<String, dynamic> json) => _$AdditionalAttrsFromJson(json);

  Map<String, dynamic> toJson() => _$AdditionalAttrsToJson(this);
}

@JsonSerializable()
class RotatingSpeedRange {
  RotatingSpeedRange({
    this.from,
    this.to,
  });

  @JsonKey(name: 'from')
  final dynamic from;

  @JsonKey(name: 'to')
  final dynamic to;

  factory RotatingSpeedRange.fromJson(Map<String, dynamic> json) => _$RotatingSpeedRangeFromJson(json);

  Map<String, dynamic> toJson() => _$RotatingSpeedRangeToJson(this);
}
@JsonSerializable()
class SpeedOfInterest {
SpeedOfInterest({
this.min,
this.max,
});

@JsonKey(name: 'min')
final dynamic min;

@JsonKey(name: 'max')
final dynamic max;

factory SpeedOfInterest.fromJson(Map<String, dynamic> json) => _$SpeedOfInterestFromJson(json);

Map<String, dynamic> toJson() => _$SpeedOfInterestToJson(this);
}

@JsonSerializable()
class Conditions {
Conditions({
this.totalAcceleration,
this.xAxisVelocity,
this.yAxisVelocity,
this.zAxisVelocity,
this.temperature,
this.audio,
});

@JsonKey(name: 'Total Acceleration')
final Condition? totalAcceleration;

@JsonKey(name: 'X-axis Velocity')
final Condition? xAxisVelocity;

@JsonKey(name: 'Y-axis Velocity')
final Condition? yAxisVelocity;

@JsonKey(name: 'Z-axis Velocity')
final Condition? zAxisVelocity;

@JsonKey(name: 'Temperature')
final Condition? temperature;

@JsonKey(name: 'Audio')
final Condition? audio;

factory Conditions.fromJson(Map<String, dynamic> json) => _$ConditionsFromJson(json);

Map<String, dynamic> toJson() => _$ConditionsToJson(this);
}

@JsonSerializable()
class Condition {
Condition({
this.alertPreference,
this.alertBuffer,
this.repeatFrequency,
this.dashboardDial,
this.operational,
this.caution,
this.warning,
this.type,
this.spectralFeatures,
this.displayLabel,
this.featureType,
this.isNew,
this.unit,
this.recommendation,
});

@JsonKey(name: 'alertPreference')
final String? alertPreference;

@JsonKey(name: 'alertBuffer')
final int? alertBuffer;

@JsonKey(name: 'repeatFrequency')
final int? repeatFrequency;

@JsonKey(name: 'dashboardDial')
final bool? dashboardDial;

@JsonKey(name: 'Operational')
final Threshold? operational;

@JsonKey(name: 'Caution')
final Threshold? caution;

@JsonKey(name: 'Warning')
final Threshold? warning;

@JsonKey(name: 'type')
final dynamic type;

@JsonKey(name: 'spectral_features')
final dynamic spectralFeatures;

@JsonKey(name: 'displayLabel')
final dynamic displayLabel;

@JsonKey(name: 'featureType')
final dynamic featureType;

@JsonKey(name: 'isNew')
final dynamic isNew;

@JsonKey(name: 'unit')
final dynamic unit;

@JsonKey(name: 'recommendation')
final dynamic recommendation;

factory Condition.fromJson(Map<String, dynamic> json) => _$ConditionFromJson(json);

Map<String, dynamic> toJson() => _$ConditionToJson(this);
}

@JsonSerializable()
class Threshold {
Threshold({
this.thresholdValue,
});

@JsonKey(name: 'threshold_value')
final double? thresholdValue;

factory Threshold.fromJson(Map<String, dynamic> json) => _$ThresholdFromJson(json);

Map<String, dynamic> toJson() => _$ThresholdToJson(this);
}