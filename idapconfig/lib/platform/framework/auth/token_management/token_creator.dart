import 'dart:convert';
import 'package:http/http.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/session_expired.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/vo/oauth_config.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';

import 'exceptions/login_error.dart';

class TokenCreator {
  static Future<void> initiateLogin(
      String username, String password, bool staySignedIn) async {
    try {
      Map<String, dynamic> body = {};
      body['email'] = username;
      body['password'] = password;

      String? response =  await RestClient.postWithoutAuth(IdapProperties.getAll().loginUrl, {},body);
      
      if (response != null && response.isNotEmpty) {
        final body = json.decode(response);
        String accessToken = body["accessToken"];
        String refreshToken = body["refreshToken"];
        String tokenType = "Bearer";
       // String scope = body["scope"];
        await LocalStore.setAccessToken(accessToken);
        await LocalStore.setRefreshToken(refreshToken);
        await LocalStore.setTokenType(tokenType);
       // await LocalStore.setScope(scope.split(" "));
        await LocalStore.setUsername(username);
        await LocalStore.setPassword(password);
        await LocalStore.setAny("stay_signed_in", staySignedIn.toString());
        await LocalStore.setFirstName(body["firstName"]);
        await LocalStore.setLastName(body["lastName"]);
        await LocalStore.setUserEmail(body["email"]);
      }

    } catch (e) {
      throw LoginError(messaage: "Login Failed");
    }
    
  }

  static Future<void> refreshToken() async {
    String? refreshToken = await LocalStore.getRefreshToken();
    if (refreshToken == null) {
      throw SessionExpired();
    }
    String tokenUrl = OauthConfig.get("refresh_token_url").toString();
    Response tokenResponse;
    try {
      tokenResponse = await post(Uri.parse(tokenUrl),
          body: _getParamsForTokenRefresh(refreshToken));
    } catch (e) {
      throw SessionExpired();
    }
    if (tokenResponse.statusCode == 200) {
      final body = json.decode(tokenResponse.body);
      String accessToken = body["access_token"];
      String refreshToken = body["refresh_token"];
      String tokenType = body["token_type"] ?? "bearer";
      String scope = body["scope"] ?? "scope";
      await LocalStore.setAccessToken(accessToken);
      await LocalStore.setRefreshToken(refreshToken);
      await LocalStore.setTokenType(tokenType);
      await LocalStore.setScope(scope.split(" "));
    } else if (tokenResponse.statusCode == 401) {
      String stayLoggedIn = await LocalStore.getAny("stay_signed_in") as String;
      if (bool.parse(stayLoggedIn, caseSensitive: false)) {
        String? username = await LocalStore.getUsername();
        String? password = await LocalStore.getPassword();
        try {
          await initiateLogin(username!, password!, false);
        } on LoginError {
          //couldn't authenticate with saved credentials
          throw SessionExpired();
        }
      }
    } else {
      throw SessionExpired();
    }
  }

  static resolveOauthConfig() async {
    return OauthConfig.load();
  }

  static Map<String, String> _getParamsForTokenRefresh(String refreshToken) {
    Map<String, String> params = {};
    params["grant_type"] = "refresh_token";
    params["client_id"] = OauthConfig.get("client_id").toString();
    params["client_secret"] = OauthConfig.get("client_secret").toString();
    params["refresh_token"] = refreshToken;
    return params;
  }

}
