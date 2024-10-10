import 'dart:convert';

import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/monitorlocationfeature/monitor_location_feature.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';

class MonitoringLocationDataProvider {

  Future<List<MonitorLocationFeature>> fetchFeatureListByMonitorLocation(int monitorlocationId) async {
    final response = await RestClient.get('${IdapProperties.getAll().monitoringLocationFeatureListUrl}$monitorlocationId');

    if (response != null) {
      List<dynamic> jsonList = jsonDecode(response);
      return jsonList.map((data) => MonitorLocationFeature.fromJson(data)).toList();
    } else {
      throw Exception("Failed to fetch Monitoring Location Features");
    }
  }


}