import 'dart:convert';

import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/images/ml/ml_images_response.dart';
import 'package:idap_configuration_app/model/images/upload_response/image_upload_response.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';

class ImageDataProvider {
  Future<MLImagesResponse> fetchMLImages(int measurementLocationId) async {
   
    String urlTemplate = IdapProperties.getAll().mlImageListUrl;
    String idapAdminApiBaseUrl = IdapProperties.getAll().idapAdminApiBaseUrl;
    String finalUrl = idapAdminApiBaseUrl + urlTemplate.replaceAll("{measurementLocationId}", measurementLocationId.toString());
    final response = await RestClient.get(finalUrl);

    if (response != null) {
      dynamic data = jsonDecode(response);
      return MLImagesResponse.fromJson(data);
    } else {
      throw Exception("Failed to fetch measurementLocation images");
    }
  }

  Future<ImageUploadResponse> uploadMeasurementLocationImage(
      int measurmentLocationId,String imageFilePath,String name, String note) async {
    String urlTemplate = IdapProperties.getAll().uploadMLImageUrl;
     String idapAdminApiBaseUrl = IdapProperties.getAll().idapAdminApiBaseUrl;
    String finalUrl = idapAdminApiBaseUrl+urlTemplate.replaceAll("{measurementLocationId}", measurmentLocationId.toString());
    final response = await RestClient.postMultipart(finalUrl, {}, {"note": note, "fileName": name}, imageFilePath, "file");
    
    try{
      if (response != null) {
        dynamic jsonObject = jsonDecode(response);
        return ImageUploadResponse.fromJson(jsonObject);
      } else {
        throw Exception("Failed to upload monitoring location image");
      }
    }catch(e){
      throw Exception("Failed to upload monitoring location image");
    }
    
  }
}
