// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monitoring_location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MonitoringLocation _$MonitoringLocationFromJson(Map<String, dynamic> json) =>
    MonitoringLocation(
      id: (json['id'] as num?)?.toInt(),
      label: json['label'] as String?,
      machines: json['machines'] == null
          ? null
          : Machine.fromJson(json['machines'] as Map<String, dynamic>),
      deviceName: json['deviceName'] as String?,
      machineName: json['machineName'] as String?,
      specs: json['specs'] as String?,
      activationDate: (json['activationDate'] as num?)?.toInt(),
      isActive: json['isActive'] as bool?,
      alarmCount: (json['alarmCount'] as num?)?.toInt(),
      state: json['state'] as String?,
      devices: json['devices'] == null
          ? null
          : DeviceIdentifier.fromJson(json['devices'] as Map<String, dynamic>),
      orientation: json['orientation'] == null
          ? null
          : Orientation.fromJson(json['orientation'] as Map<String, dynamic>),
      monitorSpecsJSON: json['monitorSpecsJSON'] == null
          ? null
          : MonitorSpecs.fromJson(
              json['monitorSpecsJSON'] as Map<String, dynamic>),
      rssi: (json['rssi'] as num?)?.toInt(),
    );

Map<String, dynamic> _$MonitoringLocationToJson(MonitoringLocation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'machines': instance.machines,
      'deviceName': instance.deviceName,
      'machineName': instance.machineName,
      'specs': instance.specs,
      'activationDate': instance.activationDate,
      'isActive': instance.isActive,
      'alarmCount': instance.alarmCount,
      'state': instance.state,
      'devices': instance.devices,
      'orientation': instance.orientation,
      'monitorSpecsJSON': instance.monitorSpecsJSON,
      'rssi': instance.rssi,
    };

