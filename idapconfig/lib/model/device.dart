import 'package:json_annotation/json_annotation.dart';

part 'device.g.dart';

@JsonSerializable()
class Device {
  Device({
    this.deviceIdentifier,
    this.wifiMacId,
    this.deviceType,
    this.deviceTypeId,
    this.deviceTypeName,
    this.gateway,
    this.gatewayId,
    this.gatewayName,
    this.specs,
    this.notes,
    this.activationDate,
    this.deActivationDate,
    this.isActive,
    this.status,
    this.firmwareVersion,
    this.configBinwidthSupported,
    this.subscriptionStart,
    this.subscriptionEnd,
    this.subscriptionId,
    this.ssid,
    this.gatewayIp,
  });

  @JsonKey(name: 'deviceIdentifier')
  final String? deviceIdentifier;

  @JsonKey(name: 'wifiMacId')
  final String? wifiMacId;

  @JsonKey(name: 'deviceTypes')
  final DeviceType? deviceType;

  @JsonKey(name: 'deviceTypeId')
  final int? deviceTypeId;

  @JsonKey(name: 'deviceTypeName')
  final String? deviceTypeName;

  @JsonKey(name: 'gateways')
  final Gateway? gateway;

  @JsonKey(name: 'gatewayId')
  final int? gatewayId;

  @JsonKey(name: 'gatewayName')
  final String? gatewayName;

  @JsonKey(name: 'specs')
  final String? specs;

  @JsonKey(name: 'notes')
  final String? notes;

  @JsonKey(name: 'activationDate')
  final int? activationDate;

  @JsonKey(name: 'deActivationDate')
  final int? deActivationDate;

  @JsonKey(name: 'isActive')
  final bool? isActive;

  @JsonKey(name: 'status')
  final String? status;

  @JsonKey(name: 'firmwareVersion')
  final String? firmwareVersion;

  @JsonKey(name: 'configBinwidthSupported')
  final bool? configBinwidthSupported;

  @JsonKey(name: 'subscriptionStart')
  final int? subscriptionStart;

  @JsonKey(name: 'subscriptionEnd')
  final int? subscriptionEnd;

  @JsonKey(name: 'subscriptionId')
  final String? subscriptionId;

  @JsonKey(name: 'ssid')
  final String? ssid;

  @JsonKey(name: 'gateway')
  final String? gatewayIp;

  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceToJson(this);
}

@JsonSerializable()
class DeviceType {
  DeviceType({
    this.id,
    this.name,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'name')
  final String? name;

  factory DeviceType.fromJson(Map<String, dynamic> json) => _$DeviceTypeFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceTypeToJson(this);
}

@JsonSerializable()
class Gateway {
  Gateway({
    this.id,
    this.label,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'label')
  final String? label;

  factory Gateway.fromJson(Map<String, dynamic> json) => _$GatewayFromJson(json);

  Map<String, dynamic> toJson() => _$GatewayToJson(this);
}