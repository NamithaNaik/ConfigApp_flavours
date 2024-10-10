import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

class IdapPropConfig{
  static YamlMap? config;
  static load() async {
    final yamlString = await rootBundle.loadString('assets/idap_properties.yaml');
    config = loadYaml(yamlString);
    return yamlString;
  }

  static get(String key) {
    return config?[key];
  }

  static getConfig(){
    return config;
  }
}