import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/rest_error.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/session_expired.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/token_creator.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';


enum RequestType { GET, POST, PUT }

class RestRequest {
  Uri uri;
  RequestType type;
  Map? body;
  Map<String, String> headers;
  static final String _baseUrl = IdapProperties.getAll().baseUrl;


  RestRequest(
      {required this.uri,
      required this.type,
      required this.headers,
      this.body});

  factory RestRequest.get(String uri, Map<String, String> headers) {
    if (uri.contains("http")) {
      return RestRequest(
          uri: Uri.parse(uri), type: RequestType.GET, headers: headers);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(
          uri: Uri.parse(uri), type: RequestType.GET, headers: headers);
    }
  }

  factory RestRequest.post(String uri, Map<String, String> headers, Map? body) {
    if (uri.contains("http")) {
      return RestRequest(
          uri: Uri.parse(uri),
          type: RequestType.POST,
          headers: headers,
          body: body);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(
          uri: Uri.parse(uri),
          type: RequestType.POST,
          headers: headers,
          body: body);
    }
  }

  factory RestRequest.put(String uri, Map<String, String> headers, Map? body) {
    if (uri.contains("http")) {
      return RestRequest(
          uri: Uri.parse(uri),
          type: RequestType.PUT,
          headers: headers,
          body: body);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(
          uri: Uri.parse(uri),
          type: RequestType.PUT,
          headers: headers,
          body: body);
    }
  }
}

class RestClient {
  static late AuthenticationRepository authRepo;

  static init(AuthenticationRepository authRepoNew) {
    authRepo = authRepoNew;
  }

  static Future<String?> get(String uri) {
      RestRequest request =   RestRequest.get(uri, {});
      return _execute(request);
  }

  static Future<String?> post(String uri, Map? body) {
      RestRequest request =   RestRequest.post(uri, {},body);
      return _execute(request);
  }

  static Future<String?> put(String uri, Map? body) {
      RestRequest request =   RestRequest.put(uri, {},body);
      return _execute(request);
  }

  static Future<String?> getWithoutAuth(String uri, Map<String, String> headers) {
      RestRequest request =   RestRequest.get(uri, headers);
      return _executeWithoutAuth(request);
  }

  static Future<String?> postWithoutAuth(String uri, Map<String, String> headers, Map? body) {
      RestRequest request =   RestRequest.post(uri, headers,body);
      return _executeWithoutAuth(request);
  }

  static Future<String?> putWithoutAuth(String uri, Map<String, String> headers, Map? body) {
      RestRequest request =   RestRequest.put(uri, headers,body);
      return _executeWithoutAuth(request);
  }

  static Future<String?> _execute(RestRequest request) async {
    try {
      request.headers["Authorization"] =
          "${await LocalStore.getTokenType()} ${await LocalStore.getAccessToken()}";
      request.headers["Content-Type"] = "application/json";
      request.headers["Accept-Language"] = await LocalStore.getAny(LocalStore.LANGGUAGE_CODE) ?? "en";

      
      http.Response? response;
      switch (request.type) {
        case RequestType.GET:
          response = await http.get(request.uri, headers: request.headers);
        case RequestType.POST:
          response = await http.post(request.uri,
              body: json.encode(request.body), headers: request.headers);
        case RequestType.PUT:
          response = await http.put(request.uri,
              body: json.encode(request.body), headers: request.headers);
      }

      if (response.statusCode == 401) {
        //access token expired
        return _retryExecute(request);
      }

      final codeUnits = response.body.codeUnits;
      return const Utf8Decoder().convert(codeUnits);
    } catch (e) {
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        throw RestError();
      }
    }
  }

  static Future<String?> _executeWithoutAuth(RestRequest request) async {
    try {
      request.headers["Content-Type"] = "application/json";
      request.headers["Accept-Language"] = await LocalStore.getAny(LocalStore.LANGGUAGE_CODE) ?? "en";
      
      http.Response? response;
      switch (request.type) {
        case RequestType.GET:
          response = await http.get(request.uri, headers: request.headers);
        case RequestType.POST:
          response = await http.post(request.uri,
              body: json.encode(request.body), headers: request.headers);
        case RequestType.PUT:
          response = await http.put(request.uri,
              body: json.encode(request.body), headers: request.headers);
      }

      if (response.statusCode == 401) {
        //access token expired
        return _retryExecute(request);
      }

      final codeUnits = response.body.codeUnits;
      return const Utf8Decoder().convert(codeUnits);
    } catch (e) {
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        throw RestError();
      }
    }
  }

  static Future<String?> _retryExecute(RestRequest request) async {
    try {
      //TODO check if login was sso and handle token refresh accordingly
      await TokenCreator
          .refreshToken(); //throws SessionExpired if refresh token has expired
      request.headers["Authorization"] =
          "${await LocalStore.getTokenType()} ${await LocalStore.getAccessToken()}";
      http.Response? response;
      switch (request.type) {
        case RequestType.GET:
          response = await http.get(request.uri, headers: request.headers);
        case RequestType.POST:
          response = await http.post(request.uri,
              body: request.body, headers: request.headers);
        case RequestType.PUT:
          response = await http.put(request.uri,
              body: request.body, headers: request.headers);
      }
      if (response.statusCode == 401) {
        //session has expired
        throw SessionExpired();
      }

      if (response.statusCode != 200) {
        throw RestError(message: "Failed to fetch data");
      }
      return response.body;
    } catch (e) {
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        rethrow;
      }
    }
  }
}
