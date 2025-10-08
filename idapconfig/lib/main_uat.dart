import 'package:flutter/material.dart';
import 'package:idap_configuration_app/config_app.dart';
import 'package:idap_configuration_app/flavors/flavours.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlavorConfig(
    flavor: Flavor.uat,
    name: "UAT",
   
    idapProperties: "assets/idap_properties_uat.yaml",
    oauthConfig: "assets/oauth_config_uat.yaml",
  );
  runApp(const IDAPConfigApp());
}
