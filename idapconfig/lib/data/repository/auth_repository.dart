import 'dart:async';
import 'dart:convert';

import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:http/http.dart';
import 'package:idap_configuration_app/data/data_provider/user_data_provider.dart';
import 'package:idap_configuration_app/model/auth/idp_config.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/model/auth/user_detail.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/token_creator.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';
enum AuthenticationStatus {
  unknown,
  authenticated,
  unauthenticated,
  sessionExpired,
  authenticating,
  unauthenticating,
  failedAuth,
  successAuth,
  tokenExpired,
  reauthenticating,
  ssoAuthInitiated,
  ssoAuthSuccess,
  ssoAuthFailed,
  noSession,
  sessionReset
}

class AuthenticationRepository {
  static const String CONFIG_LOGIN = "LOGINTYPE-CONFIG_LOGIN";
  static const String DASHBOARD_LOGIN = "LOGINTYPE-DASHBOARD_LOGIN";
  static const String SSO_LOGIN = "LOGINTYPE-SSO_LOGIN";
  static const String NORMAL_LOGIN = "NORMAL_LOGIN";

  static const String LOGINTYPE = "LAST-SUCCESS-LOGINTYPE";
  static const String IDP_ID = "SSO-IDP-ID";
  static const String USER_JSON = "USER_JSON";

  final _controller = StreamController<AuthenticationStatus>();
  FlutterAppAuth appAuth = const FlutterAppAuth();
  UserDataProvider userDataProvider = UserDataProvider();


  AuthenticationRepository() {
    _initializeUserFromLocalStorage();
  }

   Future<void> _initializeUserFromLocalStorage() async {
    try {
      String? userJson = await LocalStore.getAny(USER_JSON);
      if (userJson != null) {
        _user = User.fromJson(jsonDecode(userJson));
      }
    } catch (e) {
      // Handle error if needed
    }
  }



  UserDetail? userDetail;
  User? _user;
  Stream<AuthenticationStatus> get status async* {
    yield* _controller.stream;
  }

  Future<void> logIn(String username, String password, bool stayLoggedIn,
      String loginType) async {
    try {
      await TokenCreator.initiateLogin(username, password, stayLoggedIn );
      final String result = await userDataProvider.getUserPrimaryData();
      await LocalStore.setAny(USER_JSON, result);
       _user = User.fromJson(jsonDecode(result));
     
      await LocalStore.setAny(LOGINTYPE, loginType);
      await LocalStore.setUsername(username);
      await LocalStore.setPassword(password);
      _controller.add(AuthenticationStatus.authenticated);
    } catch (e) {
      _controller.add(AuthenticationStatus.failedAuth);
    }
  }

  //SSO stuff
  Future<void> loginWithSSO(String idpId) async {
    IdpConfig config = IdpConfig.getByIdpId(idpId);
    AuthorizationServiceConfiguration serviceConfiguration =
       AuthorizationServiceConfiguration(
      authorizationEndpoint: config.authorizationEndpoint!,
      tokenEndpoint: config.tokenEndpoint,
      endSessionEndpoint: config.endSessionEndpoint,
    );

    try {
      final AuthorizationTokenResponse? result =  await appAuth.authorizeAndExchangeCode(
                                                    AuthorizationTokenRequest(
                                                      config.clientId,
                                                      config.redirectUrl,
                                                      serviceConfiguration: serviceConfiguration,
                                                      scopes: config.scopes,
                                                      preferEphemeralSession: false,
                                                    ),
                                                  );
      await LocalStore.setAccessToken(result!.accessToken!);
      await LocalStore.setTokenType(result.tokenType!);
      await LocalStore.setRefreshToken(result.refreshToken);
      await LocalStore.setIdToken(result.idToken!);
      await LocalStore.setAny(LOGINTYPE, SSO_LOGIN + idpId);
      await LocalStore.setAny(IDP_ID, idpId);
      User?  userDetail = await fetchUserDetail();
      await LocalStore.setFirstName(userDetail?.firstName);
      await LocalStore.setLastName(userDetail?.lastName);
      await LocalStore.setUserEmail(userDetail?.email);
      _controller.add(AuthenticationStatus.authenticated);
    } catch (e) {
      _controller.add(AuthenticationStatus.failedAuth);
    }
  }


  Future<User?> fetchUserDetail() async{
    final String result = await userDataProvider.getUserPrimaryData();
    await LocalStore.setAny(USER_JSON, result);
    _user = User.fromJson(jsonDecode(result));
    return _user;
  }
  
  User? getUserDetail(){
    return _user;
  }



