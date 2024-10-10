import 'package:idap_configuration_app/data/data_provider/monitoring_location_data_provider.dart';
import 'package:idap_configuration_app/model/monitorlocationfeature/monitor_location_feature.dart';

class MonitoringLocationRepository {
  final MonitoringLocationDataProvider dataProvider;

  MonitoringLocationRepository({required this.dataProvider});

  Future<List<MonitorLocationFeature>> fetchFeatureListByMonitorLocation(int monitorlocationId) async {
    try {
      final features = await dataProvider.fetchFeatureListByMonitorLocation(monitorlocationId);
      return features;
    } catch (e) {
      throw Exception('Failed to fetch Monitoring Location Features');
    }
  }
}
