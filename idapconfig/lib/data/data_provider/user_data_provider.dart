import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';

class UserDataProvider {

  Future<String> getUserPrimaryData() async{
    
    String? response =  await RestClient.post(IdapProperties.getAll().ssoLoginUrl,{});
    
    if(response != null){
      return response;
    }else{
      return "";
    }
    
  }

  Future<String> login(String username, String password) async{
    
    String? response =  await RestClient.post(IdapProperties.getAll().loginUrl,{});
   
    if(response != null){
      return response;
    }else{
      return "";
    }
    
  }
    
}