  void checkAndUseExistingSession() async {
    await Future.delayed(const Duration(milliseconds: 200));
    String? lastLoginType = await LocalStore.getAny(LOGINTYPE);
    if (lastLoginType == null || lastLoginType.isEmpty) {
      _controller.add(AuthenticationStatus.noSession);
      //emit session doesnt exist
    } else {
      if (lastLoginType.contains(SSO_LOGIN)) {
        //check if sso access token is still active
        String accessToken = await LocalStore.getAccessToken() ?? "";
        String? idpId = await LocalStore.getAny(IDP_ID);
        IdpConfig idpConfig = IdpConfig.getByIdpId(idpId!);
        //Map<String, String> body = {};
        //body["token"] = accessToken;
        //body["token_type_hint"] = "access_token";
        //body["client_id"] = idpConfig.clientId;

        Map<String, String> headers = {};
        headers["Authorization"] = "Bearer $accessToken";
        
        Response result = await get(Uri.parse(idpConfig.introspectUrl), headers: headers);
        if (result.statusCode != 200) {
          //access token expired. show login form
          _controller.add(AuthenticationStatus.noSession);
        } else {
          String? firstName = await LocalStore.getFirstName();
          String? lastName= await LocalStore.getLastName();
          String? email= await LocalStore.getUserEmail();

          userDetail = UserDetail(firstName: firstName ?? "",lastName:lastName??"",email: email??"",language: "",phoneNumber: "",userId: -1, );

          _controller.add(AuthenticationStatus.authenticated);
        }
      } else if(lastLoginType.contains(NORMAL_LOGIN)){
        String username = await LocalStore.getUsername() ?? "";
        String password = await LocalStore.getPassword() ?? "";

        logIn(username, password, true, NORMAL_LOGIN);
      }
    }
  }

  Future<void> logOut() async {
    String lastLoginType = await LocalStore.getAny(LOGINTYPE) ?? "";
    if (lastLoginType.contains(SSO_LOGIN)) {
      String? idpId = await LocalStore.getAny(IDP_ID);
      IdpConfig idpConfig = IdpConfig.getByIdpId(idpId!);
      String? idToken = await LocalStore.getIdToken();

      AuthorizationServiceConfiguration serviceConfiguration = AuthorizationServiceConfiguration(
                                                                  authorizationEndpoint: idpConfig.authorizationEndpoint!,
                                                                  tokenEndpoint: idpConfig.tokenEndpoint,
                                                                  endSessionEndpoint: idpConfig.endSessionEndpoint,
                                                                );

      await appAuth.endSession(EndSessionRequest(
          idTokenHint: idToken,
          postLogoutRedirectUrl: idpConfig.signOutRedirectUrl,
          serviceConfiguration: serviceConfiguration));
      await _resetLocalStore();
      _controller.add(AuthenticationStatus.unauthenticated);
    }else if(lastLoginType.contains(NORMAL_LOGIN)){
      await _resetLocalStore();
      _controller.add(AuthenticationStatus.unauthenticated);
    }
    
  }

  Future<void> reset() async {
    String lastLoginType = await LocalStore.getAny(LOGINTYPE) ?? "";
    if (lastLoginType.contains(SSO_LOGIN)) {
      String? idpId = await LocalStore.getAny(IDP_ID);
      IdpConfig idpConfig = IdpConfig.getByIdpId(idpId!);
      String? idToken = await LocalStore.getIdToken();

      AuthorizationServiceConfiguration serviceConfiguration = AuthorizationServiceConfiguration(
                                                                  authorizationEndpoint: idpConfig.authorizationEndpoint!,
                                                                  tokenEndpoint: idpConfig.tokenEndpoint,
                                                                  endSessionEndpoint: idpConfig.endSessionEndpoint,
                                                                );

       await appAuth.endSession(EndSessionRequest(
          idTokenHint: idToken,
          postLogoutRedirectUrl: idpConfig.signOutRedirectUrl,
          serviceConfiguration: serviceConfiguration));
      await _resetLocalStore();
      await _resetLocalStore();
      _controller.add(AuthenticationStatus.sessionReset);
    }
    _controller.add(AuthenticationStatus.sessionReset);
  }

  void dispose() => _controller.close();

  void sessionEnd() {
    _controller.add(AuthenticationStatus.sessionExpired);
  }

  Future<void> _resetLocalStore() async {
    await LocalStore.setAccessToken("");
    await LocalStore.setRefreshToken(null);
    await LocalStore.setIdToken("");
    await LocalStore.setPassword("");
    await LocalStore.setUsername("");
    await LocalStore.setAny(LOGINTYPE, "");
    await LocalStore.setAny(IDP_ID, "");
    await LocalStore.setFirstName("");
    await LocalStore.setLastName("");
    await LocalStore.setUserEmail("");
    userDetail = null;
  }
}
