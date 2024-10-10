import 'package:idap_configuration_app/platform/framework/auth/token_management/vo/oauth_config.dart';
import 'package:yaml/yaml.dart';

class IdpConfig{
  String? flow;
  String clientId;
  String? authorizationEndpoint;
  String redirectUrl;
  String signOutRedirectUrl;
  String introspectUrl;
  String tokenEndpoint;
  String endSessionEndpoint;
  List<String> scopes;

  IdpConfig({this.authorizationEndpoint, this.flow, required this.clientId, required this.redirectUrl, required this.signOutRedirectUrl, required this.scopes, required this.tokenEndpoint, required this.endSessionEndpoint,required this.introspectUrl});


  static IdpConfig getByIdpId(String idpId){
    YamlMap idpConfigYaml = OauthConfig.get("idps") as YamlMap;
    String clientId = idpConfigYaml[idpId]["client_id"];
    String redirectUrl = idpConfigYaml[idpId]["redirect_url"];
    String signOutRedirectUrl = idpConfigYaml[idpId]["sign_out_redirect_url"];
    YamlList scopesYaml = idpConfigYaml[idpId]["scopes"];
    List<String> scopes = scopesYaml.map((element) => element.toString()).toList();
    String? authorizationEndpoint = idpConfigYaml[idpId]["authorizationEndpoint"];
    String tokenEndpoint = idpConfigYaml[idpId]["tokenEndpoint"];
    String endSessionEndpoint = idpConfigYaml[idpId]["endSessionEndpoint"];
    String introspectUrl = idpConfigYaml[idpId]["introspect_url"];
    return IdpConfig(clientId: clientId, redirectUrl: redirectUrl, signOutRedirectUrl: signOutRedirectUrl, scopes: scopes, authorizationEndpoint: authorizationEndpoint, tokenEndpoint: tokenEndpoint, endSessionEndpoint: endSessionEndpoint,introspectUrl:introspectUrl);
  }

}

