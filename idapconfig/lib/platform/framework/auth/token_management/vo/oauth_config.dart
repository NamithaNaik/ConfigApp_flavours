import 'package:flutter/services.dart';
import 'package:idap_configuration_app/flavors/flavours.dart';
import 'package:yaml/yaml.dart';

class OauthConfig{
  static YamlMap? config;
 
  static load() async {
    final yamlString = await rootBundle.loadString(FlavorConfig.instance.oauthConfig);
    config = loadYaml(yamlString);
    return yamlString;
  }

  static get(String key) {
    return config?[key];
  }

  static YamlMap? getConfig(){
    return config;
  }
}