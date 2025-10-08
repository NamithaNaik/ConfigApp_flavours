import 'package:flutter/material.dart';
import 'package:idap_configuration_app/config_app.dart';
import 'package:idap_configuration_app/flavors/flavours.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlavorConfig(
    flavor: Flavor.prod,
    name: "Prod",
    idapProperties: "assets/idap_properties_prod.yaml",
    oauthConfig: "assets/oauth_config_prod.yaml",
  );
  runApp(const IDAPConfigApp());
}
