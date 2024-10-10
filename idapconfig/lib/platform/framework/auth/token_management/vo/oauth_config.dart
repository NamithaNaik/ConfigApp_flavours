import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

class OauthConfig{
  static YamlMap? config;
 
  static load() async {
    final yamlString = await rootBundle.loadString('assets/oauth_config.yaml');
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