Machine _$MachineFromJson(Map<String, dynamic> json) => Machine(
      id: (json['id'] as num?)?.toInt(),
      label: json['label'] as String?,
      machineGroups: json['machineGroups'] == null
          ? null
          : MachineGroup.fromJson(
              json['machineGroups'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MachineToJson(Machine instance) => <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'machineGroups': instance.machineGroups,
    };

MachineGroup _$MachineGroupFromJson(Map<String, dynamic> json) => MachineGroup(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      areas: json['areas'] == null
          ? null
          : Area.fromJson(json['areas'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MachineGroupToJson(MachineGroup instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'areas': instance.areas,
    };

Area _$AreaFromJson(Map<String, dynamic> json) => Area(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      plants: json['plants'] == null
          ? null
          : Plant.fromJson(json['plants'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AreaToJson(Area instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'plants': instance.plants,
    };

DeviceIdentifier _$DeviceIdentifierFromJson(Map<String, dynamic> json) =>
    DeviceIdentifier(
      deviceIdentifier: json['deviceIdentifier'] as String?,
      isActive: json['isActive'] as bool?,
    );

Map<String, dynamic> _$DeviceIdentifierToJson(DeviceIdentifier instance) =>
    <String, dynamic>{
      'deviceIdentifier': instance.deviceIdentifier,
      'isActive': instance.isActive,
    };

Orientation _$OrientationFromJson(Map<String, dynamic> json) => Orientation(
      code: json['code'] as String?,
      displayLabel: json['displayLabel'] as String?,
    );

Map<String, dynamic> _$OrientationToJson(Orientation instance) =>
    <String, dynamic>{
      'code': instance.code,
      'displayLabel': instance.displayLabel,
    };

MonitorSpecs _$MonitorSpecsFromJson(Map<String, dynamic> json) => MonitorSpecs(
      ledControl: (json['led_control'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      spectralMonitoring: json['spectral_monitoring'] == null
          ? null
          : SpectralMonitoring.fromJson(
              json['spectral_monitoring'] as Map<String, dynamic>),
      additionalAttrs: json['additional_attrs'] == null
          ? null
          : AdditionalAttrs.fromJson(
              json['additional_attrs'] as Map<String, dynamic>),
      conditions: json['conditions'] == null
          ? null
          : Conditions.fromJson(json['conditions'] as Map<String, dynamic>),
      diagnostics: json['diagnostics'] as List<dynamic>?,
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$MonitorSpecsToJson(MonitorSpecs instance) =>
    <String, dynamic>{
      'led_control': instance.ledControl,
      'spectral_monitoring': instance.spectralMonitoring,
      'additional_attrs': instance.additionalAttrs,
      'conditions': instance.conditions,
      'diagnostics': instance.diagnostics,
      'features': instance.features,
    };

SpectralMonitoring _$SpectralMonitoringFromJson(Map<String, dynamic> json) =>
    SpectralMonitoring(
      linesOfResolution: (json['lines_of_resolution'] as num?)?.toInt(),
      maximumFrequency: (json['maximum_frequency'] as num?)?.toDouble(),
      minimumFrequency: (json['minimum_frequency'] as num?)?.toDouble(),
      gRange: (json['g_range'] as num?)?.toInt(),
      numberOfAverages: (json['number_of_averages'] as num?)?.toInt(),
      overlapPercent: (json['overlap_percent'] as num?)?.toInt(),
      appId: (json['appId'] as num?)?.toInt(),
      acquisitionType: json['acquisition_type'],
      averaging: json['averaging'],
      window: json['window'],
      numberOfAverage: json['number_of_average'],
      overlapping: json['overlapping'],
      numberOfRevolutions: json['number_of_revolutions'],
    );

Map<String, dynamic> _$SpectralMonitoringToJson(SpectralMonitoring instance) =>
    <String, dynamic>{
      'lines_of_resolution': instance.linesOfResolution,
      'maximum_frequency': instance.maximumFrequency,
      'minimum_frequency': instance.minimumFrequency,
      'g_range': instance.gRange,
      'number_of_averages': instance.numberOfAverages,
      'overlap_percent': instance.overlapPercent,
      'appId': instance.appId,
      'acquisition_type': instance.acquisitionType,
      'averaging': instance.averaging,
      'window': instance.window,
      'number_of_average': instance.numberOfAverage,
      'overlapping': instance.overlapping,
      'number_of_revolutions': instance.numberOfRevolutions,
    };

AdditionalAttrs _$AdditionalAttrsFromJson(Map<String, dynamic> json) =>
    AdditionalAttrs(
      bearingType: (json['bearing_type'] as num?)?.toInt(),
      dsp: (json['dsp'] as num?)?.toInt(),
      rotatingSpeed: (json['rotating_speed'] as num?)?.toDouble(),
      rotatingSpeedType: json['rotating_speed_type'] as String?,
      rotatingSpeedRange: json['rotating_speed_range'] == null
          ? null
          : RotatingSpeedRange.fromJson(
              json['rotating_speed_range'] as Map<String, dynamic>),
      speedOfInterest: json['speed_of_interest'] == null
          ? null
          : SpeedOfInterest.fromJson(
              json['speed_of_interest'] as Map<String, dynamic>),
      bearingType2: json['bearing_type_2'],
      bearingType3: json['bearing_type_3'],
      bdurTs: json['bdur_ts'],
      bdurFft: json['bdur_fft'],
      dcs: json['dcs'],
      lubricationMethod1: json['lubrication_method_1'],
      lubricationMethod2: json['lubrication_method_2'],
      lubricationMethod3: json['lubrication_method_3'],
    );

Map<String, dynamic> _$AdditionalAttrsToJson(AdditionalAttrs instance) =>
    <String, dynamic>{
      'bearing_type': instance.bearingType,
      'dsp': instance.dsp,
      'rotating_speed': instance.rotatingSpeed,
      'rotating_speed_type': instance.rotatingSpeedType,
      'rotating_speed_range': instance.rotatingSpeedRange,
      'speed_of_interest': instance.speedOfInterest,
      'bearing_type_2': instance.bearingType2,
      'bearing_type_3': instance.bearingType3,
      'bdur_ts': instance.bdurTs,
      'bdur_fft': instance.bdurFft,
      'dcs': instance.dcs,
      'lubrication_method_1': instance.lubricationMethod1,
      'lubrication_method_2': instance.lubricationMethod2,
      'lubrication_method_3': instance.lubricationMethod3,
    };

RotatingSpeedRange _$RotatingSpeedRangeFromJson(Map<String, dynamic> json) =>
    RotatingSpeedRange(
      from: json['from'],
      to: json['to'],
    );

Map<String, dynamic> _$RotatingSpeedRangeToJson(RotatingSpeedRange instance) =>
    <String, dynamic>{
      'from': instance.from,
      'to': instance.to,
    };

SpeedOfInterest _$SpeedOfInterestFromJson(Map<String, dynamic> json) =>
    SpeedOfInterest(
      min: json['min'],
      max: json['max'],
    );

Map<String, dynamic> _$SpeedOfInterestToJson(SpeedOfInterest instance) =>
    <String, dynamic>{
      'min': instance.min,
      'max': instance.max,
    };

Conditions _$ConditionsFromJson(Map<String, dynamic> json) => Conditions(
      totalAcceleration: json['Total Acceleration'] == null
          ? null
          : Condition.fromJson(
              json['Total Acceleration'] as Map<String, dynamic>),
      xAxisVelocity: json['X-axis Velocity'] == null
          ? null
          : Condition.fromJson(json['X-axis Velocity'] as Map<String, dynamic>),
      yAxisVelocity: json['Y-axis Velocity'] == null
          ? null
          : Condition.fromJson(json['Y-axis Velocity'] as Map<String, dynamic>),
      zAxisVelocity: json['Z-axis Velocity'] == null
          ? null
          : Condition.fromJson(json['Z-axis Velocity'] as Map<String, dynamic>),
      temperature: json['Temperature'] == null
          ? null
          : Condition.fromJson(json['Temperature'] as Map<String, dynamic>),
      audio: json['Audio'] == null
          ? null
          : Condition.fromJson(json['Audio'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ConditionsToJson(Conditions instance) =>
    <String, dynamic>{
      'Total Acceleration': instance.totalAcceleration,
      'X-axis Velocity': instance.xAxisVelocity,
      'Y-axis Velocity': instance.yAxisVelocity,
      'Z-axis Velocity': instance.zAxisVelocity,
      'Temperature': instance.temperature,
      'Audio': instance.audio,
    };

Condition _$ConditionFromJson(Map<String, dynamic> json) => Condition(
      alertPreference: json['alertPreference'] as String?,
      alertBuffer: (json['alertBuffer'] as num?)?.toInt(),
      repeatFrequency: (json['repeatFrequency'] as num?)?.toInt(),
      dashboardDial: json['dashboardDial'] as bool?,
      operational: json['Operational'] == null
          ? null
          : Threshold.fromJson(json['Operational'] as Map<String, dynamic>),
      caution: json['Caution'] == null
          ? null
          : Threshold.fromJson(json['Caution'] as Map<String, dynamic>),
      warning: json['Warning'] == null
          ? null
          : Threshold.fromJson(json['Warning'] as Map<String, dynamic>),
      type: json['type'],
      spectralFeatures: json['spectral_features'],
      displayLabel: json['displayLabel'],
      featureType: json['featureType'],
      isNew: json['isNew'],
      unit: json['unit'],
      recommendation: json['recommendation'],
    );

Map<String, dynamic> _$ConditionToJson(Condition instance) => <String, dynamic>{
      'alertPreference': instance.alertPreference,
      'alertBuffer': instance.alertBuffer,
      'repeatFrequency': instance.repeatFrequency,
      'dashboardDial': instance.dashboardDial,
      'Operational': instance.operational,
      'Caution': instance.caution,
      'Warning': instance.warning,
      'type': instance.type,
      'spectral_features': instance.spectralFeatures,
      'displayLabel': instance.displayLabel,
      'featureType': instance.featureType,
      'isNew': instance.isNew,
      'unit': instance.unit,
      'recommendation': instance.recommendation,
    };

Threshold _$ThresholdFromJson(Map<String, dynamic> json) => Threshold(
      thresholdValue: (json['threshold_value'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ThresholdToJson(Threshold instance) => <String, dynamic>{
      'threshold_value': instance.thresholdValue,
    };
