import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/rest_error.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/session_expired.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/token_creator.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';

enum RequestType { GET, POST, PUT, DELETE }

class RestRequest {
  Uri uri;
  RequestType type;
  Map? body;
  Map<String, String>? fields;
  String? filePath;
  String? fileFieldName;

  Map<String, String> headers;
  static final String _baseUrl = IdapProperties.getAll().baseUrl;

  RestRequest(
      {required this.uri,
      required this.type,
      required this.headers,
      this.body,
      this.fields,
      this.filePath,
      this.fileFieldName});

  factory RestRequest.get(String uri, Map<String, String> headers) {
    if (uri.contains("http")) {
      return RestRequest(uri: Uri.parse(uri), type: RequestType.GET, headers: headers);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(uri: Uri.parse(uri), type: RequestType.GET, headers: headers);
    }
  }

  factory RestRequest.delete(String uri, Map<String, String> headers) {
    if (uri.contains("http")) {
      return RestRequest(uri: Uri.parse(uri), type: RequestType.DELETE, headers: headers);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(uri: Uri.parse(uri), type: RequestType.DELETE, headers: headers);
    }
  }

  factory RestRequest.post(String uri, Map<String, String> headers, Map? body) {
    if (uri.contains("http")) {
      return RestRequest(uri: Uri.parse(uri), type: RequestType.POST, headers: headers, body: body);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(uri: Uri.parse(uri), type: RequestType.POST, headers: headers, body: body);
    }
  }

  factory RestRequest.postWithMultiPart(
      String uri, Map<String, String> headers, Map<String, String> fields, String filePath, String fileFieldName) {
    if (uri.contains("http")) {
      return RestRequest(
          uri: Uri.parse(uri),
          type: RequestType.PUT,
          headers: headers,
          fields: fields,
          filePath: filePath,
          fileFieldName: fileFieldName);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(
          uri: Uri.parse(uri),
          type: RequestType.PUT,
          headers: headers,
          fields: fields,
          filePath: filePath,
          fileFieldName: fileFieldName);
    }
  }

  factory RestRequest.put(String uri, Map<String, String> headers, Map? body) {
    if (uri.contains("http")) {
      return RestRequest(uri: Uri.parse(uri), type: RequestType.PUT, headers: headers, body: body);
    } else {
      uri = _baseUrl + uri;
      return RestRequest(uri: Uri.parse(uri), type: RequestType.PUT, headers: headers, body: body);
    }
  }
}

class RestClient {
  static late AuthenticationRepository authRepo;

  static init(AuthenticationRepository authRepoNew) {
    authRepo = authRepoNew;
  }

  static Future<String?> get(String uri) {
    RestRequest request = RestRequest.get(uri, {});
    return _execute(request);
  }

  static Future<String?> delete(String uri) {
    RestRequest request = RestRequest.delete(uri, {});
    return _execute(request);
  }

  static Future<String?> post(String uri, Map? body) {
    RestRequest request = RestRequest.post(uri, {}, body);
    return _execute(request);
  }

  static Future<String?> put(String uri, Map? body) {
    RestRequest request = RestRequest.put(uri, {}, body);
    return _execute(request);
  }

  static Future<String?> getWithoutAuth(String uri, Map<String, String> headers) {
    RestRequest request = RestRequest.get(uri, headers);
    return _executeWithoutAuth(request);
  }

  static Future<String?> postWithoutAuth(String uri, Map<String, String> headers, Map? body) {
    RestRequest request = RestRequest.post(uri, headers, body);
    return _executeWithoutAuth(request);
  }

  static Future<String?> putWithoutAuth(String uri, Map<String, String> headers, Map? body) {
    RestRequest request = RestRequest.put(uri, headers, body);
    return _executeWithoutAuth(request);
  }

