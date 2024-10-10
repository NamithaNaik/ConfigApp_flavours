import 'package:json_annotation/json_annotation.dart';

part 'summary_info.g.dart';

@JsonSerializable(explicitToJson: true)
class SummaryInfo {
  final int? plantId;
  final String? plantName;
  final Count? count;
  final bool? showSynPriority;
  final List<MachineInfo>? machines;

  SummaryInfo({
    this.plantId,
    this.plantName,
    this.count,
    this.showSynPriority,
    this.machines,
  });

  factory SummaryInfo.fromJson(Map<String, dynamic> json) => _$SummaryInfoFromJson(json);
  Map<String, dynamic> toJson() => _$SummaryInfoToJson(this);
}

@JsonSerializable()
class Count {
  final int? monitorCount;
  final int? areaCount;
  final int? machineGroupCount;
  final int? machineCount;

  Count({
    this.monitorCount,
    this.areaCount,
    this.machineGroupCount,
    this.machineCount,
  });

  factory Count.fromJson(Map<String, dynamic> json) => _$CountFromJson(json);
  Map<String, dynamic> toJson() => _$CountToJson(this);
}

@JsonSerializable(explicitToJson: true)
class MachineInfo {
  final int? id;
  final String? label;
  final int? status;
  final double? healthScore;
  final int? subscriptionStart;
  final int? subscriptionEnd;
  final bool? serviceRequired;
  final int? trend;
  final int? serviceCode;
  final String? observation;
  final String? diagnostic;
  final String? recommendation;
  final int? healthTrend;
  final int? synPriority;
  final String? superscript;
  final String? superscriptMessage;
  final List<MonitorInfo>? monitors;
  final List<ServiceReqMachineDetail>? serviceReqMachineDetails;

  MachineInfo({
    this.id,
    this.label,
    this.status,
    this.healthScore,
    this.subscriptionStart,
    this.subscriptionEnd,
    this.serviceRequired,
    this.trend,
    this.serviceCode,
    this.observation,
    this.diagnostic,
    this.recommendation,
    this.healthTrend,
    this.synPriority,
    this.superscript,
    this.superscriptMessage,
    this.monitors,
    this.serviceReqMachineDetails,
  });

  factory MachineInfo.fromJson(Map<String, dynamic> json) =>
      _$MachineInfoFromJson(json);
  Map<String, dynamic> toJson() => _$MachineInfoToJson(this);
}

@JsonSerializable()
class MonitorInfo {
  final String? areaName;
  final String? machineGroupName;
  final int? monitorId;
  final String? monitorName;
  final String? machineName;
  final int? status;
  final String? since;
  final int? alarms;
  final String? deviceIdentifier;
  final String? observation;
  final String? diagnostic;
  final String? recommendation;
  final String? error;
  final double? healthScore;
  final int? subscriptionStart;
  final int? subscriptionEnd;
  final int? trend;
  final String? superscript;
  final String? superscriptMessage;

  MonitorInfo({
    this.areaName,
    this.machineGroupName,
    this.monitorId,
    this.monitorName,
    this.machineName,
    this.status,
    this.since,
    this.alarms,
    this.deviceIdentifier,
    this.observation,
    this.diagnostic,
    this.recommendation,
    this.error,
    this.healthScore,
    this.subscriptionStart,
    this.subscriptionEnd,
    this.trend,
    this.superscript,
    this.superscriptMessage,
  });

  factory MonitorInfo.fromJson(Map<String, dynamic> json) => _$MonitorInfoFromJson(json);
  Map<String, dynamic> toJson() => _$MonitorInfoToJson(this);
}

@JsonSerializable()
class ServiceReqMachineDetail {
  final String? uniqueId;
  final String? plantStatus;
  final String? machineId;
  final String? createdDate;
  final int? speed;
  final int? status;
  final String? serviceStatus;
  final bool? validatedByCustomer;

  ServiceReqMachineDetail({
    this.uniqueId,
    this.plantStatus,
    this.machineId,
    this.createdDate,
    this.speed,
    this.status,
    this.serviceStatus,
    this.validatedByCustomer,
  });

  factory ServiceReqMachineDetail.fromJson(Map<String, dynamic> json) =>
      _$ServiceReqMachineDetailFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceReqMachineDetailToJson(this);
}