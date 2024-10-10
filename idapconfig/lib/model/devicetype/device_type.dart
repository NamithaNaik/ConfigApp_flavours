import 'package:json_annotation/json_annotation.dart';

part 'device_type.g.dart';

@JsonSerializable()
class DeviceType {
  final int id;
  final Organization organization;
  final String organizationName;
  final String name;
  final int activationDate;
  final bool isActive;
  final String sourceLocale;
  final int version;
  final String translationColumns;

  DeviceType({
    required this.id,
    required this.organization,
    required this.organizationName,
    required this.name,
    required this.activationDate,
    required this.isActive,
    required this.sourceLocale,
    required this.version,
    required this.translationColumns,
  });

  factory DeviceType.fromJson(Map<String, dynamic> json) => _$DeviceTypeFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceTypeToJson(this);
}

@JsonSerializable()
class Organization {
  final int id;
  final String name;
  final String organizationType;
  final dynamic specs;
  final dynamic puveyorName;
  final bool isActive;
  final String accountId;
  final dynamic domainName;
  final bool fftWaveformEnable;
  final bool smsEnable;
  final bool fftAnnotationEnable;
  final bool odrEnable;
  final List<dynamic> thirdPartyApps;
  final String sourceLocale;
  final int version;
  final String translationColumns;
  final dynamic hibernateLazyInitializer;

  Organization({
    required this.id,
    required this.name,
    required this.organizationType,
    this.specs,
    this.puveyorName,
    required this.isActive,
    required this.accountId,
    this.domainName,
    required this.fftWaveformEnable,
    required this.smsEnable,
    required this.fftAnnotationEnable,
    required this.odrEnable,
    required this.thirdPartyApps,
    required this.sourceLocale,
    required this.version,
    required this.translationColumns,
    this.hibernateLazyInitializer,
  });

  factory Organization.fromJson(Map<String, dynamic> json) => _$OrganizationFromJson(json);

  Map<String, dynamic> toJson() => _$OrganizationToJson(this);
}