  static Future<String?> postMultipart(
      String uri,
      Map<String, String> headers,
      Map<String, String> fields, // JSON Data
      String filePath,
      String fileFieldName) async {
    developer.log('API Request: POST (Multipart) $uri', name: 'RestClient');
    try {
      var request = http.MultipartRequest("POST", Uri.parse(uri));

      // Authorization Header
      request.headers["Authorization"] = "${await LocalStore.getTokenType()} ${await LocalStore.getAccessToken()}";
      request.headers["Accept-Language"] = await LocalStore.getAny(LocalStore.LANGGUAGE_CODE) ?? "en";
      request.headers["Content-Type"] = "multipart/form-data";

      // Add headers
      request.headers.addAll(headers);

      // Attach JSON data as a separate field (application/json)
      request.files.add(
        http.MultipartFile.fromString(
          "data", // Key must match @RequestPart("data") in Spring
          jsonEncode(fields),
          contentType: MediaType("application", "json"), // Explicitly set JSON content type
        ),
      );

      // Attach the file with the correct content type
      request.files.add(
        await http.MultipartFile.fromPath(
          fileFieldName, // Must match @RequestPart("file") in Spring
          filePath,
          contentType: MediaType("multipart", "form-data"), // Adjust based on file type (jpeg/png/etc.)
        ),
      );

      // Send request
      var response = await request.send();

      // Read response
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 401) {
        developer.log('API Error: 401 Unauthorized for POST (Multipart) $uri. Retrying...', name: 'RestClient');
        return _retryExecuteMultipart(uri, headers, fields, filePath, fileFieldName);
      }
      developer.log('API Success: ${response.statusCode} for POST (Multipart) $uri', name: 'RestClient');
      return responseBody;
    } catch (e) {
      developer.log('API Exception: $e', name: 'RestClient', error: e);
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        throw RestError();
      }
    }
  }

  static Future<String?> putMultipart(
      String uri,
      Map<String, String> headers,
      Map<String, String> fields, // JSON Data
      String filePath,
      String fileFieldName) async {
    developer.log('API Request: PUT (Multipart) $uri', name: 'RestClient');
    try {
      var request = http.MultipartRequest("PUT", Uri.parse(uri));

      // Authorization Header
      request.headers["Authorization"] = "${await LocalStore.getTokenType()} ${await LocalStore.getAccessToken()}";
      request.headers["Accept-Language"] = await LocalStore.getAny(LocalStore.LANGGUAGE_CODE) ?? "en";
      request.headers["Content-Type"] = "multipart/form-data";

      // Add headers
      request.headers.addAll(headers);

      // Attach JSON data as a separate field (application/json)
      request.files.add(
        http.MultipartFile.fromString(
          "data", // Key must match @RequestPart("data") in Spring
          jsonEncode(fields),
          contentType: MediaType("application", "json"), // Explicitly set JSON content type
        ),
      );

      // Attach the file with the correct content type
      if (filePath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath(
            fileFieldName, // Must match @RequestPart("file") in Spring
            filePath,
            contentType: MediaType("multipart", "form-data"), // Adjust based on file type (jpeg/png/etc.)
          ),
        );
      }

      // Send request
      var response = await request.send();

      // Read response
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 401) {
        developer.log('API Error: 401 Unauthorized for PUT (Multipart) $uri. Retrying...', name: 'RestClient');
        return _retryExecuteMultipart(uri, headers, fields, filePath, fileFieldName);
      }
      developer.log('API Success: ${response.statusCode} for PUT (Multipart) $uri', name: 'RestClient');
      return responseBody;
    } catch (e) {
      developer.log('API Exception: $e', name: 'RestClient', error: e);
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        throw RestError();
      }
    }
  }

  // Function to retry the request in case of 401 (unauthorized)
  static Future<String?> _retryExecuteMultipart(
      String uri, Map<String, String> headers, Map<String, String> fields, String filePath, String fileFieldName) async {
    developer.log('Retrying API Request: (Multipart) $uri', name: 'RestClient');
    try {
      await TokenCreator.refreshToken(); // Refresh token

      headers["Authorization"] = "${await LocalStore.getTokenType()} ${await LocalStore.getAccessToken()}";

      return postMultipart(uri, headers, fields, filePath, fileFieldName);
    } catch (e) {
      developer.log('API Exception on Retry: $e', name: 'RestClient', error: e);
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        rethrow;
      }
    }
  }

  static Future<String?> _execute(RestRequest request) async {
    developer.log('API Request: ${request.type.toString().split('.').last} ${request.uri}', name: 'RestClient');
    try {
      request.headers["Authorization"] = "${await LocalStore.getTokenType()} ${await LocalStore.getAccessToken()}";
      request.headers["Content-Type"] = "application/json";
      request.headers["Accept-Language"] = await LocalStore.getAny(LocalStore.LANGGUAGE_CODE) ?? "en";

      http.Response? response;
      switch (request.type) {
        case RequestType.GET:
          response = await http.get(request.uri, headers: request.headers);
        case RequestType.POST:
          response = await http.post(request.uri, body: json.encode(request.body), headers: request.headers);
        case RequestType.PUT:
          response = await http.put(request.uri, body: json.encode(request.body), headers: request.headers);
        case RequestType.DELETE:
          response = await http.delete(request.uri, headers: request.headers);
      }

      if (response.statusCode == 401) {
        developer.log('API Error: 401 Unauthorized for ${request.uri}. Retrying...', name: 'RestClient');
        return _retryExecute(request);
      }
      developer.log('API Success: ${response.statusCode} for ${request.uri}', name: 'RestClient');
      final codeUnits = response.body.codeUnits;
      return const Utf8Decoder().convert(codeUnits);
    } catch (e) {
      developer.log('API Exception: $e', name: 'RestClient', error: e);
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        throw RestError();
      }
    }
  }

  static Future<String?> _executeWithoutAuth(RestRequest request) async {
    developer.log('API Request (No Auth): ${request.type.toString().split('.').last} ${request.uri}', name: 'RestClient');
    try {
      request.headers["Content-Type"] = "application/json";
      request.headers["Accept-Language"] = await LocalStore.getAny(LocalStore.LANGGUAGE_CODE) ?? "en";

      http.Response? response;
      switch (request.type) {
        case RequestType.GET:
          response = await http.get(request.uri, headers: request.headers);
        case RequestType.POST:
          response = await http.post(request.uri, body: json.encode(request.body), headers: request.headers);
        case RequestType.PUT:
          response = await http.put(request.uri, body: json.encode(request.body), headers: request.headers);
        case RequestType.DELETE:
          response = await http.delete(request.uri, headers: request.headers);
      }

      if (response.statusCode == 401) {
        developer.log('API Error: 401 Unauthorized for ${request.uri}. Retrying...', name: 'RestClient');
        return _retryExecute(request);
      }
      developer.log('API Success: ${response.statusCode} for ${request.uri}', name: 'RestClient');
      final codeUnits = response.body.codeUnits;
      return const Utf8Decoder().convert(codeUnits);
    } catch (e) {
      developer.log('API Exception: $e', name: 'RestClient', error: e);
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        throw RestError();
      }
    }
  }

  static Future<String?> _retryExecute(RestRequest request) async {
    developer.log('Retrying API Request: ${request.type.toString().split('.').last} ${request.uri}', name: 'RestClient');
    try {
      //TODO check if login was sso and handle token refresh accordingly
      await TokenCreator.refreshToken(); //throws SessionExpired if refresh token has expired
      request.headers["Authorization"] = "${await LocalStore.getTokenType()} ${await LocalStore.getAccessToken()}";
      http.Response? response;
      switch (request.type) {
        case RequestType.GET:
          response = await http.get(request.uri, headers: request.headers);
        case RequestType.POST:
          response = await http.post(request.uri, body: request.body, headers: request.headers);
        case RequestType.PUT:
          response = await http.put(request.uri, body: request.body, headers: request.headers);
        case RequestType.DELETE:
          response = await http.delete(request.uri, headers: request.headers);
      }
      if (response.statusCode == 401) {
        developer.log('API Error on Retry: 401 Unauthorized for ${request.uri}. Session expired.', name: 'RestClient');
        //session has expired
        throw SessionExpired();
      }

      if (response.statusCode != 200) {
        developer.log('API Error on Retry: ${response.statusCode} for ${request.uri}', name: 'RestClient');
        throw RestError(message: "Failed to fetch data");
      }
      developer.log('API Success on Retry: ${response.statusCode} for ${request.uri}', name: 'RestClient');
      return response.body;
    } catch (e) {
      developer.log('API Exception on Retry: $e', name: 'RestClient', error: e);
      if (e is SessionExpired) {
        authRepo.sessionEnd();
        return null;
      } else {
        rethrow;
      }
    }
  }
}
