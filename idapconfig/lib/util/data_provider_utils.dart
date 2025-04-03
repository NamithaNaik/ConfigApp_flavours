import 'dart:convert';

import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/data_provider_exception.dart';

/// Helper to parse a JSON array response into a typed list.
List<T> parseJsonList<T>(
  String response,
  T Function(dynamic json) fromJson,
) {
  final decoded = jsonDecode(response);
  if (decoded is List) {
    return decoded.map((item) => fromJson(item)).toList();
  } else {
    throw DataProviderException(message: "Expected a JSON list response");
  }
}

List<T> mapList<T>(String response, T Function(Map<String, dynamic>) fromJson) {
  final decoded = jsonDecode(response);
  if (decoded is List) {
    return decoded.map((item) => fromJson(item)).toList();
  } else {
    throw DataProviderException(message: "Expected a list response");
  }
}

/// Optional: helper for {"id": id} type payloads
Map<String, dynamic> idParam(int id) => {"id": id};
