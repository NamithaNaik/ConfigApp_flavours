// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Device _$DeviceFromJson(Map<String, dynamic> json) => Device(
      deviceIdentifier: json['deviceIdentifier'] as String?,
      wifiMacId: json['wifiMacId'] as String?,
      deviceType: json['deviceTypes'] == null
          ? null
          : DeviceType.fromJson(json['deviceTypes'] as Map<String, dynamic>),
      deviceTypeId: (json['deviceTypeId'] as num?)?.toInt(),
      deviceTypeName: json['deviceTypeName'] as String?,
      gateway: json['gateways'] == null
          ? null
          : Gateway.fromJson(json['gateways'] as Map<String, dynamic>),
      gatewayId: (json['gatewayId'] as num?)?.toInt(),
      gatewayName: json['gatewayName'] as String?,
      specs: json['specs'] as String?,
      notes: json['notes'] as String?,
      activationDate: (json['activationDate'] as num?)?.toInt(),
      deActivationDate: (json['deActivationDate'] as num?)?.toInt(),
      isActive: json['isActive'] as bool?,
      status: json['status'] as String?,
      firmwareVersion: json['firmwareVersion'] as String?,
      configBinwidthSupported: json['configBinwidthSupported'] as bool?,
      subscriptionStart: (json['subscriptionStart'] as num?)?.toInt(),
      subscriptionEnd: (json['subscriptionEnd'] as num?)?.toInt(),
      subscriptionId: json['subscriptionId'] as String?,
      ssid: json['ssid'] as String?,
      gatewayIp: json['gateway'] as String?,
    );

Map<String, dynamic> _$DeviceToJson(Device instance) => <String, dynamic>{
      'deviceIdentifier': instance.deviceIdentifier,
      'wifiMacId': instance.wifiMacId,
      'deviceTypes': instance.deviceType,
      'deviceTypeId': instance.deviceTypeId,
      'deviceTypeName': instance.deviceTypeName,
      'gateways': instance.gateway,
      'gatewayId': instance.gatewayId,
      'gatewayName': instance.gatewayName,
      'specs': instance.specs,
      'notes': instance.notes,
      'activationDate': instance.activationDate,
      'deActivationDate': instance.deActivationDate,
      'isActive': instance.isActive,
      'status': instance.status,
      'firmwareVersion': instance.firmwareVersion,
      'configBinwidthSupported': instance.configBinwidthSupported,
      'subscriptionStart': instance.subscriptionStart,
      'subscriptionEnd': instance.subscriptionEnd,
      'subscriptionId': instance.subscriptionId,
      'ssid': instance.ssid,
      'gateway': instance.gatewayIp,
    };

DeviceType _$DeviceTypeFromJson(Map<String, dynamic> json) => DeviceType(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
    );

Map<String, dynamic> _$DeviceTypeToJson(DeviceType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };

Gateway _$GatewayFromJson(Map<String, dynamic> json) => Gateway(
      id: (json['id'] as num?)?.toInt(),
      label: json['label'] as String?,
    );

Map<String, dynamic> _$GatewayToJson(Gateway instance) => <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
    };
