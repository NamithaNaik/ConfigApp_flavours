import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/exceptions/data_provider_exception.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';

class UserDataProvider {
  Future<String> getUserPrimaryData() async {
    try {
      String? response = await RestClient.post(IdapProperties.getAll().ssoLoginUrl, {});

      if (response != null) {
        return response;
      } else {
        return "";
      }
    } catch (e) {
      throw DataProviderException(
        message: "Error fetching User details",
        cause: e,
      );
    }
  }

  Future<String> login(String username, String password) async {
    try {
      String? response = await RestClient.post(IdapProperties.getAll().loginUrl, {});

      if (response != null) {
        return response;
      } else {
        return "";
      }
    } catch (e) {
      throw DataProviderException(
        message: "Error fetching User details",
        cause: e,
      );
    }
  }
}
