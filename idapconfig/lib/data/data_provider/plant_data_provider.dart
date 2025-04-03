import 'dart:convert';

import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/device.dart';
import 'package:idap_configuration_app/model/metadata/metadata.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/model/serverresponse/server_response.dart';
import 'package:idap_configuration_app/model/summary/summary_info.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/data_provider_exception.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';
import 'package:idap_configuration_app/util/data_provider_utils.dart';

class PlantDataProvider {
  final _idapProps = IdapProperties.getAll();

 

  Future<List<Device>> fetchPlantDevices(int plantId) async {
    try {
      final response = await RestClient.post(_idapProps.devicesByPlantIdUrl, idParam(plantId));
      if (response != null) {
        return mapList(response, Device.fromJson);
      } else {
        throw DataProviderException(message: "Failed to load devices");
      }
    } catch (e) {
      throw DataProviderException(message: "Error fetching devices", cause: e);
    }
  }

  Future<List<MonitoringLocation>> fetchPlantMonitoringLocations(int plantId) async {
    try {
      final response = await RestClient.post(_idapProps.monitoringLocationByPlantIdUrl, idParam(plantId));
      if (response != null) {
        return mapList(response, MonitoringLocation.fromJson);
      } else {
        throw DataProviderException(message: "Failed to fetch monitoring locations");
      }
    } catch (e) {
      throw DataProviderException(message: "Error fetching monitoring locations", cause: e);
    }
  }

  Future<Metadata> fetchMetadata() async {
    try {
      final response = await RestClient.get(_idapProps.getMetadaUrl);
      if (response != null) {
        return Metadata.fromJson(jsonDecode(response));
      } else {
        throw DataProviderException(message: "Failed to fetch metadata");
      }
    } catch (e) {
      throw DataProviderException(message: "Error fetching metadata", cause: e);
    }
  }

  Future<List<DeviceType>> fetchDeviceTypes() async {
    try {
      final response = await RestClient.get(_idapProps.getAllDeviceTypesUrl);
      if (response != null) {
        return mapList(response, DeviceType.fromJson);
      } else {
        throw DataProviderException(message: "Failed to fetch device types");
      }
    } catch (e) {
      throw DataProviderException(message: "Error fetching device types", cause: e);
    }
  }

  Future<void> addDeviceToPlant(String deviceIdentifier, int plantId, int deviceTypeId) async {
    final params = {
      "plantId": plantId,
      "deviceIdentifier": deviceIdentifier,
      "deviceTypesId": deviceTypeId,
      "gatewaysId": "",
      "notes": "",
      "specs": "",
      "wifiMacId": ""
    };

    try {
      final response = await RestClient.post(_idapProps.addDeviceToPlantUrl, params);
      if (response != null) {
        final serverResponse = ServerResponse.fromJson(jsonDecode(response));
        if (!serverResponse.successful) {
          throw DataProviderException(message: "Failed to add device to plant");
        }
      } else {
        throw DataProviderException(message: "Failed to add device to plant");
      }
    } catch (e) {
      throw DataProviderException(message: "Error adding device to plant", cause: e);
    }
  }

  Future<void> mapDeviceToLocation(
    String deviceIdentifier,
    int machineId,
    int monitorlocationId,
    String monitorlocationLabel,
    String specs,
    String orientationCode,
    String mountingPosition,
  ) async {
    final params = {
      "id": monitorlocationId,
      "deviceIdentifier": deviceIdentifier,
      "label": monitorlocationLabel,
      "machineId": machineId,
      "specsJson": specs,
      "orientationCode": orientationCode,
      "sensorMountingPosition": mountingPosition
    };

    try {
      final response = await RestClient.put(_idapProps.mapDeviceToMonitoringLocationUrl, params);
      if (response != null) {
        final serverResponse = ServerResponse.fromJson(jsonDecode(response));
        if (!serverResponse.successful) {
          throw DataProviderException(message: "Failed to map device to monitoring location");
        }
      } else {
        throw DataProviderException(message: "Failed to map device to monitoring location");
      }
    } catch (e) {
      throw DataProviderException(message: "Error mapping device to monitoring location", cause: e);
    }
  }

  Future<SummaryInfo> fetchPlantSummaryInfo(int plantId) async {
    try {
      final response = await RestClient.get('${_idapProps.plantSummaryUrl}$plantId');
      if (response != null) {
        return SummaryInfo.fromJson(jsonDecode(response));
      } else {
        throw DataProviderException(message: "Failed to fetch summary info");
      }
    } catch (e) {
      throw DataProviderException(message: "Error fetching summary info", cause: e);
    }
  }
}

