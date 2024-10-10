import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalStore {
  static const _storage = FlutterSecureStorage();

  static AndroidOptions androidOptions() =>
      const AndroidOptions(encryptedSharedPreferences: true);

  static IOSOptions iosOptions() => const IOSOptions();

  static const String ACCESS_TOKEN = "access_token";
  static const String REFRESH_TOKEN = "refresh_token";
  static const String ID_TOKEN = "id_token";
  static const String TOKEN_TYPE = "token_type";
  static const String SCOPE = "scope";
  static const String USERNAME = "username";
  static const String PASSWORD = "password";
  static const String USER_FIRST_NAME = "user_first_name";
  static const String USER_LAST_NAME = "user_last_name";
  static const String USER_EMAIL = "user_email";
  static const String ONBOARDING_COMPLETE = "ONBOARDING_COMPLETE";
  static const String ENABLE_VOICE = "ENABLE_VOICE";
  static const String LANGGUAGE_CODE = "LANGGUAGE_CODE";

  static Future<void> setAccessToken(String token) {
    return _storage.write(
        key: ACCESS_TOKEN,
        value: token,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getAccessToken() {
    return _storage.read(
        key: ACCESS_TOKEN, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setRefreshToken(String? refreshToken) {
    return _storage.write(
        key: REFRESH_TOKEN,
        value: refreshToken,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getRefreshToken() {
    return _storage.read(
        key: REFRESH_TOKEN, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setIdToken(String token) {
    return _storage.write(
        key: ID_TOKEN,
        value: token,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getIdToken() {
    return _storage.read(
        key: ID_TOKEN, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setTokenType(String? tokenType) {
    return _storage.write(
        key: TOKEN_TYPE,
        value: tokenType,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getTokenType() {
    return _storage.read(
        key: TOKEN_TYPE, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setScope(List<String> scopes) {
    return _storage.write(
        key: SCOPE,
        value: scopes.join(","),
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getScope() {
    return _storage.read(
        key: SCOPE, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setUsername(String username) {
    return _storage.write(
        key: USERNAME,
        value: username,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getUsername() {
    return _storage.read(
        key: USERNAME, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setPassword(String password) {
    return _storage.write(
        key: PASSWORD,
        value: password,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getPassword() {
    return _storage.read(
        key: PASSWORD, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setAny(String key, String value) {
    return _storage.write(
        key: key,
        value: value,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getAny(String key) {
    return _storage.read(
        key: key, aOptions: androidOptions(), iOptions: iosOptions());
  }
  

  static Future<void> setFirstName(String? firstName){
    return _storage.write(
        key: USER_FIRST_NAME,
        value: firstName,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getFirstName() {
    return _storage.read(
        key: USER_FIRST_NAME, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setLastName(String? lastName){
    return _storage.write(
        key: USER_LAST_NAME,
        value: lastName,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getLastName() {
    return _storage.read(
        key: USER_LAST_NAME, aOptions: androidOptions(), iOptions: iosOptions());
  }

  static Future<void> setUserEmail(String? email) {
    return _storage.write(
        key: USER_EMAIL,
        value: email,
        aOptions: androidOptions(),
        iOptions: iosOptions());
  }

  static Future<String?> getUserEmail() {
    return _storage.read(
        key: USER_EMAIL, aOptions: androidOptions(), iOptions: iosOptions());
  }
}
