// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summary_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SummaryInfo _$SummaryInfoFromJson(Map<String, dynamic> json) => SummaryInfo(
      plantId: (json['plantId'] as num?)?.toInt(),
      plantName: json['plantName'] as String?,
      count: json['count'] == null
          ? null
          : Count.fromJson(json['count'] as Map<String, dynamic>),
      showSynPriority: json['showSynPriority'] as bool?,
      machines: (json['machines'] as List<dynamic>?)
          ?.map((e) => MachineInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SummaryInfoToJson(SummaryInfo instance) =>
    <String, dynamic>{
      'plantId': instance.plantId,
      'plantName': instance.plantName,
      'count': instance.count?.toJson(),
      'showSynPriority': instance.showSynPriority,
      'machines': instance.machines?.map((e) => e.toJson()).toList(),
    };

Count _$CountFromJson(Map<String, dynamic> json) => Count(
      monitorCount: (json['monitorCount'] as num?)?.toInt(),
      areaCount: (json['areaCount'] as num?)?.toInt(),
      machineGroupCount: (json['machineGroupCount'] as num?)?.toInt(),
      machineCount: (json['machineCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CountToJson(Count instance) => <String, dynamic>{
      'monitorCount': instance.monitorCount,
      'areaCount': instance.areaCount,
      'machineGroupCount': instance.machineGroupCount,
      'machineCount': instance.machineCount,
    };

MachineInfo _$MachineInfoFromJson(Map<String, dynamic> json) => MachineInfo(
      id: (json['id'] as num?)?.toInt(),
      label: json['label'] as String?,
      status: (json['status'] as num?)?.toInt(),
      healthScore: (json['healthScore'] as num?)?.toDouble(),
      subscriptionStart: (json['subscriptionStart'] as num?)?.toInt(),
      subscriptionEnd: (json['subscriptionEnd'] as num?)?.toInt(),
      serviceRequired: json['serviceRequired'] as bool?,
      trend: (json['trend'] as num?)?.toInt(),
      serviceCode: (json['serviceCode'] as num?)?.toInt(),
      observation: json['observation'] as String?,
      diagnostic: json['diagnostic'] as String?,
      recommendation: json['recommendation'] as String?,
      healthTrend: (json['healthTrend'] as num?)?.toInt(),
      synPriority: (json['synPriority'] as num?)?.toInt(),
      superscript: json['superscript'] as String?,
      superscriptMessage: json['superscriptMessage'] as String?,
      monitors: (json['monitors'] as List<dynamic>?)
          ?.map((e) => MonitorInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      serviceReqMachineDetails:
          (json['serviceReqMachineDetails'] as List<dynamic>?)
              ?.map((e) =>
                  ServiceReqMachineDetail.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$MachineInfoToJson(MachineInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'status': instance.status,
      'healthScore': instance.healthScore,
      'subscriptionStart': instance.subscriptionStart,
      'subscriptionEnd': instance.subscriptionEnd,
      'serviceRequired': instance.serviceRequired,
      'trend': instance.trend,
      'serviceCode': instance.serviceCode,
      'observation': instance.observation,
      'diagnostic': instance.diagnostic,
      'recommendation': instance.recommendation,
      'healthTrend': instance.healthTrend,
      'synPriority': instance.synPriority,
      'superscript': instance.superscript,
      'superscriptMessage': instance.superscriptMessage,
      'monitors': instance.monitors?.map((e) => e.toJson()).toList(),
      'serviceReqMachineDetails':
          instance.serviceReqMachineDetails?.map((e) => e.toJson()).toList(),
    };

MonitorInfo _$MonitorInfoFromJson(Map<String, dynamic> json) => MonitorInfo(
      areaName: json['areaName'] as String?,
      machineGroupName: json['machineGroupName'] as String?,
      monitorId: (json['monitorId'] as num?)?.toInt(),
      monitorName: json['monitorName'] as String?,
      machineName: json['machineName'] as String?,
      status: (json['status'] as num?)?.toInt(),
      since: json['since'] as String?,
      alarms: (json['alarms'] as num?)?.toInt(),
      deviceIdentifier: json['deviceIdentifier'] as String?,
      observation: json['observation'] as String?,
      diagnostic: json['diagnostic'] as String?,
      recommendation: json['recommendation'] as String?,
      error: json['error'] as String?,
      healthScore: (json['healthScore'] as num?)?.toDouble(),
      subscriptionStart: (json['subscriptionStart'] as num?)?.toInt(),
      subscriptionEnd: (json['subscriptionEnd'] as num?)?.toInt(),
      trend: (json['trend'] as num?)?.toInt(),
      superscript: json['superscript'] as String?,
      superscriptMessage: json['superscriptMessage'] as String?,
    );

Map<String, dynamic> _$MonitorInfoToJson(MonitorInfo instance) =>
    <String, dynamic>{
      'areaName': instance.areaName,
      'machineGroupName': instance.machineGroupName,
      'monitorId': instance.monitorId,
      'monitorName': instance.monitorName,
      'machineName': instance.machineName,
      'status': instance.status,
      'since': instance.since,
      'alarms': instance.alarms,
      'deviceIdentifier': instance.deviceIdentifier,
      'observation': instance.observation,
      'diagnostic': instance.diagnostic,
      'recommendation': instance.recommendation,
      'error': instance.error,
      'healthScore': instance.healthScore,
      'subscriptionStart': instance.subscriptionStart,
      'subscriptionEnd': instance.subscriptionEnd,
      'trend': instance.trend,
      'superscript': instance.superscript,
      'superscriptMessage': instance.superscriptMessage,
    };

ServiceReqMachineDetail _$ServiceReqMachineDetailFromJson(
        Map<String, dynamic> json) =>
    ServiceReqMachineDetail(
      uniqueId: json['uniqueId'] as String?,
      plantStatus: json['plantStatus'] as String?,
      machineId: json['machineId'] as String?,
      createdDate: json['createdDate'] as String?,
      speed: (json['speed'] as num?)?.toInt(),
      status: (json['status'] as num?)?.toInt(),
      serviceStatus: json['serviceStatus'] as String?,
      validatedByCustomer: json['validatedByCustomer'] as bool?,
    );

Map<String, dynamic> _$ServiceReqMachineDetailToJson(
        ServiceReqMachineDetail instance) =>
    <String, dynamic>{
      'uniqueId': instance.uniqueId,
      'plantStatus': instance.plantStatus,
      'machineId': instance.machineId,
      'createdDate': instance.createdDate,
      'speed': instance.speed,
      'status': instance.status,
      'serviceStatus': instance.serviceStatus,
      'validatedByCustomer': instance.validatedByCustomer,
    };
