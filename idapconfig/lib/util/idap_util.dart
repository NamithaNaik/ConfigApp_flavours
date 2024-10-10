import 'package:idap_configuration_app/model/auth/user.dart';
import 'dart:convert';
import 'package:yaml/yaml.dart';

class IdapUtil {
  static List<Plant> getPlantsForUser(User user) {
    return user.scopeSelector.subOrganizations
        .expand((subOrg) => subOrg.plants)
        .where((plant) =>
            plant.permissions != null && plant.permissions!.isNotEmpty)
        .toList();
  }

  static List<Plant> getPlantsForConfiguration(User user) {

   // return []; //to test summary dashboard

    return user.scopeSelector.subOrganizations
        .expand((subOrg) => subOrg.plants)
        .where((plant) =>
            plant.permissions != null && plant.permissions!.isNotEmpty &&  plant.permissions! == "configuration")
        .toList();
  }

  static String yamlToJson(String yamlString) {
    var yamlMap = loadYaml(yamlString);
    var jsonMap = json.decode(json.encode(yamlMap));
    return json.encode(jsonMap);
  }
}
