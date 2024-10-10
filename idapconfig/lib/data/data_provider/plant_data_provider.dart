import 'dart:convert';

import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/device.dart';
import 'package:idap_configuration_app/model/metadata/metadata.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/model/serverresponse/server_response.dart';
import 'package:idap_configuration_app/model/summary/summary_info.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';

class PlantDataProvider {
  Future<List<Device>> fetchPlantDevices(int plantId) async {
    final params = {"id": plantId};
    final response = await RestClient.post(
        IdapProperties.getAll().devicesByPlantIdUrl, params);

    if (response != null) {
      List<dynamic> jsonList = jsonDecode(response);
      return jsonList.map((data) => Device.fromJson(data)).toList();
    } else {
      throw Exception("Failed to load devices");
    }
  }

  Future<List<MonitoringLocation>> fetchPlantMonitoringLocations(
      int plantId) async {
    final params = {"id": plantId};
    final response = await RestClient.post(
        IdapProperties.getAll().monitoringLocationByLocationIdUrl, params);
    if (response != null) {
      List<dynamic> jsonList = jsonDecode(response);
      return jsonList.map((data) => MonitoringLocation.fromJson(data)).toList();
    } else {
      throw Exception("Failed to fetch monitoring locations");
    }
  }

  Future<Metadata> fetchMetadata() async {
    final response =
        await RestClient.get(IdapProperties.getAll().getMetadaUrl);
    if (response != null) {
      return Metadata.fromJson(jsonDecode(response));
    } else {
      throw Exception("Failed to fetch Metadata");
    }
  }

  Future<List<DeviceType>> fetchDeviceTypes() async {
    final response =
        await RestClient.get(IdapProperties.getAll().getAllDeviceTypesUrl);
    if (response != null) {
      List<dynamic> jsonList = jsonDecode(response);
      return jsonList.map((data) => DeviceType.fromJson(data)).toList();
    } else {
      throw Exception("Failed to fetch device types");
    }
  }

  Future<void> addDeviceToPlant(
      String deviceIdentifier, int plantId, int deviceTypeId) async {
    final params = {
      "plantId": plantId,
      "deviceIdentifier": deviceIdentifier,
      "deviceTypesId": deviceTypeId,
      "gatewaysId": "",
      "notes": "",
      "specs": "",
      "wifiMacId": ""
    };

    final response = await RestClient.post(
        IdapProperties.getAll().addDeviceToPlantUrl, params);

    if (response != null) {
      ServerResponse serverResponse = ServerResponse.fromJson(jsonDecode(response));
      
      if(!serverResponse.successful){
          throw Exception("Failed to add device to plant");
      }
      
    } else {
      throw Exception("Failed to add device to plant");
    }
  }

  Future<void> mapDeviceToLocation(String deviceIdentifier, 
                                   int machineId, 
                                   int monitorlocationId, 
                                   String monitorlocationLabel, 
                                   String specs, 
                                   String orientationCode, 
                                   String mountingPosition) async {
    final params = {
      "id": monitorlocationId,
      "deviceIdentifier": deviceIdentifier,
      "label": monitorlocationLabel,
      "machineId": machineId,
      "specsJson": specs,
      "orientationCode": orientationCode,
      "sensorMountingPosition": mountingPosition
    };

    final response = await RestClient.put(
        IdapProperties.getAll().mapDeviceToMonitoringLocationUrl, params);

    if (response != null) {
      ServerResponse serverResponse = ServerResponse.fromJson(jsonDecode(response));
      
      if(!serverResponse.successful){
          throw Exception("Failed to map device to montoring location");
      }
      
    } else {
      throw Exception("Failed to map device to montoring location");
    }
  }

  Future<SummaryInfo> fetchPlantSummaryInfo(int plantId) async {
    final response =
        await RestClient.get('${IdapProperties.getAll().plantSummaryUrl}$plantId');
    if (response != null) {
      return SummaryInfo.fromJson(jsonDecode(response));
    } else {
      throw Exception("Failed to fetch SummaryInfo");
    }
  }

}

class DataProviderException implements Exception {
  final String message;
  final dynamic cause;

  DataProviderException({required this.message, this.cause});

  @override
  String toString() {
    return 'DataProviderException: $message';
  }
}
