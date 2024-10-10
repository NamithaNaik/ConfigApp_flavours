import 'package:idap_configuration_app/data/data_provider/plant_data_provider.dart';
import 'package:idap_configuration_app/model/device.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/model/summary/summary_info.dart';

class PlantRepository {
  final PlantDataProvider dataProvider;

  PlantRepository({required this.dataProvider});

  Future<Map<String, dynamic>> fetchPlantData(int plantId) async {
    try {
      final devices = await dataProvider.fetchPlantDevices(plantId);
      final locations =await dataProvider.fetchPlantMonitoringLocations(plantId);
      final metadata = await dataProvider.fetchMetadata();

      // Transform devices list into a map with the key as deviceIdentifier
      final Map<String?, Device> devicesMap = {
        for (var device in devices) device.deviceIdentifier: device
      };

      // Initialize required lists and maps
      final List<MonitoringLocation> locationsWithoutDevices = [];
      final List<Machine?> machinesWithEmptyLocations = [];
      final Map<String?, MonitoringLocation?> locationsWithDeviceMap = {};
      final Map<int?, List<MonitoringLocation?>> machineToEmptyLocationsMap =
          {};

      // Process locations
      for (var location in locations) {
        if (location.deviceName == null || location.deviceName == "null") {
          locationsWithoutDevices.add(location);
          if (!machinesWithEmptyLocations
              .any((machine) => machine?.id == location.machines?.id)) {
            machinesWithEmptyLocations.add(location.machines);
          }

          // Add to machineLocationsMap
          if (!machineToEmptyLocationsMap.containsKey(location.machines?.id)) {
            machineToEmptyLocationsMap[location.machines?.id] = [];
          }
          machineToEmptyLocationsMap[location.machines?.id]!.add(location);
        } else {
          locationsWithDeviceMap[location.deviceName] = location;
        }
      }

      return {
        'devicesMap': devicesMap,
        'locationsWithoutDevices': locationsWithoutDevices,
        'machinesWithEmptyLocations': machinesWithEmptyLocations,
        'locationsWithDeviceMap': locationsWithDeviceMap,
        'machineToEmptyLocationsMap': machineToEmptyLocationsMap,
        'metadata': metadata,
      };
    } catch (e) {
      throw Exception('Failed to load plant data');
    }
  }


  Future<List<DeviceType>> fetchDeviceTypes() async {
    try {
      final deviceTypes = await dataProvider.fetchDeviceTypes();
      return deviceTypes;
    } catch (e) {
      throw Exception('Failed to fetch device types');
    }
  }

  Future<void> addDeviceToPlant({
    required String deviceIdentifier,
    required int plantId,
    required int deviceTypeId,
  }) async {
    try {
      await dataProvider.addDeviceToPlant(deviceIdentifier, plantId, deviceTypeId);
    } catch (e) {
      throw Exception('Failed to add device to plant');
    }
  }

  Future<void> mapDeviceToLocation({required String deviceIdentifier,
                                    required int machineId, 
                                    required int monitorlocationId,
                                    required String monitorlocationLabel,
                                    required String specs,
                                    required orientationCode, 
                                    required String mountingPosition}) async {
    try {
      await dataProvider.mapDeviceToLocation(deviceIdentifier, machineId, monitorlocationId,monitorlocationLabel,specs,orientationCode,mountingPosition);
    } catch (e) {
      throw Exception('Failed to add device to plant');
    }

  }

  Future<SummaryInfo> fetchPlantSummaryInfo({
    required int plantId,
  }) async {
    try {
      return await dataProvider.fetchPlantSummaryInfo(plantId);
    } catch (e) {
      throw Exception('Failed to add device to plant');
    }
  }


}
