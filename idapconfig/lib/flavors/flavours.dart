enum Flavor { uat, prod }

class FlavorConfig {
  final Flavor flavor;
  final String name;
  final String idapProperties;
  final String oauthConfig;

  static late FlavorConfig _instance;
  static FlavorConfig get instance => _instance;

  FlavorConfig._internal(
      this.flavor, this.name, this.idapProperties, this.oauthConfig);

  factory FlavorConfig({
    required Flavor flavor,
    required String name,
    required String idapProperties,
    required String oauthConfig,
  }) {
    _instance =
        FlavorConfig._internal(flavor, name, idapProperties, oauthConfig);
    return _instance;
  }

  bool get isUat => flavor == Flavor.uat;
  bool get isProd => flavor == Flavor.prod;
}
