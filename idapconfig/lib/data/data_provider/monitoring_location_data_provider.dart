import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/monitorlocationfeature/monitor_location_feature.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/data_provider_exception.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';
import 'package:idap_configuration_app/util/data_provider_utils.dart';

class MonitoringLocationDataProvider {
  final _idapProps = IdapProperties.getAll();

  Future<List<MonitorLocationFeature>> fetchFeatureListByMonitorLocation(int monitorlocationId) async {
    final url = '${_idapProps.idapApiBaseUrl}${_idapProps.monitoringLocationFeatureListUrl}$monitorlocationId';

    try {
      final response = await RestClient.get(url);

      if (response != null) {
        return mapList(response, MonitorLocationFeature.fromJson);
      } else {
        throw DataProviderException(message: "Failed to fetch Monitoring Location Features");
      }
    } catch (e) {
      throw DataProviderException(
        message: "Error fetching Monitoring Location Features for ID: $monitorlocationId",
        cause: e,
      );
    }
  }
}